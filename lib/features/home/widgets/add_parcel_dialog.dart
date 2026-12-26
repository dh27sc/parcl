import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_ext.dart';
import '../../../core/theme/parcl_typography.dart';
import '../../../services/tracking/courier_provider.dart';
import '../../../services/tracking/tracking_provider.dart';
import '../../../services/tracking/tracking_service.dart';
import '../../../shared/widgets/controls.dart';
import '../providers/parcels_provider.dart';
import '../providers/selected_parcel_provider.dart';

/// Adds a parcel by tracking number, with an optional carrier and name.
class AddParcelDialog extends ConsumerStatefulWidget {
  const AddParcelDialog({super.key});

  @override
  ConsumerState<AddParcelDialog> createState() => _AddParcelDialogState();
}

class _AddParcelDialogState extends ConsumerState<AddParcelDialog> {
  final _tracking = TextEditingController();
  final _name = TextEditingController();
  final _courierSearch = TextEditingController();
  Courier? _courier;
  bool _pickingCourier = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _tracking.dispose();
    _name.dispose();
    _courierSearch.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    // Carriers print numbers in groups; the APIs want them without spaces.
    final number = _tracking.text.replaceAll(RegExp(r'\s+'), '');
    if (number.isEmpty) {
      setState(() => _error = 'Enter a tracking number.');
      return;
    }
    final existing = ref
        .read(parcelsProvider)
        .where((p) => p.track.replaceAll(' ', '').toUpperCase() ==
            number.toUpperCase());
    if (existing.isNotEmpty) {
      setState(() =>
          _error = 'You are already tracking this as “${existing.first.item}”.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      var parcel = await ref.read(trackingServiceProvider).trackParcel(
            trackingNumber: number,
            courierCode: _courier?.code,
          );
      final name = _name.text.trim();
      if (name.isNotEmpty) parcel = parcel.copyWith(item: name);

      await ref.read(parcelsProvider.notifier).addParcel(parcel);
      ref.read(selectedParcelIdProvider.notifier).state = parcel.id;
      if (mounted) Navigator.of(context).pop(true);
    } on TrackingException {
      _fail(
        'No tracking found for that number yet. Check it, pick the carrier '
        'if you know it, or try again once the seller has shipped.',
      );
    } on TimeoutException {
      _fail('The carrier took too long to answer. Try again.');
    } catch (_) {
      _fail("Couldn't reach the tracking service. Check your connection.");
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;

    return ParclDialog(
      title: 'Track a parcel',
      children: [
        if (_pickingCourier)
          Flexible(child: _courierPicker())
        else ...[
          ParclField(
            label: 'Tracking number',
            hint: 'From your shipping email',
            controller: _tracking,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Text('Carrier', style: T.label.copyWith(color: c.text2)),
          const SizedBox(height: 6),
          Material(
            color: c.isDark ? c.surface2 : c.surface,
            borderRadius: BorderRadius.circular(R.inner),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() => _pickingCourier = true),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _courier?.name ?? 'Detect automatically',
                        style: T.body.copyWith(
                          color: _courier == null ? c.text2 : c.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.unfold_more_rounded, size: 18, color: c.text3),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ParclField(
            label: 'Name (optional)',
            hint: 'What is in it',
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: T.subhead.copyWith(color: c.danger)),
          ],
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
              Expanded(
                child: PrimaryButton(
                  text: 'Track',
                  busy: _loading,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _courierPicker() {
    final c = context.parclColors;
    final couriers = ref.watch(courierListProvider);

    void choose(Courier? courier) => setState(() {
          _courier = courier;
          _pickingCourier = false;
          _courierSearch.clear();
        });

    Widget option(String text, VoidCallback onTap, {bool selected = false}) {
      return InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Expanded(child: Text(text, style: T.callout)),
                if (selected) Icon(Icons.check_rounded, size: 18, color: c.tint),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParclField(
          label: 'Carrier',
          hint: 'Search carriers',
          controller: _courierSearch,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.text3),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: Material(
            color: c.isDark ? c.surface2 : c.surface,
            borderRadius: BorderRadius.circular(R.inner),
            clipBehavior: Clip.antiAlias,
            child: couriers.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  "Couldn't load the carrier list. Automatic detection still works.",
                  style: T.subhead.copyWith(color: c.text2),
                ),
              ),
              data: (all) {
                final q = _courierSearch.text.trim().toLowerCase();
                final list = q.isEmpty
                    ? all
                    : all
                        .where((x) =>
                            x.name.toLowerCase().contains(q) ||
                            x.code.toLowerCase().contains(q))
                        .toList();
                return ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: list.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return option(
                        'Detect automatically',
                        () => choose(null),
                        selected: _courier == null,
                      );
                    }
                    final courier = list[i - 1];
                    return option(
                      courier.name,
                      () => choose(courier),
                      selected: courier.code == _courier?.code,
                    );
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        SecondaryButton(
          text: 'Back',
          onPressed: () => setState(() {
            _pickingCourier = false;
            _courierSearch.clear();
          }),
        ),
      ],
    );
  }
}
