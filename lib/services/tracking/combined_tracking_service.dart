import 'dart:developer' as dev;

import '../../data/models/parcel.dart';
import 'cainiao_client.dart';
import 'tracking_service.dart';

/// Tracks through Cainiao (free; AliExpress, 4PX and other Chinese lines)
/// and Ship24 (everything else, including DHL Express), choosing by the
/// shape of the tracking number.
class CombinedTrackingService implements TrackingService {
  final TrackingService cainiao;
  final TrackingService ship24;

  CombinedTrackingService({required this.cainiao, required this.ship24});

  /// Couriers whose parcels Cainiao carries or mirrors.
  static const _cainiaoCouriers = {'cainiao', '4px', 'aliexpress', 'yanwen'};

  /// Whether Cainiao may be asked about [trackingNumber] at all.
  ///
  /// Cainiao answers for almost any all-digit number with some stranger's
  /// parcel, and express carriers (DHL Express waybills are ten digits) use
  /// exactly such numbers. So digits-only numbers never go to Cainiao, and
  /// neither does a number whose carrier the person picked, unless that
  /// carrier is one of Cainiao's own.
  static bool cainiaoMayKnow(String trackingNumber, {String? courierCode}) {
    if (courierCode != null) {
      return _cainiaoCouriers.contains(courierCode.toLowerCase());
    }
    return RegExp(r'[A-Za-z]').hasMatch(trackingNumber);
  }

  @override
  Future<Parcel> trackParcel({
    required String trackingNumber,
    String? courierCode,
    String destinationCountryCode = 'SC',
  }) async {
    final providers = [
      if (cainiaoMayKnow(trackingNumber, courierCode: courierCode)) cainiao,
      ship24,
    ];
    final errors = <String>[];

    for (final provider in providers) {
      final name = provider.runtimeType.toString();
      try {
        final parcel = await provider.trackParcel(
          trackingNumber: trackingNumber,
          courierCode: courierCode,
          destinationCountryCode: destinationCountryCode,
        );
        if (_hasData(parcel)) return parcel;
        errors.add('$name: no tracking events yet');
      } on TrackingException catch (e) {
        errors.add('$name: ${e.message}');
      } catch (e) {
        errors.add('$name: $e');
      }
    }

    dev.log('No tracking for $trackingNumber: ${errors.join('; ')}');
    throw TrackingException(
      'Could not find tracking data.\n${errors.join('\n')}',
    );
  }

  /// Refreshes with the provider that found the parcel, so one provider's
  /// answer never overwrites another's carrier and history.
  @override
  Future<Parcel> refreshParcel(Parcel existing) async {
    final fromCainiao = existing.id.startsWith(CainiaoClient.idPrefix);
    final updated =
        await (fromCainiao ? cainiao : ship24).refreshParcel(existing);
    return _hasData(updated) ? updated : existing;
  }

  static bool _hasData(Parcel p) =>
      p.events.isNotEmpty || (p.status != 'PENDING' && p.status != 'UNKNOWN');
}
