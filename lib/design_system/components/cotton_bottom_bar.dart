import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../nature/nature.dart';
import 'pressable_scale.dart';

/// The four places of the app in one quiet capsule, with the button that adds
/// something new next to it.
class CottonBottomBar extends StatelessWidget {
  const CottonBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.onActionPressed,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<CottonDestination> destinations;
  final VoidCallback onActionPressed;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (i, item) in destinations.indexed)
                      if (i == selectedIndex)
                        Flexible(child: _Place(item: item, selected: true))
                      else
                        _Place(
                          item: item,
                          selected: false,
                          onTap: () => onDestinationSelected(i),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: Localizations.localeOf(context).languageCode == 'tr'
                  ? 'Yeni ekle'
                  : 'Add new',
              child: PressableScale(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onActionPressed();
                },
                scale: .92,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.dark ? p.accent : Color.lerp(p.accent, p.ink, .25),
                  ),
                  child: Icon(Icons.add_rounded,
                      size: 30, color: p.dark ? p.background : Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CottonDestination {
  const CottonDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// One place: an icon, and its name when you are there.
class _Place extends StatelessWidget {
  const _Place({required this.item, required this.selected, this.onTap});
  final CottonDestination item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? null : item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: AnimatedContainer(
          duration: growTime(context, 260),
          curve: Curves.easeOutCubic,
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12),
          decoration: BoxDecoration(
            color: p.accent.withValues(alpha: selected ? (p.dark ? .24 : .2) : 0),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? item.selectedIcon ?? item.icon : item.icon,
                size: 24,
                color: selected ? p.ink : p.muted,
              ),
              if (selected)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.2,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
