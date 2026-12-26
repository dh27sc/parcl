import '../../data/models/parcel.dart';
import '../../data/models/parcel_status.dart';
import '../../data/models/scan_event.dart';
import 'tracking_models.dart';

/// Maps Ship24 API responses to app domain models.
class TrackingMapper {
  /// Accent colors assigned to new parcels (cycles through the palette).
  static const _accentColors = [
    '#6c6cf0', // periwinkle
    '#f0563a', // coral
    '#a6dbe8', // sky
    '#f3c33e', // yellow
    '#efe7d7', // cream
  ];

  static int _colorIndex = 0;

  /// Map a Ship24 tracking response to a new [Parcel].
  static Parcel fromTrackingResponse(
    Ship24TrackingResponse response, {
    String? existingId,
    String? existingColor,
  }) {
    final tracker = response.tracker;
    final shipment = response.shipment;
    final events = response.events;

    // Determine status from shipment milestone or first event.
    final milestone = shipment?.statusMilestone ?? 'pending';
    final status = _milestoneToStatus(milestone);
    final statusColor = _statusToColor(status);

    // Newest first, whatever order the API used. Only the newest event is
    // the current one; the rest are history.
    final ordered = [...events]..sort((a, b) {
        final ta = DateTime.tryParse(a.occurrenceDatetime);
        final tb = DateTime.tryParse(b.occurrenceDatetime);
        if (ta == null || tb == null) return 0;
        return tb.compareTo(ta);
      });
    final scanEvents = [
      for (var i = 0; i < ordered.length; i++) _mapEvent(ordered[i], i == 0),
    ];

    // Determine carrier from events or courier code.
    final carrierCode = ordered.isNotEmpty
        ? (ordered.first.courierCode ?? 'UNKNOWN')
        : 'UNKNOWN';
    final carrier = carrierCode.toUpperCase();

    // ETA from delivery estimate.
    final eta = _formatEta(shipment?.delivery?.estimatedDeliveryDate);

    // Pick accent color.
    final color = existingColor ?? _nextColor();

    return Parcel(
      id: existingId ?? tracker.trackerId,
      item: tracker.trackingNumber,
      color: color,
      carrier: carrier,
      track: tracker.trackingNumber,
      status: status,
      statusColor: statusColor,
      eta: eta,
      etaWindow: _extractWindow(eta),
      distance: '—',
      drop: 'Front door',
      events: scanEvents,
    );
  }

  /// Update an existing parcel with fresh tracking data.
  static Parcel updateParcel(Parcel existing, Ship24TrackingResponse response) {
    return fromTrackingResponse(
      response,
      existingId: existing.id,
      existingColor: existing.color,
    ).copyWith(
      item: existing.item, // preserve user-given name
      drop: existing.drop,
    );
  }

  static String _milestoneToStatus(String milestone) {
    switch (milestone.toLowerCase()) {
      case 'delivered':
        return 'DELIVERED';
      case 'out_for_delivery':
        return 'OUT FOR DELIVERY';
      case 'in_transit':
        return 'IN TRANSIT';
      case 'info_received':
        return 'INFO RECEIVED';
      case 'available_for_pickup':
        return 'AVAILABLE FOR PICKUP';
      case 'failed_attempt':
        return 'FAILED ATTEMPT';
      case 'exception':
        return 'DELAYED';
      default:
        return 'PENDING';
    }
  }

  static String _statusToColor(String status) {
    switch (status) {
      case 'DELAYED':
      case 'FAILED ATTEMPT':
        return '#f0563a'; // coral
      default:
        return '#f3c33e'; // yellow/transit
    }
  }

  static ScanEvent _mapEvent(Ship24Event e, bool newest) {
    final label = e.status ?? e.statusMilestone;
    final time = _formatEventTime(e.occurrenceDatetime);
    final location = e.location ?? '';
    final meta = location.isNotEmpty ? '$time · $location' : time;

    final milestone = e.statusMilestone.toLowerCase();
    final problem = milestone == 'exception' || milestone == 'failed_attempt';

    return ScanEvent(
      label: label,
      meta: meta,
      state: problem
          ? ParcelEventState.alert
          : newest
              ? ParcelEventState.active
              : ParcelEventState.done,
    );
  }

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  /// Whole calendar days from today to [date]; negative when in the past.
  static int _daysFromToday(DateTime date, DateTime now) {
    final a = DateTime(now.year, now.month, now.day);
    final b = DateTime(date.year, date.month, date.day);
    return b.difference(a).inDays;
  }

  static String _formatEta(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'TBD';
    final date = DateTime.tryParse(isoDate);
    if (date == null) return 'TBD';
    final days = _daysFromToday(date.toLocal(), DateTime.now());
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days > 1 && days < 7) return _weekdays[date.weekday - 1];
    return '${date.day} ${_months[date.month - 1]}';
  }

  static String _extractWindow(String eta) {
    if (eta.contains('·')) {
      return eta.split('·').last.trim();
    }
    return eta;
  }

  static String _formatEventTime(String isoDate) {
    final date = DateTime.tryParse(isoDate);
    return date == null ? isoDate : formatEventTime(date.toLocal());
  }

  /// "8:12 AM" today, then "Yesterday", a weekday, and "19 Dec" beyond a week.
  static String formatEventTime(DateTime date, {DateTime? now}) {
    final days = -_daysFromToday(date, now ?? DateTime.now());
    if (days <= 0) {
      final minute = date.minute.toString().padLeft(2, '0');
      final amPm = date.hour >= 12 ? 'PM' : 'AM';
      final h12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
      return '$h12:$minute $amPm';
    }
    if (days == 1) return 'Yesterday';
    if (days < 7) return _weekdays[date.weekday - 1];
    return '${date.day} ${_months[date.month - 1]}';
  }

  static String _nextColor() {
    final color = _accentColors[_colorIndex % _accentColors.length];
    _colorIndex++;
    return color;
  }
}
