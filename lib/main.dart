import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config.dart';
import 'data/models/delivery_status.dart';
import 'data/repositories/memory_parcel_repository.dart';
import 'data/seed/seed_parcels.dart';
import 'features/home/providers/parcels_provider.dart';
import 'services/background/background_refresh.dart';
import 'services/storage/hive_service.dart';
import 'services/storage/preferences_service.dart';

/// `--dart-define=PARCL_DEMO=true` runs on sample parcels held in memory,
/// for looking at the design without touching saved data or the network.
const _demo = bool.fromEnvironment('PARCL_DEMO');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await PreferencesService.init();
  if (!_demo) {
    await HiveService.init();
    ParclConfig.live = true;
    await PreferencesService.setAppInForeground(true);
    try {
      await BackgroundRefresh.init();
      await BackgroundRefresh.sync(
        hasActiveParcels: HiveService.parcelsBox.values
            .any((p) => p.deliveryStatus.isActive),
      );
    } catch (_) {
      // Background checks are a convenience; the app works without them.
    }
  }
  runApp(ProviderScope(
    overrides: [
      if (_demo)
        parcelRepositoryProvider
            .overrideWithValue(MemoryParcelRepository(seedParcels())),
    ],
    child: const ParclApp(),
  ));
}
