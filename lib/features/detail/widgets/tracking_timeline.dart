import 'package:flutter/material.dart';

import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../data/models/parcel_status.dart';
import '../../../data/models/scan_event.dart';

/// Scan events, newest first, joined by a thin line.
class TrackingTimeline extends StatelessWidget {
  final List<ScanEvent> events;

  /// Colour of the newest event's dot: the parcel's status colour.
  final Color currentColor;

  const TrackingTimeline({
    super.key,
    required this.events,
    required this.currentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          for (var i = 0; i < events.length; i++)
            _Event(
              event: events[i],
              first: i == 0,
              last: i == events.length - 1,
              currentColor: currentColor,
            ),
        ],
      ),
    );
  }
}

class _Event extends StatelessWidget {
  final ScanEvent event;
  final bool first;
  final bool last;
  final Color currentColor;

  const _Event({
    required this.event,
    required this.first,
    required this.last,
    required this.currentColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final alert = event.state == ParcelEventState.alert;
    final dot = alert
        ? c.danger
        : first
            ? currentColor
            : c.text3;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 12,
            child: Column(
              children: [
                // Centre the dot on the first line of text (22 tall).
                const SizedBox(height: 6),
                Container(
                  width: first ? 10 : 8,
                  height: first ? 10 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: first || alert ? dot : Colors.transparent,
                    border: Border.all(color: dot, width: 1.5),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.only(top: 4),
                      color: c.separator,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.label.isEmpty ? 'Update' : event.label,
                    style: (first ? T.bodyMedium : T.callout).copyWith(
                      color: alert
                          ? c.danger
                          : first
                              ? c.text
                              : c.text2,
                    ),
                  ),
                  if (event.meta.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.meta,
                      style: T.footnote.copyWith(color: c.text3),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
