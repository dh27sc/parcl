import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../data/models/delivery_status.dart';
import '../../../services/background/background_refresh.dart';
import '../../../services/notifications/notification_service.dart';
import '../../../services/storage/preferences_service.dart';
import '../../../shared/widgets/blur_page.dart';
import '../../../shared/widgets/controls.dart';
import '../../home/providers/parcels_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late bool _notify = PreferencesService.notificationsEnabled;

  Future<void> _setNotify(bool on) async {
    setState(() => _notify = on);
    await PreferencesService.setNotificationsEnabled(on);
    if (!ParclConfig.live) return;
    var allowed = true;
    if (on) {
      await PreferencesService.setNotificationsAsked();
      allowed = await NotificationService.requestPermission();
    }
    await BackgroundRefresh.sync(
      hasActiveParcels: ref
          .read(parcelsProvider)
          .any((p) => p.deliveryStatus.isActive),
    );
    if (!allowed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          'Notifications are blocked for Parcl. Allow them in the phone’s settings.',
        ),
      ));
    }
  }

  Future<void> _test() async {
    if (!ParclConfig.live) return;
    final allowed = await NotificationService.requestPermission();
    if (allowed) {
      await NotificationService.showTest();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          'Notifications are blocked for Parcl. Allow them in the phone’s settings.',
        ),
      ));
    }
  }

  static const _modes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final mode = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: c.bg,
      body: BlurPage(
        title: 'Settings',
        maxContentWidth: 560,
        leading: CircleButton(
          icon: Icons.arrow_back_rounded,
          label: 'Back',
          plain: true,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        slivers: [
          SliverList.list(
            children: [
              Group(
                header: 'Appearance',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Segmented(
                          options: const ['System', 'Light', 'Dark'],
                          selected: _modes.indexOf(mode),
                          onSelect: (i) =>
                              ref.read(themeProvider.notifier).set(_modes[i]),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'System follows your phone’s light or dark setting.',
                          style: T.footnote.copyWith(color: c.text2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Group(
                header: 'Notifications',
                children: withHairlines([
                  InkWell(
                    onTap: () => _setNotify(!_notify),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Delivery updates', style: T.callout),
                          ),
                          Switch(
                            value: _notify,
                            onChanged: _setNotify,
                            activeThumbColor: c.onPrimary,
                            activeTrackColor: c.primary,
                            inactiveThumbColor: c.text3,
                            inactiveTrackColor: c.surface2,
                            trackOutlineColor:
                                const WidgetStatePropertyAll(Colors.transparent),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_notify)
                    InfoRow(
                      label: 'Send a test notification',
                      value: '',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onTap: _test,
                    ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  'Parcl checks parcels that are still on their way about '
                  'every two hours and tells you when one is out for '
                  'delivery, delivered, ready for pickup or delayed. It '
                  'stops checking once everything is delivered. If updates '
                  'arrive late, set Parcl’s battery use to unrestricted in '
                  'the phone’s settings.',
                  style: T.caption.copyWith(color: c.text3),
                ),
              ),
              const SizedBox(height: 24),
              Group(
                header: 'About',
                children: withHairlines(const [
                  InfoRow(label: 'Version', value: '1.0.0'),
                  InfoRow(label: 'Developer', value: ParclConfig.developer),
                  InfoRow(
                    label: 'Tracking data',
                    value: 'Cainiao and Ship24',
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  'Parcl follows parcels on their way to Seychelles. Tracking '
                  'numbers are sent to the tracking services above to look '
                  'them up; your list is stored on this device.',
                  style: T.caption.copyWith(color: c.text3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
