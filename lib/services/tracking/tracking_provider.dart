import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import 'cainiao_client.dart';
import 'combined_tracking_service.dart';
import 'tracking_api_client.dart';
import 'tracking_service.dart';

/// Combined tracking: Cainiao for its own lines, Ship24 for the rest.
final trackingServiceProvider = Provider<TrackingService>((ref) {
  return CombinedTrackingService(
    cainiao: CainiaoClient(),
    ship24: Ship24ApiClient(apiKey: ParclConfig.ship24ApiKey),
  );
});
