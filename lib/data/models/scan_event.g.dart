// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ScanEventAdapter extends TypeAdapter<ScanEvent> {
  @override
  final int typeId = 1;

  @override
  ScanEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScanEvent(
      label: fields[0] as String,
      meta: fields[1] as String,
      state: fields[2] as ParcelEventState,
    );
  }

  @override
  void write(BinaryWriter writer, ScanEvent obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.label)
      ..writeByte(1)
      ..write(obj.meta)
      ..writeByte(2)
      ..write(obj.state);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
