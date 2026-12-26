import 'package:hive/hive.dart';

part 'parcel_status.g.dart';

@HiveType(typeId: 2)
enum ParcelEventState {
  @HiveField(0)
  active,
  @HiveField(1)
  done,
  @HiveField(2)
  alert,
  @HiveField(3)
  future,
}
