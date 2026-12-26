import '../../data/models/delivery_status.dart';
import '../../data/models/parcel.dart';

/// A change in a parcel worth interrupting someone for.
class StatusChange {
  final String title;
  final String body;

  const StatusChange(this.title, this.body);
}

/// What to tell the person when [before] became [after], or null when
/// nothing they would act on has changed. A new scan inside the same status
/// is not news; neither is a parcel starting to move.
StatusChange? notableChange(Parcel before, Parcel after) {
  final was = before.deliveryStatus;
  final now = after.deliveryStatus;
  if (was == now) return null;

  final name = after.item;
  final title = switch (now) {
    DeliveryStatus.outForDelivery => '$name is out for delivery',
    DeliveryStatus.delivered => '$name was delivered',
    DeliveryStatus.pickup => '$name is ready for pickup',
    DeliveryStatus.exception => '$name: ${after.statusLabel.toLowerCase()}',
    DeliveryStatus.inTransit || DeliveryStatus.pending => null,
  };
  if (title == null) return null;

  final latest = after.events.isEmpty ? '' : after.events.first.label;
  final body = [
    if (latest.isNotEmpty) latest,
    ?after.lastLocation,
  ].join(' · ');
  return StatusChange(title, body.isEmpty ? after.carrierName : body);
}
