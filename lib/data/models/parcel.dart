import 'package:hive/hive.dart';

import 'scan_event.dart';

part 'parcel.g.dart';

@HiveType(typeId: 0)
class Parcel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String item;

  @HiveField(2)
  final String color; // hex string e.g. "#6c6cf0"

  @HiveField(3)
  final String carrier;

  @HiveField(4)
  final String track;

  @HiveField(5)
  final String status;

  @HiveField(6)
  final String statusColor; // hex string

  @HiveField(7)
  final String eta;

  @HiveField(8)
  final String etaWindow;

  @HiveField(9)
  final String distance;

  @HiveField(10)
  final String drop;

  @HiveField(11)
  final List<ScanEvent> events;

  /// When tracking was last fetched; null for parcels saved before this
  /// field existed.
  @HiveField(12)
  final DateTime? updatedAt;

  const Parcel({
    required this.id,
    required this.item,
    required this.color,
    required this.carrier,
    required this.track,
    required this.status,
    required this.statusColor,
    required this.eta,
    required this.etaWindow,
    required this.distance,
    required this.drop,
    required this.events,
    this.updatedAt,
  });

  Parcel copyWith({
    String? id,
    String? item,
    String? color,
    String? carrier,
    String? track,
    String? status,
    String? statusColor,
    String? eta,
    String? etaWindow,
    String? distance,
    String? drop,
    List<ScanEvent>? events,
    DateTime? updatedAt,
  }) {
    return Parcel(
      id: id ?? this.id,
      item: item ?? this.item,
      color: color ?? this.color,
      carrier: carrier ?? this.carrier,
      track: track ?? this.track,
      status: status ?? this.status,
      statusColor: statusColor ?? this.statusColor,
      eta: eta ?? this.eta,
      etaWindow: etaWindow ?? this.etaWindow,
      distance: distance ?? this.distance,
      drop: drop ?? this.drop,
      events: events ?? this.events,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Parcel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
