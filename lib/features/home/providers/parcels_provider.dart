import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/parcel.dart';
import '../../../data/repositories/local_parcel_repository.dart';
import '../../../data/repositories/parcel_repository.dart';
import '../../../services/tracking/tracking_service.dart';

final parcelRepositoryProvider = Provider<ParcelRepository>((ref) {
  return LocalParcelRepository();
});

final parcelsProvider =
    StateNotifierProvider<ParcelsNotifier, List<Parcel>>((ref) {
  final repo = ref.read(parcelRepositoryProvider);
  return ParcelsNotifier(repo);
});

class ParcelsNotifier extends StateNotifier<List<Parcel>> {
  final ParcelRepository _repo;

  ParcelsNotifier(this._repo) : super([]) {
    load();
  }

  void load() {
    state = _repo.getAllParcels();
  }

  Future<void> addParcel(Parcel parcel) async {
    await _repo.addParcel(parcel.copyWith(updatedAt: DateTime.now()));
    load();
  }

  Future<void> removeParcel(String id) async {
    await _repo.removeParcel(id);
    load();
  }

  Future<void> updateParcel(Parcel parcel) async {
    await _repo.updateParcel(parcel);
    load();
  }

  /// Refresh a single parcel from the tracking API.
  Future<void> refreshParcel(
      String parcelId, TrackingService trackingService) async {
    final parcel = state.firstWhere((p) => p.id == parcelId);
    final updated = await trackingService.refreshParcel(parcel);
    await _repo.updateParcel(_stamp(parcel, updated));
    load();
  }

  /// Refresh every parcel. Returns how many could not be refreshed.
  Future<int> refreshAll(TrackingService trackingService) async {
    var failed = 0;
    for (final parcel in state) {
      try {
        final updated = await trackingService.refreshParcel(parcel);
        await _repo.updateParcel(_stamp(parcel, updated));
      } catch (_) {
        failed++;
      }
    }
    load();
    return failed;
  }

  /// The tracking service hands back the parcel it was given when no
  /// provider answered, so only a different object counts as fresh data.
  Parcel _stamp(Parcel before, Parcel after) {
    if (identical(before, after)) return before;
    return after.copyWith(updatedAt: DateTime.now());
  }
}
