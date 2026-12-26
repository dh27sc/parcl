import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/parcel.dart';
import '../../data/models/parcel_status.dart';
import '../../data/models/scan_event.dart';
import 'tracking_mapper.dart';
import 'tracking_service.dart';

/// Cainiao (AliExpress logistics) tracking client — free, no API key.
class CainiaoClient implements TrackingService {
  static const _baseUrl = 'https://global.cainiao.com/global/detail.json';
  static const _timeout = Duration(seconds: 20);

  /// Parcels found here carry this id prefix, which routes their refreshes
  /// back to Cainiao.
  static const idPrefix = 'cainiao_';

  final http.Client _client;

  CainiaoClient({http.Client? client}) : _client = client ?? http.Client();

  static const _accentColors = [
    '#6c6cf0', '#f0563a', '#a6dbe8', '#f3c33e', '#efe7d7',
  ];
  static int _colorIndex = 0;

  @override
  Future<Parcel> trackParcel({
    required String trackingNumber,
    String? courierCode,
    String destinationCountryCode = 'SC',
  }) async {
    final uri = Uri.parse(
        '$_baseUrl?mailNos=${Uri.encodeQueryComponent(trackingNumber)}&lang=en');
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'User-Agent': 'PARCL/1.0',
    }).timeout(_timeout);

    if (response.statusCode != 200) {
      throw TrackingException('Cainiao returned HTTP ${response.statusCode}');
    }

    final body = response.body;
    if (body.isEmpty) {
      throw const TrackingException('Empty response from Cainiao');
    }

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (e) {
      throw TrackingException('Invalid response from Cainiao: $e');
    }

    final modules = json['module'] as List<dynamic>?;
    if (modules == null || modules.isEmpty) {
      throw const TrackingException('No tracking data found');
    }

    final mod = modules[0] as Map<String, dynamic>;
    final details = mod['detailList'] as List<dynamic>? ?? [];
    final status = mod['status'] as String? ?? 'UNKNOWN';

    // Reject if no real data
    if (details.isEmpty && status == 'UNKNOWN') {
      throw const TrackingException('Shipment not found on Cainiao');
    }

    return _mapToParcel(mod, trackingNumber);
  }

  @override
  Future<Parcel> refreshParcel(Parcel existing) async {
    final uri = Uri.parse(
        '$_baseUrl?mailNos=${Uri.encodeQueryComponent(existing.track)}&lang=en');
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'User-Agent': 'PARCL/1.0',
    }).timeout(_timeout);

    if (response.statusCode != 200) return existing;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final modules = json['module'] as List<dynamic>?;
    if (modules == null || modules.isEmpty) return existing;

    final mod = modules[0] as Map<String, dynamic>;
    final details = mod['detailList'] as List<dynamic>? ?? [];
    if (details.isEmpty && mod['status'] == null) return existing;
    final parcel = _mapToParcel(mod, existing.track);

    return parcel.copyWith(
      id: existing.id,
      item: existing.item,
      color: existing.color,
    );
  }

  Parcel _mapToParcel(Map<String, dynamic> mod, String trackingNumber) {
    final status = mod['status'] as String? ?? 'PENDING';
    final carrier = _extractCarrier(mod);
    final details = mod['detailList'] as List<dynamic>? ?? [];

    final displayStatus = _mapStatus(status);
    final statusColor =
        displayStatus == 'DELAYED' || displayStatus == 'EXCEPTION'
            ? '#f0563a'
            : '#f3c33e';

    final events = [
      for (var i = 0; i < details.length; i++)
        _mapEvent(details[i] as Map<String, dynamic>, i, status),
    ];

    final color = _accentColors[_colorIndex % _accentColors.length];
    _colorIndex++;

    return Parcel(
      id: '$idPrefix$trackingNumber',
      item: trackingNumber,
      color: color,
      carrier: carrier,
      track: trackingNumber,
      status: displayStatus,
      statusColor: statusColor,
      eta: _extractEta(mod),
      etaWindow: '',
      distance: '',
      drop: '',
      events: events,
    );
  }

  String _extractCarrier(Map<String, dynamic> mod) {
    final cpInfo = mod['destCpInfo'] as Map<String, dynamic>?;
    final name = cpInfo?['cpName'] as String?;
    if (name != null && name.isNotEmpty) return name.toUpperCase();

    final trace = mod['globalCombinedLogisticsTraceDTO'] as Map<String, dynamic>?;
    final traceCp = trace?['currentStatusCpInfo'] as Map<String, dynamic>?;
    final traceName = traceCp?['cpName'] as String?;
    if (traceName != null && traceName.isNotEmpty) return traceName.toUpperCase();

    return 'CAINIAO';
  }

  String _mapStatus(String cainiaoStatus) {
    switch (cainiaoStatus.toUpperCase()) {
      case 'DELIVERING':
      case 'TRANSPORT':
        return 'IN TRANSIT';
      case 'SIGNIN':
      case 'SIGN_IN':
        return 'DELIVERED';
      case 'EXCEPTION':
      case 'FAILED':
        return 'DELAYED';
      case 'WAIT_ACCEPT':
        return 'INFO RECEIVED';
      case 'ACCEPT':
        return 'ACCEPTED';
      default:
        return cainiaoStatus.toUpperCase();
    }
  }

  ScanEvent _mapEvent(Map<String, dynamic> m, int index, String status) {
    final desc = m['standerdDesc'] as String? ?? m['desc'] as String? ?? '';
    final raw = m['timeStr'] as String? ?? '';
    // "2026-12-01 19:11:24", in the time zone of the scan.
    final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    return ScanEvent(
      label: desc,
      meta: parsed == null ? raw : TrackingMapper.formatEventTime(parsed),
      state: _eventState(index, status),
    );
  }

  /// Cainiao gives no delivery estimate: its `daysNumber` counts the days
  /// the parcel has already been travelling.
  String _extractEta(Map<String, dynamic> mod) => 'TBD';

  ParcelEventState _eventState(int index, String overallStatus) {
    if (index == 0) {
      if (overallStatus == 'EXCEPTION' || overallStatus == 'FAILED') {
        return ParcelEventState.alert;
      }
      return ParcelEventState.active;
    }
    return ParcelEventState.done;
  }
}
