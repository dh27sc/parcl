// Looks real tracking numbers up through the app's own tracking service.
//
//   flutter test test/live_tracking_test.dart \
//     --dart-define=NUMBERS=1234567890,LP000CN
//
// Skipped when no numbers are given. Each lookup of a new number through
// Ship24 creates a tracker on the account.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parcl/core/config.dart';
import 'package:parcl/data/models/delivery_status.dart';
import 'package:parcl/services/tracking/cainiao_client.dart';
import 'package:parcl/services/tracking/combined_tracking_service.dart';
import 'package:parcl/services/tracking/tracking_api_client.dart';

const _numbers = String.fromEnvironment('NUMBERS');

void main() {
  final numbers =
      _numbers.split(',').map((n) => n.trim()).where((n) => n.isNotEmpty);

  test('live tracking', () async {
    HttpOverrides.global = null; // the test binding blocks real requests
    final service = CombinedTrackingService(
      cainiao: CainiaoClient(),
      ship24: Ship24ApiClient(apiKey: ParclConfig.ship24ApiKey),
    );
    for (final n in numbers) {
      final viaCainiao = CombinedTrackingService.cainiaoMayKnow(n);
      try {
        final p = await service.trackParcel(trackingNumber: n);
        // ignore: avoid_print
        print('\n$n  (Cainiao asked: $viaCainiao)\n'
            '  id ${p.id}\n'
            '  carrier ${p.carrier} -> ${p.carrierName}\n'
            '  status ${p.status} -> ${p.deliveryStatus.name} / ${p.statusLabel}\n'
            '  eta ${p.eta}\n'
            '  last ${p.lastEventTime} @ ${p.lastLocation}\n'
            '  events ${p.events.length}');
        for (final e in p.events.take(6)) {
          // ignore: avoid_print
          print('    [${e.state.name}] ${e.label} | ${e.meta}');
        }
        final again = await service.refreshParcel(p);
        // ignore: avoid_print
        print('  refresh: ${again.status}, ${again.events.length} events');
      } catch (e) {
        // ignore: avoid_print
        print('\n$n  FAILED: $e');
      }
    }
  }, skip: numbers.isEmpty ? 'no NUMBERS given' : false,
      timeout: const Timeout(Duration(minutes: 3)));
}
