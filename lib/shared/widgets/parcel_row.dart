import 'package:flutter/material.dart';

import '../../core/extensions/build_context_ext.dart';
import '../../core/theme/parcl_typography.dart';
import '../../data/models/delivery_status.dart';
import '../../data/models/parcel.dart';

/// The square tile that carries a status glyph.
class StatusTile extends StatelessWidget {
  final DeliveryStatus status;
  final double size;
  final Color? background;

  const StatusTile({
    super.key,
    required this.status,
    this.size = 40,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.surface2,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(status.icon, size: size * 0.5, color: status.color(c)),
    );
  }
}

/// One parcel in a list. The same row serves the phone list and the list
/// pane of the two-pane layout, so both show the same information.
///
/// Tap opens the parcel; long-press opens its actions.
class ParcelRow extends StatelessWidget {
  final Parcel parcel;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const ParcelRow({
    super.key,
    required this.parcel,
    required this.onTap,
    required this.onLongPress,
    this.selected = false,
  });

  /// Left inset for the hairline under a row, clearing the tile.
  static const double hairlineInset = 68;

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final status = parcel.deliveryStatus;
    final emphasised = status != DeliveryStatus.inTransit &&
        status != DeliveryStatus.pending;

    final String when;
    if (status == DeliveryStatus.delivered) {
      when = parcel.lastEventTime ?? '';
    } else if (parcel.hasEta) {
      when = 'Est. ${parcel.eta.split(' · ').first}';
    } else {
      when = parcel.lastEventTime ?? '';
    }

    // Under a heading that already names the status, the row only repeats
    // it when it has something more specific to say ("Delayed").
    final showStatus = parcel.statusLabel != status.sectionTitle;

    final secondary = [
      parcel.carrierName,
      if (parcel.isNamed) parcel.track,
    ].join(' · ');

    return Semantics(
      button: true,
      selected: selected,
      label: '${parcel.item}, ${parcel.statusLabel}, $secondary'
          '${when.isEmpty ? '' : ', $when'}',
      hint: 'Long press for actions',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.surface2 : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                StatusTile(
                  status: status,
                  background: selected ? c.surface3 : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parcel.item,
                        style: T.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        secondary,
                        style: T.footnote.copyWith(color: c.text2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Bounded, so a long status cannot squeeze out the name.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 128),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (showStatus)
                        Text(
                          parcel.statusLabel,
                          style: T.label.copyWith(
                            color: emphasised ? status.color(c) : c.text2,
                          ),
                          maxLines: 2,
                          textAlign: TextAlign.end,
                        ),
                      if (showStatus && when.isNotEmpty)
                        const SizedBox(height: 2),
                      if (when.isNotEmpty)
                        Text(
                          when,
                          style: showStatus
                              ? T.footnote.copyWith(color: c.text3)
                              : T.label.copyWith(color: c.text2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
