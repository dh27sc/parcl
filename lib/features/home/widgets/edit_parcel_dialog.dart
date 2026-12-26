import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/parcel.dart';
import '../../../shared/widgets/controls.dart';
import '../providers/parcels_provider.dart';

/// Renames a parcel.
class EditParcelDialog extends ConsumerStatefulWidget {
  final Parcel parcel;

  const EditParcelDialog({super.key, required this.parcel});

  @override
  ConsumerState<EditParcelDialog> createState() => _EditParcelDialogState();
}

class _EditParcelDialogState extends ConsumerState<EditParcelDialog> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.parcel.item);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    ref
        .read(parcelsProvider.notifier)
        .updateParcel(widget.parcel.copyWith(item: name));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ParclDialog(
      title: 'Rename parcel',
      subtitle: widget.parcel.track,
      children: [
        ParclField(
          label: 'Name',
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                text: 'Cancel',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(text: 'Save', onPressed: _save)),
          ],
        ),
      ],
    );
  }
}
