import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/extensions/build_context_ext.dart';
import '../core/theme/parcl_typography.dart';
import '../data/models/parcel.dart';
import '../features/home/providers/parcels_provider.dart';
import '../features/home/widgets/add_parcel_dialog.dart';
import '../features/home/widgets/edit_parcel_dialog.dart';
import 'widgets/controls.dart';

/// Everything that can be done to a parcel, in one place, so the phone and
/// the two-pane layout offer exactly the same actions.

Future<void> showAddParcel(BuildContext context) {
  return showDialog(context: context, builder: (_) => const AddParcelDialog());
}

Future<void> showRenameParcel(BuildContext context, Parcel parcel) {
  return showDialog(
    context: context,
    builder: (_) => EditParcelDialog(parcel: parcel),
  );
}

Future<void> copyTrackingNumber(BuildContext context, Parcel parcel) async {
  await Clipboard.setData(ClipboardData(text: parcel.track));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(
      content: Text('Tracking number copied'),
      duration: Duration(seconds: 2),
    ));
}

/// Asks first, then removes the parcel. True when it was removed.
Future<bool> confirmDeleteParcel(
  BuildContext context,
  WidgetRef ref,
  Parcel parcel,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => ParclDialog(
      title: 'Stop tracking this parcel?',
      subtitle:
          '${parcel.item} will be removed from your list. You can add it again with its tracking number.',
      children: [
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                text: 'Cancel',
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                text: 'Remove',
                destructive: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  if (ok != true) return false;
  await ref.read(parcelsProvider.notifier).removeParcel(parcel.id);
  return true;
}

/// The action sheet for a parcel: rename, copy its number, remove.
Future<void> showParcelActions(
  BuildContext context,
  WidgetRef ref,
  Parcel parcel,
) {
  final c = context.parclColors;
  return showModalBottomSheet(
    context: context,
    backgroundColor: c.isDark ? c.surface : c.bg,
    elevation: 0,
    showDragHandle: false,
    constraints: const BoxConstraints(maxWidth: 480),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(R.dialog)),
    ),
    builder: (sheet) {
      Widget action(
        IconData icon,
        String text,
        VoidCallback run, {
        Color? color,
      }) {
        return InkWell(
          onTap: () {
            Navigator.of(sheet).pop();
            run();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color ?? c.text),
                const SizedBox(width: 14),
                Text(text, style: T.body.copyWith(color: color ?? c.text)),
              ],
            ),
          ),
        );
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: c.surface3 == c.bg ? c.surface2 : c.surface3,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    parcel.item,
                    style: T.headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    parcel.track,
                    style: T.numbers.copyWith(color: c.text2),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: c.separator),
            const SizedBox(height: 4),
            action(Icons.edit_outlined, 'Rename',
                () => showRenameParcel(context, parcel)),
            action(Icons.copy_rounded, 'Copy tracking number',
                () => copyTrackingNumber(context, parcel)),
            action(
              Icons.delete_outline_rounded,
              'Stop tracking',
              () => confirmDeleteParcel(context, ref, parcel),
              color: c.danger,
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
