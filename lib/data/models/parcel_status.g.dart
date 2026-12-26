// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parcel_status.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParcelEventStateAdapter extends TypeAdapter<ParcelEventState> {
  @override
  final int typeId = 2;

  @override
  ParcelEventState read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ParcelEventState.active;
      case 1:
        return ParcelEventState.done;
      case 2:
        return ParcelEventState.alert;
      case 3:
        return ParcelEventState.future;
      default:
        return ParcelEventState.active;
    }
  }

  @override
  void write(BinaryWriter writer, ParcelEventState obj) {
    switch (obj) {
      case ParcelEventState.active:
        writer.writeByte(0);
        break;
      case ParcelEventState.done:
        writer.writeByte(1);
        break;
      case ParcelEventState.alert:
        writer.writeByte(2);
        break;
      case ParcelEventState.future:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParcelEventStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
