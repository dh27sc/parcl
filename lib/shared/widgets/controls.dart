import 'package:flutter/material.dart';

import '../../core/extensions/build_context_ext.dart';
import '../../core/theme/parcl_typography.dart';

/// A grouped card: a small grey header above a flat rounded surface.
class Group extends StatelessWidget {
  final String? header;
  final Widget? trailing;
  final List<Widget> children;

  const Group({super.key, this.header, this.trailing, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      header!,
                      style: T.label.copyWith(color: c.text2),
                    ),
                  ),
                ),
                if (trailing != null)
                  DefaultTextStyle.merge(
                    style: T.label.copyWith(color: c.text3),
                    child: trailing!,
                  ),
              ],
            ),
          ),
        Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(R.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Hairline between rows inside a [Group].
class Hairline extends StatelessWidget {
  final double inset;

  const Hairline({super.key, this.inset = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: inset),
      height: 1,
      color: context.parclColors.separator,
    );
  }
}

/// Interleaves [rows] with hairlines.
List<Widget> withHairlines(List<Widget> rows, {double inset = 16}) => [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) Hairline(inset: inset),
        rows[i],
      ],
    ];

/// A label on the left and its value on the right; wraps the value below
/// the label when it is long.
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final String? semanticsHint;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
    this.trailingIcon,
    this.onTap,
    this.semanticsHint,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(label, style: T.callout.copyWith(color: c.text2)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                style: valueStyle ?? T.callout,
                textAlign: TextAlign.end,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 10),
              Icon(trailingIcon, size: 16, color: c.text3),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Semantics(
      button: true,
      hint: semanticsHint,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// The main action: an ink pill.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool busy;
  final bool small;
  final bool destructive;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.busy = false,
    this.small = false,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final enabled = onPressed != null && !busy;
    final fill = destructive ? c.danger : c.primary;
    final ink = destructive ? Colors.white : c.onPrimary;
    return Material(
      color: enabled || busy ? fill : fill.withValues(alpha: 0.35),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        splashColor: ink.withValues(alpha: 0.12),
        child: Container(
          height: small ? 36 : 48,
          padding: EdgeInsets.symmetric(horizontal: small ? 16 : 22),
          alignment: Alignment.center,
          child: busy
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: ink),
                )
              : Text(
                  text,
                  style: (small ? T.label.copyWith(fontSize: 15) : T.bodyMedium)
                      .copyWith(color: ink),
                ),
        ),
      ),
    );
  }
}

/// A quieter action: a grey pill.
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const SecondaryButton({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Material(
      color: c.surface2,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: Text(text, style: T.bodyMedium),
        ),
      ),
    );
  }
}

/// A round icon button: a 36 disc inside a 44 touch target.
class CircleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Filled with the ink colour, for the one main action in a bar.
  final bool primary;

  /// No disc, just the glyph.
  final bool plain;
  final bool busy;

  const CircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.plain = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final ink = primary ? c.onPrimary : c.text;
    final fill = primary
        ? c.primary
        : plain
            ? Colors.transparent
            : c.surface2;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Material(
              color: fill,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: busy ? null : onPressed,
                splashColor: ink.withValues(alpha: 0.12),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: busy
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ink,
                            ),
                          )
                        : Icon(icon, size: 20, color: ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control: a grey track with the selected segment lifted on a
/// lighter pill that slides between options.
class Segmented extends StatelessWidget {
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  const Segmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Container(
      height: 40,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(R.control + 2),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(
              options.length == 1
                  ? 0
                  : -1 + 2 * selected / (options.length - 1),
              0,
            ),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / options.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface3,
                  borderRadius: BorderRadius.circular(R.control),
                  boxShadow: c.isDark
                      ? null
                      : const [
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < options.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: Center(
                        child: Text(
                          options[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: T.label.copyWith(
                            color: i == selected ? c.text : c.text2,
                            fontWeight:
                                i == selected ? FontWeight.w600 : FontWeight.w500,
                            fontVariations: [
                              FontVariation('wght', i == selected ? 600 : 500),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A labelled, filled text field.
class ParclField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final TextCapitalization textCapitalization;

  const ParclField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.prefixIcon,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(R.inner),
          borderSide: BorderSide(color: color, width: width),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: T.label.copyWith(color: c.text2)),
          const SizedBox(height: 6),
        ],
        TextField(
          controller: controller,
          autofocus: autofocus,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          textCapitalization: textCapitalization,
          style: T.body.copyWith(color: c.text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: T.body.copyWith(color: c.text3),
            prefixIcon: prefixIcon,
            filled: true,
            fillColor: c.isDark ? c.surface2 : c.surface,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: border(Colors.transparent, 0),
            enabledBorder: border(Colors.transparent, 0),
            focusedBorder: border(c.tint, 1.5),
          ),
        ),
      ],
    );
  }
}

/// The shell every dialog shares: a flat rounded panel with a title.
class ParclDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final double maxHeight;

  const ParclDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.maxHeight = 560,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    return Dialog(
      backgroundColor: c.isDark ? c.surface : c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(R.dialog),
        side: c.isDark ? BorderSide(color: c.separator) : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: T.title),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: T.subhead.copyWith(color: c.text2)),
              ],
              const SizedBox(height: 18),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
