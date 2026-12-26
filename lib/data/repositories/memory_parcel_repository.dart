import '../models/parcel.dart';
import 'parcel_repository.dart';

/// Keeps parcels in memory only. Used by the demo mode and by tests.
class MemoryParcelRepository implements ParcelRepository {
  final Map<String, Parcel> _parcels;

  MemoryParcelRepository([List<Parcel> initial = const []])
      : _parcels = {for (final p in initial) p.id: p};

  @override
  List<Parcel> getAllParcels() => _parcels.values.toList();

  @override
  Future<void> addParcel(Parcel parcel) async => _parcels[parcel.id] = parcel;

  @override
  Future<void> removeParcel(String id) async => _parcels.remove(id);

  @override
  Future<void> updateParcel(Parcel parcel) async =>
      _parcels[parcel.id] = parcel;
}
