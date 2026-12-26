import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/parcel.dart';
import 'tracking_mapper.dart';
import 'tracking_models.dart';
import 'tracking_service.dart';

/// Ship24 API client implementing [TrackingService].
class Ship24ApiClient implements TrackingService {
  static const _baseUrl = 'https://api.ship24.com/public/v1';
  static const _timeout = Duration(seconds: 30);

  final String apiKey;
  final http.Client _client;

  Ship24ApiClient({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json; charset=utf-8',
      };

  @override
  Future<Parcel> trackParcel({
    required String trackingNumber,
    String? courierCode,
    String destinationCountryCode = 'SC',
  }) async {
    final body = <String, dynamic>{
      'trackingNumber': trackingNumber,
      'destinationCountryCode': destinationCountryCode,
    };
    if (courierCode != null) {
      body['courierCode'] = [courierCode];
    }

    final response = await _client
        .post(
          Uri.parse('$_baseUrl/trackers/track'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final results = Ship24ResultsResponse.fromJson(json);

      if (results.hasErrors) {
        throw TrackingException(
          results.errors.first.message,
          code: results.errors.first.code,
        );
      }

      if (results.trackings.isEmpty) {
        throw const TrackingException(
          'No tracking results found. The carrier may not have scanned this package yet.',
        );
      }

      final tracking = results.trackings.first;

      // Reject if no shipment data and no events — not a real shipment.
      if (tracking.shipment == null && tracking.events.isEmpty) {
        throw const TrackingException(
          'Shipment not found. Check the tracking number and try again.',
        );
      }

      return TrackingMapper.fromTrackingResponse(tracking);
    }

    _handleError(response);
  }

  @override
  Future<Parcel> refreshParcel(Parcel existing) async {
    final response = await _client
        .get(
          Uri.parse(
            '$_baseUrl/trackers/search/${Uri.encodeComponent(existing.track)}/results',
          ),
          headers: _headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final results = Ship24ResultsResponse.fromJson(json);

      if (results.hasErrors) {
        throw TrackingException(
          results.errors.first.message,
          code: results.errors.first.code,
        );
      }

      if (results.trackings.isEmpty) {
        return existing;
      }

      return TrackingMapper.updateParcel(existing, results.trackings.first);
    }

    _handleError(response);
  }

  /// Get the list of all supported couriers.
  Future<List<Map<String, dynamic>>> getCouriers() async {
    final response = await _client
        .get(
          Uri.parse('$_baseUrl/couriers'),
          headers: _headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final couriers = data?['couriers'] as List<dynamic>?;
      return couriers?.cast<Map<String, dynamic>>() ?? [];
    }

    return [];
  }

  Never _handleError(http.Response response) {
    String message;
    String? code;

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final errors = json['errors'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final err = Ship24Error.fromJson(errors.first as Map<String, dynamic>);
        message = err.message;
        code = err.code;
      } else {
        message = 'HTTP ${response.statusCode}';
      }
    } catch (_) {
      message = 'HTTP ${response.statusCode}: ${response.body}';
    }

    switch (response.statusCode) {
      case 400:
        throw TrackingException('Invalid request: $message', code: code);
      case 403:
        throw TrackingException(
          'API key invalid or quota exceeded: $message',
          code: code,
        );
      case 404:
        throw TrackingException('Tracking not found: $message', code: code);
      default:
        throw TrackingException(message, code: code);
    }
  }
}
