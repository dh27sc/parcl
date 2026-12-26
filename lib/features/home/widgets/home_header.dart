import 'package:flutter/material.dart';

import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../data/models/delivery_status.dart';
import '../../../data/models/parcel.dart';
import '../providers/filter_provider.dart';

/// The home screen's opening: today's date, then how many parcels are on
/// the way.
class HomeHeader extends StatelessWidget {
  final ParcelCounts counts;

  const HomeHeader({super.key, required this.counts});

  /// How much of the header scrolls away before the bar shows its title.
  static const double collapseAfter = 52;

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final now = DateTime.now();
    final date =
        '${_days[now.weekday - 1]} ${now.day} ${_months[now.month - 1]}';

    final lead = counts.total == 0
        ? 'No parcels yet'
        : counts.active == 0
            ? 'All delivered'
            : counts.active == 1
                ? '1 parcel on the way'
                : '${counts.active} parcels on the way';

    return Semantics(
      header: true,
      label: lead,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(date, style: T.label.copyWith(color: c.text2)),
          const SizedBox(height: 6),
          Text(lead, style: T.largeTitle),
        ],
      ),
    );
  }
}

/// The parcel closest to arriving, given room: where it is in the journey,
/// what last happened to it, and when it is due.
class NextUpCard extends StatelessWidget {
  final Parcel parcel;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NextUpCard({
    super.key,
    required this.parcel,
    required this.onTap,
    required this.onLongPress,
    this.selected = false,
  });

  static const _steps = [
    'Shipped',
    'In transit',
    'Out for delivery',
    'Delivered',
  ];

  /// How many of [_steps] the parcel has reached.
  static int _reached(DeliveryStatus s) => switch (s) {
    DeliveryStatus.pending => 0,
    DeliveryStatus.inTransit || DeliveryStatus.exception => 2,
    DeliveryStatus.outForDelivery || DeliveryStatus.pickup => 3,
    DeliveryStatus.delivered => 4,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final status = parcel.deliveryStatus;
    final color = status.color(c);
    final reached = _reached(status);
    final latest = parcel.events.isEmpty ? null : parcel.events.first;

    final where = [?parcel.lastEventTime, ?parcel.lastLocation].join(' · ');

    return Semantics(
      button: true,
      selected: selected,
      label:
          'Next up: ${parcel.item}, ${parcel.statusLabel}'
          '${parcel.hasEta ? ', estimated ${parcel.eta}' : ''}',
      hint: 'Long press for actions',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.surface2 : c.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(status.icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        parcel.statusLabel,
                        style: T.label.copyWith(color: color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (parcel.hasEta)
                      Text(
                        'Est. ${parcel.eta.split(' · ').first}',
                        style: T.label.copyWith(color: c.text2),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  parcel.item,
                  style: T.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  latest == null || latest.label.isEmpty
                      ? 'Waiting for the carrier’s first scan'
                      : latest.label,
                  style: T.subhead.copyWith(color: c.text2),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (var i = 0; i < _steps.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: i < reached
                                ? color
                                : (selected ? c.surface3 : c.surface2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        parcel.isNamed
                            ? '${parcel.carrierName} · ${parcel.track}'
                            : parcel.carrierName,
                        style: T.footnote.copyWith(color: c.text3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (where.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          where,
                          style: T.footnote.copyWith(color: c.text3),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
