import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../features/onboarding/presentation/onboarding_story_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'nature.dart';
import 'nature_form.dart';

/// The sheet all forms and choices come up in: a title, what there is to do,
/// and one button that closes it with what [onAction] returns.
Future<T?> showNatureSheet<T>(
  BuildContext context, {
  required String title,
  String? detail,
  Widget? trailing,
  required Widget Function(BuildContext context, StateSetter setState) builder,
  String? action,
  T? Function()? onAction,
  bool Function()? enabled,
}) {
  final p = NaturePalette(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: p.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            16 +
                math.max(MediaQuery.viewInsetsOf(context).bottom,
                    MediaQuery.viewPaddingOf(context).bottom)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.6,
                      color: p.ink,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
            if (detail != null) ...[
              const SizedBox(height: 6),
              Text(detail, style: FormText.detail(p)),
            ],
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(child: builder(context, setState)),
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              OnboardingAction(
                label: action,
                onPressed: enabled?.call() ?? true
                    ? () => Navigator.pop(context, onAction?.call())
                    : null,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Asks before something is gone for good.
Future<bool> confirmNature(
  BuildContext context, {
  required String title,
  String? detail,
  required String action,
}) async =>
    await showNatureSheet<bool>(
      context,
      title: title,
      detail: detail,
      builder: (context, _) {
        final p = NaturePalette(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor:
                    p.dark ? p.clay : Color.lerp(p.clay, p.ink, .22),
                foregroundColor: p.dark ? p.background : Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: const StadiumBorder(),
              ),
              child: Text(action,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(minimumSize: const Size(0, 50)),
              child: Text(AppLocalizations.of(context).cancel,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500, color: p.ink)),
            ),
          ],
        );
      },
    ) ??
    false;

/// Any emoji at all, typed from the keyboard; the first one typed, or null.
Future<String?> askEmoji(BuildContext context, {required Color color}) async {
  final l10n = AppLocalizations.of(context);
  final isTr = l10n.localeName.startsWith('tr');
  final controller = TextEditingController();
  final typed = await showNatureSheet<String>(
    context,
    title: l10n.customEmoji,
    detail: isTr
        ? 'Klavyendeki emoji tuşuna dokun ve istediğin emojiyi seç.'
        : 'Tap the emoji key on your keyboard and pick any emoji.',
    action: isTr ? 'Seç' : 'Choose',
    onAction: () => controller.text.trim(),
    builder: (context, _) => LineField(
      controller: controller,
      hint: '😀',
      color: color,
      large: true,
      maxLength: 8,
    ),
  );
  controller.dispose();
  if (typed == null || typed.isEmpty) return null;
  return typed.characters.first;
}

/// A row of things that can be done, for [showNatureSheet].
class SheetAction extends StatelessWidget {
  const SheetAction(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap,
      this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final ink = color ?? p.ink;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 24, color: ink),
            const SizedBox(width: 18),
            Expanded(
                child: Text(label,
                    style: FormText.option(p).copyWith(color: ink))),
          ],
        ),
      ),
    );
  }
}

/// A few views next to each other, as words instead of a bar of buttons.
class TextTabs extends StatelessWidget {
  const TextTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.color,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? NaturePalette(context).ink;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, label) in labels.indexed)
            Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (i == selected) return;
                  HapticFeedback.selectionClick();
                  onSelected(i);
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: ink.withValues(alpha: i == selected ? 1 : .72),
                        ),
                      ),
                      const SizedBox(height: 5),
                      AnimatedContainer(
                        duration: growTime(context, 240),
                        curve: Curves.easeOutCubic,
                        width: i == selected ? 22 : 0,
                        height: 3,
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The month or year that is shown, with the ones before and after it. A tap on
/// the name opens the choice of all.
class PeriodBar extends StatelessWidget {
  const PeriodBar({
    super.key,
    required this.label,
    required this.onMove,
    required this.onPick,
    this.color,
  });
  final String label;

  /// Gets -1 for the period before and 1 for the one after.
  final ValueChanged<int> onMove;
  final VoidCallback onPick;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? NaturePalette(context).ink;
    final l10n = MaterialLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.previousMonthTooltip,
          onPressed: () => onMove(-1),
          icon: Icon(Icons.chevron_left_rounded, size: 26, color: ink),
        ),
        Flexible(
          child: TextButton(
            onPressed: onPick,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(48, 48),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.3,
                  color: ink,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.nextMonthTooltip,
          onPressed: () => onMove(1),
          icon: Icon(Icons.chevron_right_rounded, size: 26, color: ink),
        ),
      ],
    );
  }
}

/// Cuts the lower edge of a scene like a shore, so that it runs into the page.
class ShoreClipper extends CustomClipper<Path> {
  const ShoreClipper();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..lineTo(0, h - 8)
      ..cubicTo(w * .28, h - 26, w * .5, h + 4, w * .74, h - 5)
      ..cubicTo(w * .86, h - 10, w * .94, h - 18, w, h - 20)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(ShoreClipper old) => false;
}
