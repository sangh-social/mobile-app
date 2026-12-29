import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';

class FloatingNavBarItem {
  const FloatingNavBarItem({required this.icon, required this.label});

  final SvgGenImage icon;
  final String label;
}

/// The design's floating bar. The open tab is a maroon pill with its label; the
/// others show only an icon, and screen readers still read their label.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
    super.key,
  });

  final List<FloatingNavBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _minTapSize = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x400E0D0E),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: colors.surface.withValues(alpha: 0.94),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: colors.outline),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            // One row has no space for very large text.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    for (final (index, item) in items.indexed)
                      if (index == currentIndex)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth:
                                constraints.maxWidth -
                                _minTapSize * (items.length - 1),
                          ),
                          child: _tab(context, index, item),
                        )
                      else
                        Expanded(child: _tab(context, index, item)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index, FloatingNavBarItem item) {
    final colors = Theme.of(context).colorScheme;
    final selected = index == currentIndex;
    final color = selected ? colors.onPrimary : colors.onSurfaceVariant;
    final radius = BorderRadius.circular(15);
    final icon = item.icon.svg(
      width: selected ? 22 : 24,
      height: selected ? 22 : 24,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: item.label,
      onTap: () => onSelected(index),
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => onSelected(index),
          child: SizedBox(
            height: _minTapSize,
            child: selected
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        icon,
                        Flexible(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: color,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(child: icon),
          ),
        ),
      ),
    );
  }
}
