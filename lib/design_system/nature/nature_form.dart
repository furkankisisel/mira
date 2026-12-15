import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../features/rhythm/presentation/widgets/sky_painter.dart';
import 'nature.dart';

/// The text sizes of every form: one heading for a group, one size for what
/// can be chosen and one for what explains it. Nothing is smaller than 13.
abstract final class FormText {
  static TextStyle heading(NaturePalette p) => TextStyle(
      fontSize: 17,
      height: 1.25,
      fontWeight: FontWeight.w600,
      letterSpacing: -.2,
      color: p.ink);
  static TextStyle option(NaturePalette p) => TextStyle(
      fontSize: 17, height: 1.25, fontWeight: FontWeight.w500, color: p.ink);
  static TextStyle detail(NaturePalette p) =>
      TextStyle(fontSize: 14, height: 1.35, color: p.muted);
}

/// The colour of text and icons on a surface filled with [color].
Color inkOn(Color color) =>
    color.computeLuminance() > .3 ? const Color(0xFF252C29) : Colors.white;

/// Text whose lines are about equally long, so that no word is left alone.
class BalancedText extends StatelessWidget {
  const BalancedText(this.text,
      {super.key, required this.style, this.center = false});
  final String text;
  final TextStyle style;
  final bool center;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: box.maxWidth);
        final lines = painter.computeLineMetrics().length;
        // Never narrower than the longest word.
        var low = math.min(
            math.max(box.maxWidth / 2, painter.minIntrinsicWidth),
            box.maxWidth);
        var high = box.maxWidth;
        if (lines > 1) {
          while (high - low > 2) {
            final middle = (low + high) / 2;
            painter.layout(maxWidth: middle);
            if (painter.computeLineMetrics().length > lines) {
              low = middle;
            } else {
              high = middle;
            }
          }
        }
        painter.dispose();
        return Align(
          alignment:
              center ? Alignment.topCenter : AlignmentDirectional.topStart,
          heightFactor: 1,
          child: SizedBox(
            width: math.min(high + 1, box.maxWidth),
            child: Text(text,
                textAlign: center ? TextAlign.center : null, style: style),
          ),
        );
      });
}

/// A part of a page. The distance to the next part is always the same, so the
/// parts need no boxes.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.title,
    this.detail,
    this.trailing,
    this.first = false,
    required this.child,
  });
  final String title;
  final String? detail;
  final Widget? trailing;
  final bool first;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: FormText.heading(p)),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (detail case final text?) ...[
            const SizedBox(height: 3),
            Text(text, style: FormText.detail(p)),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// A field without a box: large text on a line that takes on the colour of the
/// form while it is written in.
class LineField extends StatefulWidget {
  const LineField({
    super.key,
    required this.controller,
    required this.hint,
    required this.color,
    this.large = false,
    this.maxLines = 1,
    this.suffix,
    this.prefix,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLength,
  });
  final TextEditingController controller;
  final String hint;
  final Color color;
  final bool large;
  final int maxLines;
  final String? suffix;
  final String? prefix;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;

  @override
  State<LineField> createState() => _LineFieldState();
}

class _LineFieldState extends State<LineField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final style = widget.large
        ? TextStyle(
            fontSize: 26,
            height: 1.25,
            fontWeight: FontWeight.w600,
            letterSpacing: -.6,
            color: p.ink)
        : TextStyle(fontSize: 17, height: 1.4, color: p.ink);
    final side = style.copyWith(color: p.muted, fontWeight: FontWeight.w500);
    final line = _focus.hasFocus ? p.text(widget.color) : p.line;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(width: 2, color: line.withValues(alpha: 1))),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        minLines: 1,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        style: style,
        cursorColor: p.text(widget.color),
        cursorWidth: widget.large ? 2.5 : 2,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        textInputAction: widget.textInputAction,
        textCapitalization: TextCapitalization.sentences,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        onTapOutside: (_) => _focus.unfocus(),
        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 72),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          counterText: '',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(vertical: widget.large ? 12 : 14),
          hintText: widget.hint,
          hintMaxLines: 1,
          hintStyle: style.copyWith(
              color: p.muted.withValues(alpha: .62),
              fontWeight: FontWeight.w400),
          prefixText: widget.prefix,
          prefixStyle: side,
          suffixText: widget.suffix,
          suffixStyle: side,
        ),
      ),
    );
  }
}

/// One thing that can be chosen from a short list.
class FormChoice<T> {
  const FormChoice(this.value, this.label, {this.detail, this.leading});
  final T value;
  final String label;
  final String? detail;
  final Widget? leading;
}

/// A list of which one is chosen. The questions that belong to a choice open
/// inside it, so that it is clear what they are about.
class ChoiceList<T> extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
    required this.color,
    this.more,
  });
  final List<FormChoice<T>> choices;
  final T? selected;
  final ValueChanged<T> onSelected;
  final Color color;

  /// What opens below a chosen row.
  final Widget? Function(T value)? more;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: Column(
        children: [
          for (final (i, choice) in choices.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: p.line,
              ),
            _row(context, p, choice),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, NaturePalette p, FormChoice<T> choice) {
    final on = choice.value == selected;
    final extra = on ? more?.call(choice.value) : null;
    return AnimatedContainer(
      duration: growTime(context, 220),
      color: color.withValues(alpha: on ? (p.dark ? .2 : .22) : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            selected: on,
            inMutuallyExclusiveGroup: true,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(choice.value);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 18, 16),
                child: Row(
                  children: [
                    if (choice.leading case final leading?) ...[
                      leading,
                      const SizedBox(width: 18),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(choice.label,
                              style: FormText.option(p).copyWith(
                                  fontWeight:
                                      on ? FontWeight.w600 : FontWeight.w500)),
                          if (choice.detail case final detail?) ...[
                            const SizedBox(height: 2),
                            Text(detail,
                                style: FormText.detail(p).copyWith(
                                    color: on
                                        ? p.ink.withValues(alpha: .72)
                                        : p.muted)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ChoiceRing(selected: on, color: color),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: growTime(context, 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: extra == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                    child: extra,
                  ),
          ),
        ],
      ),
    );
  }
}

/// The ring at the end of a row; filled with a check when [selected].
class ChoiceRing extends StatelessWidget {
  const ChoiceRing({super.key, required this.selected, required this.color});
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final strong = p.text(color);
    return AnimatedContainer(
      duration: growTime(context, 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? strong : strong.withValues(alpha: 0),
        border: Border.all(
            width: 2, color: selected ? strong : p.muted.withValues(alpha: .4)),
      ),
      child:
          selected ? Icon(Icons.check_rounded, size: 16, color: p.card) : null,
    );
  }
}

/// Short answers next to each other.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    this.selected = false,
    this.icon,
    this.emoji,
  });
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool selected;
  final IconData? icon;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final ink = selected ? inkOn(color) : p.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? color : p.card,
        borderRadius: BorderRadius.circular(99),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  icon == null && emoji == null ? 18 : 14, 8, 18, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (emoji != null) ...[
                    Text(emoji!, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                  ],
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: ink),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round button with a number or a letter, as wide as its place allows.
class _RoundToggle extends StatelessWidget {
  const _RoundToggle({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AspectRatio(
          aspectRatio: 1,
          child: Center(
            child: AnimatedContainer(
              duration: growTime(context, 180),
              margin: const EdgeInsets.all(2.5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? p.text(color) : p.card,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(
                    label,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? p.card : p.ink,
                    ),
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

/// The days of the week, 1 for Monday.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.names,
    required this.selected,
    required this.onToggle,
    required this.color,
  });

  /// From Monday to Sunday.
  final List<String> names;
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: _RoundToggle(
                label: name,
                selected: selected.contains(i + 1),
                color: color,
                onTap: () => onToggle(i + 1),
              ),
            ),
        ],
      );
}

/// The days of a month in rows of seven, like on a calendar.
class MonthDayPicker extends StatelessWidget {
  const MonthDayPicker({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.color,
  });
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var week = 0; week < 5; week++)
            Row(
              children: [
                for (var day = week * 7 + 1; day <= week * 7 + 7; day++)
                  Expanded(
                    child: day > 31
                        ? const SizedBox.shrink()
                        : _RoundToggle(
                            label: '$day',
                            selected: selected.contains(day),
                            color: color,
                            onTap: () => onToggle(day),
                          ),
                  ),
              ],
            ),
        ],
      );
}

/// A number with a button on each side; holding a button keeps counting.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.controller,
    this.min = 1,
    this.max = 999,
    this.step = 1,
  });
  final int value;

  /// What is shown, such as "3 gün".
  final String label;
  final ValueChanged<int> onChanged;

  /// When given, the number can be typed too.
  final TextEditingController? controller;
  final int min;
  final int max;
  final int step;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final style = TextStyle(
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -.5,
      color: p.ink,
    );
    void to(int number) {
      controller?.text = '$number';
      onChanged(number);
    }

    return Row(
      children: [
        _RepeatButton(
          icon: Icons.remove_rounded,
          onStep: value > min ? () => to(math.max(min, value - step)) : null,
        ),
        Expanded(
          child: controller != null
              ? TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  style: style.copyWith(fontSize: 46, letterSpacing: -1.5),
                  cursorColor: p.ink,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  onChanged: (text) => onChanged(int.tryParse(text) ?? 0),
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                )
              : Semantics(
                  liveRegion: true,
                  child: Text(label, textAlign: TextAlign.center, style: style),
                ),
        ),
        _RepeatButton(
          icon: Icons.add_rounded,
          onStep: value < max ? () => to(math.min(max, value + step)) : null,
        ),
      ],
    );
  }
}

class _RepeatButton extends StatefulWidget {
  const _RepeatButton({required this.icon, this.onStep});
  final IconData icon;
  final VoidCallback? onStep;

  @override
  State<_RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<_RepeatButton> {
  bool _held = false;

  void _step() {
    HapticFeedback.selectionClick();
    widget.onStep?.call();
  }

  Future<void> _hold() async {
    _held = true;
    while (_held && mounted && widget.onStep != null) {
      _step();
      await Future<void>.delayed(const Duration(milliseconds: 90));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return GestureDetector(
      onLongPressStart: widget.onStep == null ? null : (_) => _hold(),
      onLongPressEnd: (_) => _held = false,
      onLongPressCancel: () => _held = false,
      child: IconButton(
        onPressed: widget.onStep == null ? null : _step,
        iconSize: 24,
        constraints: const BoxConstraints.tightFor(width: 52, height: 52),
        style: IconButton.styleFrom(
          backgroundColor: p.card,
          disabledBackgroundColor: p.card.withValues(alpha: .5),
          foregroundColor: p.ink,
          disabledForegroundColor: p.muted.withValues(alpha: .5),
        ),
        icon: Icon(widget.icon),
      ),
    );
  }
}

/// The whole day as a strip of sky. The sun is pushed along it to choose a
/// time; after sunset it is the moon.
class DayBand extends StatelessWidget {
  const DayBand({super.key, required this.time, required this.onChanged});
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onChanged;

  static const _step = 15;
  static const _thumb = 46.0;

  int get _minutes => time.hour * 60 + time.minute;

  int _snap(int minutes) =>
      ((minutes / _step).round() * _step).clamp(0, 24 * 60 - _step);

  TimeOfDay _shifted(int by) {
    final to = _snap(_minutes + by);
    return TimeOfDay(hour: to ~/ 60, minute: to % 60);
  }

  void _set(int minutes) {
    final snapped = _snap(minutes);
    if (snapped == _minutes) return;
    HapticFeedback.selectionClick();
    onChanged(TimeOfDay(hour: snapped ~/ 60, minute: snapped % 60));
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final marks = TextStyle(fontSize: 13, color: p.muted);
    String hour(int h) => MediaQuery.alwaysUse24HourFormatOf(context)
        ? '${h.toString().padLeft(2, '0')}:00'
        : TimeOfDay(hour: h, minute: 0).format(context);

    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth;
      double x(int minutes) =>
          _thumb / 2 + 5 + (width - _thumb - 10) * minutes / (24 * 60);
      void at(double dx) => _set(
          ((dx - _thumb / 2 - 5) / (width - _thumb - 10) * 24 * 60).round());
      final sky = SkyTone.of(context, _minutes / 60);

      return Column(
        children: [
          Semantics(
            slider: true,
            value: time.format(context),
            increasedValue: _shifted(_step).format(context),
            decreasedValue: _shifted(-_step).format(context),
            onIncrease: () => _set(_minutes + _step),
            onDecrease: () => _set(_minutes - _step),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => at(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
              child: SizedBox(
                height: 64,
                width: width,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: RepaintBoundary(
                          child: CustomPaint(painter: _DayPainter(p.seed)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: x(_minutes) - _thumb / 2,
                      // Low at dawn and dusk, high at noon.
                      top: 9 -
                          5 *
                              math.max(0,
                                  math.sin((_minutes / 60 - 6) / 12 * math.pi)),
                      child: Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: sky.isDark
                              ? const Color(0xFFF3EEDC)
                              : const Color(0xFFF2B84B),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 3)),
                          ],
                        ),
                        child: sky.isDark
                            ? const Icon(Icons.nightlight_round,
                                size: 18, color: Color(0xFF5B6688))
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(18),
              child: Stack(
                children: [
                  for (final h in const [6, 12, 18])
                    Positioned(
                      left: x(h * 60) - 40,
                      width: 80,
                      child: Text(hour(h),
                          textAlign: TextAlign.center, style: marks),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.seed);
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final hours = [for (var h = 0.0; h <= 24; h++) SkyTone.at(h).tinted(seed)];
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(colors: [
            for (final t in hours) Color.lerp(t.top, t.bottom, .45)!
          ]).createShader(box));
    final hill = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 60; i++) {
      final u = i / 60;
      hill.lineTo(size.width * u,
          size.height - 12 - 5 * math.sin(u * 8 + .6) - 2.5 * math.sin(u * 19));
    }
    hill.lineTo(size.width, size.height);
    canvas.drawPath(
        hill,
        Paint()
          ..shader = LinearGradient(colors: [
            for (final t in hours) t.hillFront,
          ]).createShader(box));
    final star = Paint()..color = const Color(0xCCFFFFFF);
    for (final (x, y) in const [
      (.03, .3),
      (.07, .55),
      (.11, .2),
      (.15, .42),
      (.92, .28),
      (.96, .5),
    ]) {
      canvas.drawCircle(Offset(size.width * x, size.height * y), 1.2, star);
    }
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.seed != seed;
}

/// The large time of a reminder with its switch; below it the day.
class TimeChoice extends StatelessWidget {
  const TimeChoice({
    super.key,
    required this.title,
    required this.enabled,
    required this.time,
    required this.onEnabled,
    required this.onTime,
    required this.color,
    this.offText,
  });
  final String title;
  final bool enabled;
  final TimeOfDay time;
  final ValueChanged<bool> onEnabled;
  final ValueChanged<TimeOfDay> onTime;
  final Color color;
  final String? offText;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return FormSection(
      title: title,
      detail: enabled ? null : offText,
      trailing: NatureSwitch(
          value: enabled, onChanged: onEnabled, color: color, label: title),
      child: AnimatedSize(
        duration: growTime(context, 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: !enabled
            ? const SizedBox(width: double.infinity)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        final picked = await showTimePicker(
                            context: context, initialTime: time);
                        if (picked != null) onTime(picked);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                time.format(context),
                                style: TextStyle(
                                  fontSize: 46,
                                  height: 1.1,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: -1.5,
                                  color: p.ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(Icons.edit_rounded, size: 18, color: p.muted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DayBand(time: time, onChanged: onTime),
                ],
              ),
      ),
    );
  }
}

class NatureSwitch extends StatelessWidget {
  const NatureSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.color,
    this.label,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      label: label,
      child: Switch(
        padding: EdgeInsets.zero,
        value: value,
        onChanged: onChanged == null
            ? null
            : (on) {
                HapticFeedback.lightImpact();
                onChanged!(on);
              },
        thumbColor: WidgetStatePropertyAll(value ? p.card : p.muted),
        trackColor:
            WidgetStatePropertyAll(value ? p.text(color ?? p.accent) : p.empty),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

/// What was chosen, line by line. Tapping a line goes back to its question.
class FactList extends StatelessWidget {
  const FactList({super.key, required this.facts});
  final List<(String label, String value, VoidCallback? onTap)> facts;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: Column(
        children: [
          for (final (i, (label, value, onTap)) in facts.indexed) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  thickness: 1,
                  indent: 20,
                  endIndent: 20,
                  color: p.line),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 14, 15),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: FormText.detail(p)),
                          const SizedBox(height: 2),
                          Text(value, style: FormText.option(p)),
                        ],
                      ),
                    ),
                    if (onTap != null)
                      Icon(Icons.chevron_right_rounded,
                          size: 22, color: p.muted),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Colours in even rows. The chosen one is ringed.
class ColorChoice extends StatelessWidget {
  const ColorChoice({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });
  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return LayoutBuilder(builder: (context, box) {
      // As few even rows as there is room for.
      var rows = 1;
      while (box.maxWidth / (colors.length / rows).ceil() < 52) {
        rows++;
      }
      final perRow = (colors.length / rows).ceil();
      return Wrap(
        children: [
          for (final color in colors)
            Semantics(
              button: true,
              selected: color.toARGB32() == selected.toARGB32(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(color);
                },
                child: SizedBox(
                  width: (box.maxWidth / perRow).floorToDouble(),
                  height: 58,
                  child: Center(
                    child: AnimatedContainer(
                      duration: growTime(context, 200),
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 2.5,
                          color: color.toARGB32() == selected.toARGB32()
                              ? p.ink
                              : p.ink.withValues(alpha: 0),
                        ),
                      ),
                      child: DecoratedBox(
                        decoration:
                            BoxDecoration(shape: BoxShape.circle, color: color),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}

/// Emojis on an even grid; only the chosen one stands on a colour.
class EmojiChoice extends StatelessWidget {
  const EmojiChoice({
    super.key,
    required this.emojis,
    required this.selected,
    required this.color,
    required this.onSelected,
    this.onMore,
    this.moreLabel,
  });
  final List<String> emojis;
  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;
  final VoidCallback? onMore;
  final String? moreLabel;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final all = [
      if (!emojis.contains(selected)) selected,
      ...emojis,
    ];
    Widget cell(Widget child, VoidCallback onTap,
            {bool on = false, String? label}) =>
        Semantics(
          button: true,
          selected: on,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: AnimatedContainer(
              duration: growTime(context, 180),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: color.withValues(alpha: on ? .42 : 0),
              ),
              child: AnimatedScale(
                scale: on ? 1.12 : 1,
                duration: growTime(context, 260),
                curve: Curves.easeOutBack,
                child: child,
              ),
            ),
          ),
        );
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 64, mainAxisSpacing: 2, crossAxisSpacing: 2),
      children: [
        for (final emoji in all)
          cell(
            Text(emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 28)),
            () => onSelected(emoji),
            on: emoji == selected,
          ),
        if (onMore case final onMore?)
          cell(Icon(Icons.add_rounded, size: 28, color: p.muted), onMore,
              label: moreLabel),
      ],
    );
  }
}

/// When something happens, as dots: every day, some days of the week, some of
/// the month or every third day.
class RhythmGlyph extends StatelessWidget {
  const RhythmGlyph({super.key, required this.filled, required this.color});

  const RhythmGlyph.daily({super.key, required this.color})
      : filled = const {0, 1, 2, 3, 4, 5, 6, 7, 8};
  const RhythmGlyph.weekly({super.key, required this.color})
      : filled = const {0, 2, 3, 5, 6, 8};
  const RhythmGlyph.monthly({super.key, required this.color})
      : filled = const {4};
  const RhythmGlyph.periodic({super.key, required this.color})
      : filled = const {0, 4, 8};
  final Set<int> filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return CustomPaint(
      size: const Size.square(28),
      painter: _GlyphPainter(filled, p.text(color), p.empty),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.filled, this.color, this.empty);
  final Set<int> filled;
  final Color color;
  final Color empty;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(
          Offset(4 + (i % 3) * 10, 4 + (i ~/ 3) * 10),
          filled.contains(i) ? 3.6 : 2.6,
          paint..color = filled.contains(i) ? color : empty);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.color != color || old.empty != empty;
}
