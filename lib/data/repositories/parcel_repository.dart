import '../models/parcel.dart';

abstract class ParcelRepository {
  List<Parcel> getAllParcels();
  Future<void> addParcel(Parcel parcel);
  Future<void> removeParcel(String id);
  Future<void> updateParcel(Parcel parcel);
}
