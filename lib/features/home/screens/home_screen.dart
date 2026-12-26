import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../data/models/delivery_status.dart';
import '../../../data/models/parcel.dart';
import '../../../services/tracking/tracking_provider.dart';
import '../../../shared/parcel_actions.dart';
import '../../../shared/widgets/blur_page.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/parcel_row.dart';
import '../../settings/screens/settings_screen.dart';
import '../providers/filter_provider.dart';
import '../providers/parcels_provider.dart';
import '../widgets/home_header.dart';

/// The parcel list. It is the whole screen on a phone and the left pane when
/// unfolded; both get the same sections, rows and actions.
class ParcelListPage extends ConsumerStatefulWidget {
  /// Highlighted row, in the two-pane layout.
  final String? selectedId;
  final ValueChanged<Parcel> onOpen;

  const ParcelListPage({super.key, required this.onOpen, this.selectedId});

  @override
  ConsumerState<ParcelListPage> createState() => _ParcelListPageState();
}

class _ParcelListPageState extends ConsumerState<ParcelListPage> {
  bool _refreshing = false;

  Future<void> _refreshAll() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final failed = await ref
        .read(parcelsProvider.notifier)
        .refreshAll(ref.read(trackingServiceProvider));
    if (!mounted) return;
    setState(() => _refreshing = false);
    if (failed > 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(failed == 1
            ? "Couldn't refresh 1 parcel"
            : "Couldn't refresh $failed parcels"),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final parcels = ref.watch(parcelsProvider);
    final counts = ref.watch(parcelCountsProvider);
    final view = ref.watch(parcelViewProvider);
    final sections = ref.watch(parcelSectionsProvider);
    final nextUp =
        view == ParcelView.active ? ref.watch(nextUpProvider) : null;

    return BlurPage(
      title: 'Parcels',
      header: HomeHeader(counts: counts),
      headerHeight: HomeHeader.collapseAfter,
      onRefresh: parcels.isEmpty ? null : _refreshAll,
      actions: [
        if (parcels.isNotEmpty)
          CircleButton(
            icon: Icons.refresh_rounded,
            label: 'Refresh all',
            plain: true,
            busy: _refreshing,
            onPressed: _refreshAll,
          ),
        CircleButton(
          icon: Icons.settings_outlined,
          label: 'Settings',
          plain: true,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        const SizedBox(width: 2),
        CircleButton(
          icon: Icons.add_rounded,
          label: 'Track a parcel',
          primary: true,
          onPressed: () => showAddParcel(context),
        ),
      ],
      slivers: [
        if (parcels.isEmpty)
          SliverToBoxAdapter(child: _FirstRun(onAdd: () => showAddParcel(context)))
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Segmented(
                options: [
                  'Active${counts.active > 0 ? ' ${counts.active}' : ''}',
                  'Delivered${counts.delivered > 0 ? ' ${counts.delivered}' : ''}',
                  'All',
                ],
                selected: view.index,
                onSelect: (i) => ref.read(parcelViewProvider.notifier).state =
                    ParcelView.values[i],
              ),
            ),
          ),
          if (nextUp != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: sections.isEmpty ? 0 : 24),
                child: NextUpCard(
                  parcel: nextUp,
                  selected: nextUp.id == widget.selectedId,
                  onTap: () => widget.onOpen(nextUp),
                  onLongPress: () => showParcelActions(context, ref, nextUp),
                ),
              ),
            ),
          if (sections.isEmpty && nextUp == null)
            SliverToBoxAdapter(child: _EmptyView(view: view, counts: counts))
          else
            SliverList.separated(
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 24),
              itemBuilder: (context, i) {
                final section = sections[i];
                return Group(
                  header: section.status.sectionTitle,
                  trailing: Text('${section.parcels.length}'),
                  children: withHairlines(
                    [
                      for (final p in section.parcels)
                        ParcelRow(
                          key: ValueKey(p.id),
                          parcel: p,
                          selected: p.id == widget.selectedId,
                          onTap: () => widget.onOpen(p),
                          onLongPress: () => showParcelActions(context, ref, p),
                        ),
                    ],
                    inset: ParcelRow.hairlineInset,
                  ),
                );
              },
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Text(
                _footer(parcels),
                style: T.caption.copyWith(color: c.text3),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _footer(List<Parcel> parcels) {
    DateTime? latest;
    for (final p in parcels) {
      final t = p.updatedAt;
      if (t != null && (latest == null || t.isAfter(latest))) latest = t;
    }
    const hint = 'Pull down to refresh. Press and hold a parcel for more.';
    if (latest == null) return hint;
    return 'Updated ${relativeTime(latest).toLowerCase()}. $hint';
  }
}

/// Shown before anything is tracked.
class _FirstRun extends StatelessWidget {
  final VoidCallback onAdd;

  const _FirstRun({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Group(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nothing tracked yet', style: T.headline),
              const SizedBox(height: 4),
              Text(
                'Add a tracking number and Parcl follows the parcel from the '
                'seller to Seychelles, across carriers.',
                style: T.subhead.copyWith(color: c.text2),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: PrimaryButton(text: 'Track a parcel', onPressed: onAdd),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shown when the chosen view has no parcels but others do.
class _EmptyView extends StatelessWidget {
  final ParcelView view;
  final ParcelCounts counts;

  const _EmptyView({required this.view, required this.counts});

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final (title, body) = switch (view) {
      ParcelView.active => (
          'Nothing on the way',
          counts.delivered == 1
              ? 'Your 1 parcel has been delivered. It is under Delivered.'
              : 'All ${counts.delivered} parcels have been delivered. They are under Delivered.',
        ),
      ParcelView.delivered => (
          'Nothing delivered yet',
          'Parcels move here once the carrier marks them delivered.',
        ),
      ParcelView.all => ('No parcels', ''),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 12),
      child: Column(
        children: [
          Text(title, style: T.headline, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            body,
            style: T.subhead.copyWith(color: c.text2),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
