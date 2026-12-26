import '../../services/storage/hive_service.dart';
import '../models/parcel.dart';
import 'parcel_repository.dart';

class LocalParcelRepository implements ParcelRepository {
  @override
  List<Parcel> getAllParcels() {
    return HiveService.parcelsBox.values.toList();
  }

  @override
  Future<void> addParcel(Parcel parcel) async {
    await HiveService.parcelsBox.put(parcel.id, parcel);
  }

  @override
  Future<void> removeParcel(String id) async {
    await HiveService.parcelsBox.delete(id);
  }

  @override
  Future<void> updateParcel(Parcel parcel) async {
    await HiveService.parcelsBox.put(parcel.id, parcel);
  }
}
