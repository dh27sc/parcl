import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/constants/parcl_breakpoints.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../data/models/delivery_status.dart';
import '../../../data/models/parcel.dart';
import '../../../services/background/background_refresh.dart';
import '../../../services/notifications/notification_service.dart';
import '../../../services/storage/hive_service.dart';
import '../../../services/storage/preferences_service.dart';
import '../../detail/screens/detail_screen.dart';
import '../../foldable/screens/foldable_screen.dart';
import '../../home/providers/parcels_provider.dart';
import '../../home/screens/home_screen.dart';

/// One list page and one detail page, arranged for the window: stacked as
/// routes when folded, side by side when unfolded.
///
/// Also keeps the background checks in step with the app: they stand down
/// while it is on screen, and their results are read back when it returns.
class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key});

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    if (!ParclConfig.live) return;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _askToNotify(ref.read(parcelsProvider));
    });
  }

  @override
  void dispose() {
    if (ParclConfig.live) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onResume();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      PreferencesService.setAppInForeground(false);
    }
  }

  Future<void> _onResume() async {
    await PreferencesService.setAppInForeground(true);
    // A background check may have saved newer tracking meanwhile.
    try {
      await HiveService.reopen();
    } catch (_) {}
    if (mounted) ref.read(parcelsProvider.notifier).load();
  }

  /// Asks for notification permission once, and only when there is
  /// something to be notified about.
  Future<void> _askToNotify(List<Parcel> parcels) async {
    if (!PreferencesService.notificationsEnabled ||
        PreferencesService.notificationsAsked ||
        !parcels.any((p) => p.deliveryStatus.isActive)) {
      return;
    }
    await PreferencesService.setNotificationsAsked();
    try {
      await NotificationService.requestPermission();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (ParclConfig.live) {
      ref.listen(parcelsProvider, (_, parcels) {
        BackgroundRefresh.sync(
          hasActiveParcels: parcels.any((p) => p.deliveryStatus.isActive),
        ).catchError((_) {});
        _askToNotify(parcels);
      });
    }

    final wide = MediaQuery.sizeOf(context).width >= ParclBreakpoints.twoPane;
    if (wide) return const TwoPaneScreen();

    return Scaffold(
      backgroundColor: context.parclColors.bg,
      body: ParcelListPage(
        onOpen: (p) => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailScreen(parcelId: p.id)),
        ),
      ),
    );
  }
}
