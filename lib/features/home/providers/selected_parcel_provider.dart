import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/parcel.dart';
import 'filter_provider.dart';
import 'parcels_provider.dart';

/// The parcel the person picked in the two-pane layout, if any.
final selectedParcelIdProvider = StateProvider<String?>((ref) => null);

/// The parcel the detail pane shows: the picked one while it still exists,
/// otherwise the first in the list, so the pane is never needlessly empty.
final selectedParcelProvider = Provider<Parcel?>((ref) {
  final all = ref.watch(parcelsProvider);
  final selectedId = ref.watch(selectedParcelIdProvider);
  for (final p in all) {
    if (p.id == selectedId) return p;
  }
  final visible = ref.watch(visibleParcelsProvider);
  return visible.isNotEmpty ? visible.first : null;
});
