// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parcel.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParcelAdapter extends TypeAdapter<Parcel> {
  @override
  final int typeId = 0;

  @override
  Parcel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Parcel(
      id: fields[0] as String,
      item: fields[1] as String,
      color: fields[2] as String,
      carrier: fields[3] as String,
      track: fields[4] as String,
      status: fields[5] as String,
      statusColor: fields[6] as String,
      eta: fields[7] as String,
      etaWindow: fields[8] as String,
      distance: fields[9] as String,
      drop: fields[10] as String,
      events: (fields[11] as List).cast<ScanEvent>(),
      updatedAt: fields[12] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Parcel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.item)
      ..writeByte(2)
      ..write(obj.color)
      ..writeByte(3)
      ..write(obj.carrier)
      ..writeByte(4)
      ..write(obj.track)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.statusColor)
      ..writeByte(7)
      ..write(obj.eta)
      ..writeByte(8)
      ..write(obj.etaWindow)
      ..writeByte(9)
      ..write(obj.distance)
      ..writeByte(10)
      ..write(obj.drop)
      ..writeByte(11)
      ..write(obj.events)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParcelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
