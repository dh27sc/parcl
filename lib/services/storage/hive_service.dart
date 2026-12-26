import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/parcel.dart';
import '../../data/models/parcel_status.dart';
import '../../data/models/scan_event.dart';

class HiveService {
  static const _parcelsBoxName = 'parcels';
  static late Box<Parcel> _parcelsBox;

  /// Opens storage. Safe to call again, and from the background isolate.
  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ParcelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ScanEventAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ParcelEventStateAdapter());
    }
    _parcelsBox = await Hive.openBox<Parcel>(_parcelsBoxName);
  }

  static Box<Parcel> get parcelsBox => _parcelsBox;

  /// Reads the file again, picking up anything a background refresh wrote
  /// while the app was not looking.
  static Future<void> reopen() async {
    await _parcelsBox.close();
    _parcelsBox = await Hive.openBox<Parcel>(_parcelsBoxName);
  }

  static Future<void> close() => _parcelsBox.close();
}
