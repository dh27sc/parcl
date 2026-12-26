import 'dart:ui' show DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/parcl_breakpoints.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../detail/screens/detail_screen.dart';
import '../../home/providers/parcels_provider.dart';
import '../../home/providers/selected_parcel_provider.dart';
import '../../home/screens/home_screen.dart';

/// Unfolded: the list on the left, the selected parcel on the right. Both
/// panes are the phone's own pages, so nothing is shown or hidden by
/// unfolding; there is only more room.
class TwoPaneScreen extends ConsumerWidget {
  const TwoPaneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.parclColors;
    final selected = ref.watch(selectedParcelProvider);
    final hasParcels = ref.watch(parcelsProvider).isNotEmpty;

    // Pin whichever parcel the pane opened on, so it stays put when a
    // refresh moves it to another status or out of the current view.
    if (selected != null && ref.read(selectedParcelIdProvider) != selected.id) {
      final id = selected.id;
      Future.microtask(
        () => ref.read(selectedParcelIdProvider.notifier).state = id,
      );
    }
    final media = MediaQuery.of(context);
    final width = media.size.width;

    // Split on the fold when the window has a vertical one, so no control
    // straddles it; otherwise give the list a comfortable fixed share.
    double? foldX;
    for (final f in media.displayFeatures) {
      final vertical = f.bounds.height > f.bounds.width;
      if (vertical &&
          (f.type == DisplayFeatureType.fold ||
              f.type == DisplayFeatureType.hinge)) {
        foldX = f.bounds.left;
      }
    }
    final listWidth = (foldX != null && foldX > 280 && foldX < width - 280)
        ? foldX
        : (width * 0.42).clamp(
            ParclBreakpoints.listPaneMin,
            ParclBreakpoints.listPaneMax,
          );

    return Scaffold(
      backgroundColor: c.bg,
      body: Row(
        children: [
          SizedBox(
            width: listWidth,
            child: ParcelListPage(
              selectedId: selected?.id,
              onOpen: (p) =>
                  ref.read(selectedParcelIdProvider.notifier).state = p.id,
            ),
          ),
          Container(width: 1, color: c.separator),
          Expanded(
            child: selected == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hasParcels ? 'No parcel selected' : 'No parcels yet',
                            style: T.headline,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasParcels
                                ? 'Pick one on the left to see its tracking.'
                                : 'Tracking details appear here once you add a parcel.',
                            style: T.callout.copyWith(color: c.text2),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                // Keyed by parcel so the scroll position and the bar reset
                // when another parcel is picked.
                : ParcelDetailPage(key: ValueKey(selected.id), parcel: selected),
          ),
        ],
      ),
    );
  }
}
