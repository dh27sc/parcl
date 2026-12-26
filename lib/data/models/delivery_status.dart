import 'package:flutter/material.dart';

import '../../core/theme/parcl_colors.dart';
import 'parcel.dart';

/// What a parcel is doing, reduced to the handful of states a person acts on.
///
/// Tracking providers hand back free-form status strings; [fromRaw] folds
/// them into these. Declared in the order the home screen lists them: the
/// states that need the person first, the settled one last.
enum DeliveryStatus {
  exception,
  pickup,
  outForDelivery,
  inTransit,
  pending,
  delivered;

  static DeliveryStatus fromRaw(String raw) {
    final s = raw.toUpperCase().replaceAll('_', ' ').trim();
    if (s.contains('OUT FOR DELIVERY') || s == 'ARRIVING') {
      return outForDelivery;
    }
    if (s.contains('PICKUP') || s.contains('PICK UP')) return pickup;
    if (s.contains('DELAY') ||
        s.contains('EXCEPTION') ||
        s.contains('FAIL') ||
        s.contains('RETURN') ||
        s.contains('UNDELIVER')) {
      return exception;
    }
    if (s.contains('DELIVERED') || s == 'SIGNIN' || s == 'SIGN IN') {
      return delivered;
    }
    if (s.contains('TRANSIT') ||
        s == 'TRANSPORT' ||
        s == 'DELIVERING' ||
        s == 'ACCEPTED' ||
        s == 'ACCEPT') {
      return inTransit;
    }
    return pending;
  }

  /// Heading of this status's section on the home screen.
  String get sectionTitle => switch (this) {
        exception => 'Needs attention',
        pickup => 'Ready for pickup',
        outForDelivery => 'Out for delivery',
        inTransit => 'In transit',
        pending => 'Awaiting carrier',
        delivered => 'Delivered',
      };

  IconData get icon => switch (this) {
        exception => Icons.error_outline_rounded,
        pickup => Icons.storefront_outlined,
        outForDelivery => Icons.local_shipping_outlined,
        inTransit => Icons.north_east_rounded,
        pending => Icons.schedule_rounded,
        delivered => Icons.check_rounded,
      };

  Color color(ParclThemeColors c) => switch (this) {
        exception => c.danger,
        pickup => c.warning,
        outForDelivery => c.tint,
        inTransit => c.text,
        pending => c.text3,
        delivered => c.success,
      };

  /// Still on its way, so it belongs on the home screen by default.
  bool get isActive => this != delivered;

  bool get needsAttention => this == exception || this == pickup;
}

extension ParcelDelivery on Parcel {
  DeliveryStatus get deliveryStatus => DeliveryStatus.fromRaw(status);

  /// The status in words, keeping the provider's detail where it says more
  /// than the group does ("Delivery attempt failed" rather than "Exception").
  String get statusLabel {
    final s = status.toUpperCase().replaceAll('_', ' ').trim();
    switch (deliveryStatus) {
      case DeliveryStatus.exception:
        if (s.contains('FAIL')) return 'Delivery attempt failed';
        if (s.contains('RETURN')) return 'Returning to sender';
        if (s.contains('DELAY')) return 'Delayed';
        return 'Problem with delivery';
      case DeliveryStatus.pickup:
        return 'Ready for pickup';
      case DeliveryStatus.outForDelivery:
        return 'Out for delivery';
      case DeliveryStatus.inTransit:
        return 'In transit';
      case DeliveryStatus.pending:
        if (s.contains('INFO RECEIVED')) return 'Label created';
        return 'Awaiting carrier';
      case DeliveryStatus.delivered:
        return 'Delivered';
    }
  }

  bool get hasEta => eta.isNotEmpty && eta != 'TBD';

  /// The carrier as a name rather than a shouted code.
  String get carrierName {
    if (carrier.isEmpty || carrier == 'UNKNOWN') return 'Unknown carrier';
    const keep = {'DHL', 'UPS', 'USPS', 'EMS', 'DPD', 'GLS', 'TNT', 'SF'};
    return carrier
        .replaceAll(RegExp(r'[-_]+'), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
      if (keep.contains(w.toUpperCase()) ||
          w.length <= 2 ||
          w.contains(RegExp(r'\d'))) {
        return w.toUpperCase();
      }
      if (w.toLowerCase() == 'fedex') return 'FedEx';
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  /// True when the person has given the parcel a name of its own.
  bool get isNamed => item.trim().isNotEmpty && item.trim() != track.trim();

  /// Where and when the latest scan happened, split from "time · place".
  String? get lastLocation {
    if (events.isEmpty) return null;
    final parts = events.first.meta.split(' · ');
    if (parts.length < 2) return null;
    final place = parts.sublist(1).join(' · ').trim();
    // Some carriers put their own name where the place should be.
    final carrierWord = carrier.split(RegExp(r'[-_ ]')).first.toLowerCase();
    if (place.isEmpty || place.toLowerCase() == carrierWord) return null;
    return place;
  }

  String? get lastEventTime {
    if (events.isEmpty) return null;
    final time = events.first.meta.split(' · ').first.trim();
    return time.isEmpty ? null : time;
  }
}

/// "Just now", "12 min ago", "3 h ago", "Yesterday", "4 days ago".
String relativeTime(DateTime then, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(then);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays == 1) return 'Yesterday';
  return '${diff.inDays} days ago';
}
