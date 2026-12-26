import 'package:hive/hive.dart';

import 'parcel_status.dart';

part 'scan_event.g.dart';

@HiveType(typeId: 1)
class ScanEvent {
  @HiveField(0)
  final String label;

  @HiveField(1)
  final String meta;

  @HiveField(2)
  final ParcelEventState state;

  const ScanEvent({
    required this.label,
    required this.meta,
    required this.state,
  });

  ScanEvent copyWith({
    String? label,
    String? meta,
    ParcelEventState? state,
  }) {
    return ScanEvent(
      label: label ?? this.label,
      meta: meta ?? this.meta,
      state: state ?? this.state,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanEvent &&
          label == other.label &&
          meta == other.meta &&
          state == other.state;

  @override
  int get hashCode => Object.hash(label, meta, state);
}
