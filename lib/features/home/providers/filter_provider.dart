import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/delivery_status.dart';
import '../../../data/models/parcel.dart';
import 'parcels_provider.dart';

/// Which parcels the list shows. Active is the default: what is still on its
/// way. Delivered parcels stay out of the way until asked for.
enum ParcelView { active, delivered, all }

final parcelViewProvider = StateProvider<ParcelView>((ref) => ParcelView.active);

/// One status and the parcels in it.
class ParcelSection {
  final DeliveryStatus status;
  final List<Parcel> parcels;

  const ParcelSection(this.status, this.parcels);
}

class ParcelCounts {
  final int active;
  final int delivered;
  final int attention;
  final int outForDelivery;

  const ParcelCounts({
    required this.active,
    required this.delivered,
    required this.attention,
    required this.outForDelivery,
  });

  int get total => active + delivered;
}

final parcelCountsProvider = Provider<ParcelCounts>((ref) {
  final parcels = ref.watch(parcelsProvider);
  var active = 0, delivered = 0, attention = 0, out = 0;
  for (final p in parcels) {
    final s = p.deliveryStatus;
    if (s.isActive) {
      active++;
    } else {
      delivered++;
    }
    if (s.needsAttention) attention++;
    if (s == DeliveryStatus.outForDelivery) out++;
  }
  return ParcelCounts(
    active: active,
    delivered: delivered,
    attention: attention,
    outForDelivery: out,
  );
});

/// The parcel the home screen leads with: the one closest to arriving.
/// Out for delivery beats waiting at the post office, which beats a problem,
/// which beats the rest.
final nextUpProvider = Provider<Parcel?>((ref) {
  const order = [
    DeliveryStatus.outForDelivery,
    DeliveryStatus.pickup,
    DeliveryStatus.exception,
    DeliveryStatus.inTransit,
    DeliveryStatus.pending,
  ];
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  Parcel? best;
  var bestRank = order.length;
  for (final p in ref.watch(parcelsProvider)) {
    final rank = order.indexOf(p.deliveryStatus);
    if (rank < 0) continue;
    // Among equals, one with a delivery estimate is the better lead, then
    // the more recently updated.
    var better = false;
    if (best != null && rank == bestRank) {
      better = p.hasEta != best.hasEta
          ? p.hasEta
          : (p.updatedAt ?? epoch).isAfter(best.updatedAt ?? epoch);
    }
    if (rank < bestRank || better) {
      best = p;
      bestRank = rank;
    }
  }
  return best;
});

/// The list, grouped by status in the order of [DeliveryStatus]: problems
/// and pickups first, then what arrives soonest, delivered last. Within a
/// status, the most recently updated parcel comes first.
final parcelSectionsProvider = Provider<List<ParcelSection>>((ref) {
  final parcels = ref.watch(parcelsProvider);
  final view = ref.watch(parcelViewProvider);
  // The Active view leads with this parcel on its own card, so the list
  // below does not repeat it.
  final lead =
      view == ParcelView.active ? ref.watch(nextUpProvider)?.id : null;

  final byStatus = <DeliveryStatus, List<Parcel>>{};
  for (final p in parcels) {
    final s = p.deliveryStatus;
    final show = switch (view) {
      ParcelView.active => s.isActive,
      ParcelView.delivered => !s.isActive,
      ParcelView.all => true,
    };
    if (show && p.id != lead) byStatus.putIfAbsent(s, () => []).add(p);
  }

  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  return [
    for (final s in DeliveryStatus.values)
      if (byStatus[s] case final list?)
        ParcelSection(
          s,
          // List.sort is not stable; fall back to the stored order.
          [...list]..sort((a, b) {
              final byTime = (b.updatedAt ?? epoch).compareTo(a.updatedAt ?? epoch);
              return byTime != 0
                  ? byTime
                  : parcels.indexOf(a).compareTo(parcels.indexOf(b));
            }),
        ),
  ];
});

/// The visible parcels in display order.
final visibleParcelsProvider = Provider<List<Parcel>>((ref) {
  final lead = ref.watch(parcelViewProvider) == ParcelView.active
      ? ref.watch(nextUpProvider)
      : null;
  return [
    ?lead,
    for (final s in ref.watch(parcelSectionsProvider)) ...s.parcels,
  ];
});
