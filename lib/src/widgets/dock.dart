import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'common.dart';

/// One destination of a [RiungDock].
typedef RiungDockItem = ({
  String label,
  String shortLabel,
  List<List<dynamic>> icon,
});

/// The floating menu of the Riung app: a frosted pill above the content.
/// An idle destination shows only its icon; the active one takes the accent
/// of the host theme, a firmer line and its label.
class RiungDock extends StatelessWidget {
  const RiungDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<RiungDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _height = 56.0;
  static const _edge = 28.0;

  // Clear of the system navigation bar or home indicator.
  static double _bottom(BuildContext context) =>
      math.max(_edge, MediaQuery.viewPaddingOf(context).bottom + 8);

  /// The room a scrolling list keeps free at its end, so its last row can
  /// scroll clear of the dock.
  static double space(BuildContext context) => _height + _bottom(context) + 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(_edge, 0, _edge, _bottom(context)),
      child: Center(
        heightFactor: 1,
        child: Container(
          height: _height,
          // As wide as its destinations, centered; narrower on a small
          // screen.
          constraints: BoxConstraints(maxWidth: items.length * 72.0 + 8),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x101A1224),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: dark ? .86 : .76),
                border: Border.all(
                  color: scheme.onSurface.withValues(alpha: .1),
                  width: .5,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    for (final (index, item) in items.indexed)
                      Expanded(
                        child: _Destination(
                          item: item,
                          selected: index == selectedIndex,
                          onTap: () => onSelected(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final RiungDockItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: item.label,
      excludeFromSemantics: true,
      child: Semantics(
        label: item.label,
        selected: selected,
        button: true,
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: selected ? 1 : 0),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 480),
                curve: const Cubic(.16, 1, .3, 1),
                builder: (context, progress, _) {
                  final color = Color.lerp(
                    scheme.onSurfaceVariant,
                    scheme.tertiary,
                    progress,
                  )!;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RiungIcon(
                        item.icon,
                        size: 27 - 5 * progress,
                        color: color,
                        strokeWidth: 1.5 + .3 * progress,
                      ),
                      // The label rises under the icon of the active one.
                      if (progress > 0)
                        ClipRect(
                          child: Align(
                            heightFactor: progress,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
                              child: Opacity(
                                opacity: progress.clamp(0, 1),
                                child: Text(
                                  item.shortLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  // The pill has a fixed height.
                                  textScaler: MediaQuery.textScalerOf(context)
                                      .clamp(maxScaleFactor: 1.15),
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 10,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
