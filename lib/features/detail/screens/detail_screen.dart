import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/parcl_breakpoints.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../data/models/delivery_status.dart';
import '../../../data/models/parcel.dart';
import '../../../services/tracking/tracking_provider.dart';
import '../../../shared/parcel_actions.dart';
import '../../../shared/widgets/blur_page.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/parcel_row.dart';
import '../../home/providers/parcels_provider.dart';
import '../../home/providers/selected_parcel_provider.dart';
import '../widgets/tracking_timeline.dart';

/// Everything about one parcel. It is a pushed screen on a phone and the
/// right pane when unfolded; the content and the actions are identical, the
/// phone only adds a back button.
class ParcelDetailPage extends ConsumerStatefulWidget {
  final Parcel parcel;
  final bool showBack;

  const ParcelDetailPage({
    super.key,
    required this.parcel,
    this.showBack = false,
  });

  @override
  ConsumerState<ParcelDetailPage> createState() => _ParcelDetailPageState();
}

class _ParcelDetailPageState extends ConsumerState<ParcelDetailPage> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await ref
          .read(parcelsProvider.notifier)
          .refreshParcel(widget.parcel.id, ref.read(trackingServiceProvider));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't refresh tracking")),
        );
      }
    }
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final parcel = widget.parcel;
    final status = parcel.deliveryStatus;
    final latest = parcel.events.isEmpty ? null : parcel.events.first;
    final updatedAt = parcel.updatedAt;

    return BlurPage(
      title: parcel.item,
      subtitle: Text(
        parcel.isNamed
            ? '${parcel.carrierName} · ${parcel.track}'
            : parcel.carrierName,
      ),
      onRefresh: _refresh,
      leading: widget.showBack
          ? CircleButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              plain: true,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      actions: [
        CircleButton(
          icon: Icons.refresh_rounded,
          label: 'Refresh',
          plain: true,
          busy: _refreshing,
          onPressed: _refresh,
        ),
        CircleButton(
          icon: Icons.more_horiz_rounded,
          label: 'More actions',
          plain: true,
          onPressed: () => showParcelActions(context, ref, parcel),
        ),
      ],
      slivers: [
        SliverList.list(
          children: [
            Group(
              children: withHairlines([
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      StatusTile(status: status, size: 44),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              parcel.statusLabel,
                              style: T.headline.copyWith(
                                color: status.needsAttention
                                    ? status.color(c)
                                    : c.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              latest == null || latest.label.isEmpty
                                  ? 'No scans from the carrier yet'
                                  : latest.label,
                              style: T.subhead.copyWith(color: c.text2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (status != DeliveryStatus.delivered)
                  InfoRow(
                    label: 'Estimated delivery',
                    value: parcel.hasEta ? parcel.eta : 'Not available yet',
                    valueStyle: parcel.hasEta
                        ? null
                        : T.callout.copyWith(color: c.text3),
                  ),
                if (parcel.lastLocation != null)
                  InfoRow(label: 'Last location', value: parcel.lastLocation!),
                if (parcel.lastEventTime != null)
                  InfoRow(
                    label: status == DeliveryStatus.delivered
                        ? 'Delivered'
                        : 'Last scan',
                    value: parcel.lastEventTime!,
                  ),
              ]),
            ),
            const SizedBox(height: 24),
            Group(
              header: 'Shipment',
              children: withHairlines([
                InfoRow(label: 'Carrier', value: parcel.carrierName),
                InfoRow(
                  label: 'Tracking number',
                  value: parcel.track,
                  valueStyle: T.numbers,
                  trailingIcon: Icons.copy_rounded,
                  semanticsHint: 'Copies the tracking number',
                  onTap: () => copyTrackingNumber(context, parcel),
                ),
                if (updatedAt != null)
                  InfoRow(
                    label: 'Last checked',
                    value: relativeTime(updatedAt),
                  ),
              ]),
            ),
            const SizedBox(height: 24),
            Group(
              header: 'Tracking history',
              trailing: parcel.events.isEmpty
                  ? null
                  : Text(parcel.events.length == 1
                      ? '1 scan'
                      : '${parcel.events.length} scans'),
              children: [
                if (parcel.events.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Nothing yet. Scans appear here once the carrier has '
                      'the parcel.',
                      style: T.subhead.copyWith(color: c.text2),
                    ),
                  )
                else
                  TrackingTimeline(
                    events: parcel.events,
                    currentColor: status.color(c),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The phone's detail route.
class DetailScreen extends ConsumerWidget {
  final String parcelId;

  const DetailScreen({super.key, required this.parcelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parcels = ref.watch(parcelsProvider);
    final index = parcels.indexWhere((p) => p.id == parcelId);
    final wide =
        MediaQuery.sizeOf(context).width >= ParclBreakpoints.twoPane;

    // Leave when the parcel is gone, and when the device unfolds: the
    // two-pane layout underneath then shows this parcel in its detail pane.
    if (index == -1 || wide) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        if (index != -1) {
          ref.read(selectedParcelIdProvider.notifier).state = parcelId;
        }
        Navigator.of(context).maybePop();
      });
      if (index == -1) {
        return Scaffold(backgroundColor: context.parclColors.bg);
      }
    }

    return Scaffold(
      backgroundColor: context.parclColors.bg,
      body: ParcelDetailPage(parcel: parcels[index], showBack: true),
    );
  }
}
