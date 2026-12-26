import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/constants/parcl_breakpoints.dart';
import '../../core/extensions/build_context_ext.dart';
import '../../core/theme/parcl_typography.dart';

/// A scrolling page with a large title and a bar that floats over it.
///
/// At rest the bar is clear and only holds its buttons. Once content scrolls
/// under it, the bar takes on a blurred, mostly-opaque material with a
/// hairline, and the title moves up into it: an iOS navigation bar.
/// This is the one place blur is used.
class BlurPage extends StatefulWidget {
  final String title;

  /// Sits under the large title.
  final Widget? subtitle;

  /// Replaces the large title and subtitle with a page's own opening. The
  /// bar still shows [title] once [headerHeight] of it has scrolled away.
  final Widget? header;
  final double headerHeight;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;
  final double maxContentWidth;

  const BlurPage({
    super.key,
    required this.title,
    this.subtitle,
    this.header,
    this.headerHeight = 34,
    this.leading,
    this.actions = const [],
    required this.slivers,
    this.onRefresh,
    this.maxContentWidth = ParclBreakpoints.maxContentWidth,
  });

  static const double barHeight = 52;
  static const double side = 16;

  @override
  State<BlurPage> createState() => _BlurPageState();
}

class _BlurPageState extends State<BlurPage> {
  final _controller = ScrollController();
  final _scrolled = ValueNotifier(false);
  final _titleInBar = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _controller.offset;
    _scrolled.value = offset > 4;
    // The large title is 38 tall under 4 of padding: by 34 it has gone
    // under the bar.
    _titleInBar.value = offset > widget.headerHeight;
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrolled.dispose();
    _titleInBar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;
    final padding = MediaQuery.paddingOf(context);
    final top = padding.top + BlurPage.barHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(
          BlurPage.side,
          (constraints.maxWidth - widget.maxContentWidth) / 2,
        );

        Widget scroll = CustomScrollView(
          controller: _controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                side,
                top,
                side,
                padding.bottom + 40,
              ),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
                      child: widget.header ?? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              style: T.largeTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 4),
                            DefaultTextStyle.merge(
                              style: T.callout.copyWith(color: c.text2),
                              child: widget.subtitle!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  ...widget.slivers,
                ],
              ),
            ),
          ],
        );

        if (widget.onRefresh != null) {
          scroll = RefreshIndicator(
            onRefresh: widget.onRefresh!,
            edgeOffset: top,
            color: c.text,
            backgroundColor: c.surface3,
            elevation: 1,
            strokeWidth: 2,
            child: scroll,
          );
        }

        return ColoredBox(
          color: c.bg,
          child: Stack(
            children: [
              Positioned.fill(child: scroll),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _Bar(
                  scrolled: _scrolled,
                  titleInBar: _titleInBar,
                  title: widget.title,
                  leading: widget.leading,
                  actions: widget.actions,
                  topInset: padding.top,
                  side: side,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  final ValueNotifier<bool> scrolled;
  final ValueNotifier<bool> titleInBar;
  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double topInset;
  final double side;

  const _Bar({
    required this.scrolled,
    required this.titleInBar,
    required this.title,
    required this.leading,
    required this.actions,
    required this.topInset,
    required this.side,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parclColors;

    // Buttons are 44 wide around a 36 disc, so pull them 4 towards the edge
    // to line the discs up with the content.
    final content = Padding(
      padding: EdgeInsets.only(top: topInset),
      child: SizedBox(
        height: BlurPage.barHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: side - 4),
          child: Row(
            children: [
              ?leading,
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: leading == null ? 8 : 4),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: titleInBar,
                    builder: (context, show, child) => AnimatedOpacity(
                      opacity: show ? 1 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: child,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        title,
                        style: T.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );

    return ValueListenableBuilder<bool>(
      valueListenable: scrolled,
      builder: (context, isScrolled, child) {
        return TweenAnimationBuilder<double>(
          tween: Tween(end: isScrolled ? 1 : 0),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          builder: (context, t, child) {
            final material = DecoratedBox(
              decoration: BoxDecoration(
                color: c.bg.withValues(alpha: (c.isDark ? 0.78 : 0.8) * t),
                border: Border(
                  bottom: BorderSide(
                    color: c.separator.withValues(alpha: t),
                    width: 1,
                  ),
                ),
              ),
              child: child,
            );
            if (t == 0) return material;
            return ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22 * t, sigmaY: 22 * t),
                child: material,
              ),
            );
          },
          child: child,
        );
      },
      child: content,
    );
  }
}
