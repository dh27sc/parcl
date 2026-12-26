import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/config.dart';
import '../../data/models/delivery_status.dart';
import '../notifications/notification_service.dart';
import '../notifications/status_change.dart';
import '../storage/hive_service.dart';
import '../storage/preferences_service.dart';
import '../tracking/cainiao_client.dart';
import '../tracking/combined_tracking_service.dart';
import '../tracking/tracking_api_client.dart';

/// Checks parcels while the app is closed and notifies on changes that
/// matter. Built to cost as little as possible:
///
/// * it is only scheduled while at least one parcel is still on its way,
///   and cancels itself once the last one is delivered;
/// * Android runs it about every two hours, only with a network and only
///   when the battery is not low, batched with other apps' work;
/// * it does nothing overnight, or while the app itself is open;
/// * delivered parcels are never fetched again.
class BackgroundRefresh {
  BackgroundRefresh._();

  static const _name = 'parcl.refresh';

  /// `--dart-define=PARCL_BG_TEST=true`: run the first check after 20 s and
  /// ignore the overnight pause, to try the whole path on a device.
  static const _test = bool.fromEnvironment('PARCL_BG_TEST');
  static const interval = Duration(hours: 2);

  /// No checks between midnight and this hour: nothing is delivered then.
  static const _quietUntilHour = 6;

  static Future<void> init() => Workmanager().initialize(backgroundDispatcher);

  /// Makes the schedule match the state of things: on while notifications
  /// are wanted and something is on its way, otherwise off. Safe to call
  /// often; an existing schedule keeps its timing.
  static Future<void> sync({required bool hasActiveParcels}) async {
    if (hasActiveParcels && PreferencesService.notificationsEnabled) {
      await Workmanager().registerPeriodicTask(
        _name,
        _name,
        frequency: interval,
        initialDelay: _test
            ? const Duration(seconds: 20)
            : const Duration(minutes: 30),
        existingWorkPolicy: _test
            ? ExistingPeriodicWorkPolicy.replace
            : ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
      );
    } else {
      await Workmanager().cancelByUniqueName(_name);
    }
  }

  static int _skip(String why) {
    debugPrint('Parcl background check skipped: $why');
    return 0;
  }

  /// One background pass. Returns how many notifications it posted.
  static Future<int> run() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload(); // this isolate's copy may be stale
    await PreferencesService.init();
    if (!PreferencesService.notificationsEnabled) return _skip('off');
    if (PreferencesService.appInForeground) return _skip('app is open');
    if (!_test && DateTime.now().hour < _quietUntilHour) {
      return _skip('overnight');
    }

    await HiveService.init();
    try {
      final box = HiveService.parcelsBox;
      final active =
          box.values.where((p) => p.deliveryStatus.isActive).toList();
      if (active.isEmpty) {
        await Workmanager().cancelByUniqueName(_name);
        return 0;
      }

      final service = CombinedTrackingService(
        cainiao: CainiaoClient(),
        ship24: Ship24ApiClient(apiKey: ParclConfig.ship24ApiKey),
      );

      var notified = 0;
      var stillActive = 0;
      for (final before in active) {
        var after = before;
        try {
          after = await service.refreshParcel(before);
        } catch (_) {
          // Offline or the carrier is down: the next pass will try again.
        }
        if (!identical(after, before)) {
          after = after.copyWith(updatedAt: DateTime.now());
          await box.put(after.id, after);
          final change = notableChange(before, after);
          if (change != null) {
            await NotificationService.showChange(after, change);
            notified++;
          }
        }
        if (after.deliveryStatus.isActive) stillActive++;
      }

      if (stillActive == 0) await Workmanager().cancelByUniqueName(_name);
      debugPrint('Parcl background check: ${active.length} checked, '
          '$notified notified');
      return notified;
    } finally {
      await HiveService.close();
    }
  }
}

/// Entry point Android calls in a background isolate.
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await BackgroundRefresh.run();
    } catch (e) {
      debugPrint('Parcl background check failed: $e');
    }
    // Always report success: a failed pass is not retried early, the next
    // scheduled one simply runs.
    return true;
  });
}
