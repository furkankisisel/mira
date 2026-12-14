import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'decision_egg_painter.dart';

/// Think of a question, pick an egg, see what hatches. With options of your
/// own, each hatch is one of them instead of a general answer.
class DecisionEggsCard extends StatefulWidget {
  const DecisionEggsCard({super.key, this.random});
  final math.Random? random;

  @override
  State<DecisionEggsCard> createState() => _DecisionEggsCardState();
}

class _DecisionEggsCardState extends State<DecisionEggsCard>
    with TickerProviderStateMixin {
  static const _tr = [
    'Evet, içinden geçeni yap.',
    'Evet, hem de bugün.',
    'Evet, ama küçük bir adımla başla.',
    'Evet. Hazır hissetmeyi bekleme.',
    'Hayır, bu sefer pas geç.',
    'Hayır. Enerjini kendine sakla.',
    'Şimdi değil, yarın tekrar sor.',
    'Önce bir gece uyu.',
    'Önce güvendiğin birine danış.',
    'Daha basit olanı seç.',
    'Seni heyecanlandıranı seç.',
    'İlk aklına gelen doğruydu.',
  ];
  static const _en = [
    'Yes, follow your gut.',
    'Yes, and do it today.',
    'Yes, but start small.',
    'Yes. Don\'t wait to feel ready.',
    'No, pass this time.',
    'No. Keep your energy for yourself.',
    'Not now, ask again tomorrow.',
    'Sleep on it first.',
    'Ask someone you trust first.',
    'Pick the simpler one.',
    'Pick the one that excites you.',
    'Your first thought was right.',
  ];

  /// Kept while the app runs, so swiping away does not lose them.
  static List<String> _options = const [];

  static const _egg = Size(42, 55);

  late final _random = widget.random ?? math.Random();
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );
  late final AnimationController _hatch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  )..addStatusListener((s) {
      if (s == AnimationStatus.completed) HapticFeedback.lightImpact();
    });
  int? _picked;
  String _answer = '';

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.stop();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _hatch.dispose();
    super.dispose();
  }

  void _pick(int index) {
    if (_picked != null) return;
    final own = _options.length > 1;
    final pool = own ? _options : (_isTr ? _tr : _en);
    // Hearing the same general answer twice in a row feels broken. Between the
    // user's own options a repeat is a fair result.
    final choices = own ? pool : pool.where((a) => a != _answer).toList();
    setState(() {
      _picked = index;
      _answer = choices[_random.nextInt(choices.length)];
    });
    HapticFeedback.selectionClick();
    if (MediaQuery.disableAnimationsOf(context)) {
      _hatch.value = 1;
    } else {
      _hatch.forward(from: 0);
    }
  }

  Future<void> _again() async {
    if (_hatch.value < 1) return;
    HapticFeedback.selectionClick();
    await _hatch.animateBack(0, duration: const Duration(milliseconds: 320));
    if (mounted) setState(() => _picked = null);
  }

  Future<void> _editOptions() async {
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _OptionsSheet(initial: _options, isTr: _isTr),
    );
    if (result == null || !mounted) return;
    setState(() => _options = result);
  }

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  Widget _buildEgg(int i, Size size) {
    final t = _hatch.value;
    final chosen = i == _picked;
    final move = Curves.easeInOutCubic.transform(_part(t, 0, .26));
    final home = Offset(
      size.width * (i + .5) / EggLook.all.length,
      size.height - 20 - _egg.height / 2,
    );
    final target = Offset(72, size.height / 2 + 16);
    final center = chosen ? Offset.lerp(home, target, move)! : home;

    var tilt = 0.0;
    if (chosen && t > .26 && t < .62) {
      tilt = math.sin(t * 90) * .07 * _part(t, .26, .4);
    } else if (_picked == null) {
      // Each egg nudges in turn, then rests.
      final phase = (_idle.value + i * .2) % 1 / .14;
      if (phase < 1) tilt = math.sin(phase * 4 * math.pi) * .09 * (1 - phase);
    }

    return Positioned(
      left: center.dx - _egg.width / 2 - 6,
      top: center.dy - _egg.height / 2 - 8,
      child: IgnorePointer(
        ignoring: _picked != null,
        child: Semantics(
          button: true,
          label: _isTr ? '${i + 1}. yumurta' : 'Egg ${i + 1}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(i),
            child: Opacity(
              opacity: _picked == null || chosen ? 1 : 1 - move,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Transform.rotate(
                  alignment: Alignment.bottomCenter,
                  angle: tilt,
                  child: Transform.scale(
                    scale: chosen ? 1 + .75 * move : 1,
                    child: CustomPaint(
                      size: _egg,
                      painter: DecisionEggPainter(
                        EggLook.all[i],
                        crack: chosen ? _part(t, .34, .6) : 0,
                        open: chosen
                            ? Curves.easeOutBack.transform(_part(t, .62, .86))
                            : 0,
                      ),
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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compactButton = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
    final heading = text.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -.3,
      height: 1.2,
    );

    final intro = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isTr ? 'Karar yumurtaları' : 'Decision eggs',
                    style: heading),
                const SizedBox(height: 2),
                Text(
                  _options.length > 1
                      ? _options.join(', ')
                      : _isTr
                          ? 'Sorunu düşün, bir yumurta seç.'
                          : 'Think of a question, pick an egg.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: _picked == null ? _editOptions : null,
          style: compactButton,
          child: Text(_isTr ? 'Seçeneklerim' : 'My options'),
        ),
      ],
    );

    final result = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Semantics(
            liveRegion: true,
            child: Text(
              _answer,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: heading,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Transform.translate(
          offset: const Offset(-10, 0),
          child: TextButton(
            onPressed: _again,
            style: compactButton,
            child: Text(_isTr ? 'Tekrar seç' : 'Pick again'),
          ),
        ),
      ],
    );

    return ColoredBox(
      color: isDark ? const Color(0xFF25221D) : const Color(0xFFF7F0E4),
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: Listenable.merge([_idle, _hatch]),
          builder: (context, _) {
            final t = _hatch.value;
            final introOpacity = 1 - _part(t, 0, .2);
            final reveal = Curves.easeOutCubic.transform(_part(t, .72, 1));
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 34,
                  child: ColoredBox(
                    color: isDark
                        ? const Color(0xFF302B23)
                        : const Color(0xFFECE0CC),
                  ),
                ),
                if (introOpacity > 0)
                  Positioned(
                    left: 18,
                    right: 6,
                    top: 10,
                    child: Opacity(opacity: introOpacity, child: intro),
                  ),
                for (var i = 0; i < EggLook.all.length; i++)
                  if (i != _picked) _buildEgg(i, box.biggest),
                if (_picked != null) _buildEgg(_picked!, box.biggest),
                if (reveal > 0)
                  Positioned(
                    left: 136,
                    right: 16,
                    top: 14,
                    bottom: 14,
                    child: Opacity(
                      opacity: reveal,
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - reveal)),
                        child: result,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OptionsSheet extends StatefulWidget {
  const _OptionsSheet({required this.initial, required this.isTr});
  final List<String> initial;
  final bool isTr;

  @override
  State<_OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends State<_OptionsSheet> {
  static const _max = 5;
  late final _fields = [
    for (var i = 0; i < _max; i++)
      TextEditingController(
          text: i < widget.initial.length ? widget.initial[i] : ''),
  ];
  late int _visible = math.max(2, widget.initial.length);

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTr = widget.isTr;
    final theme = Theme.of(context);
    final values = [
      for (final f in _fields)
        if (f.text.trim().isNotEmpty) f.text.trim(),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isTr
                  ? 'Neler arasında kaldın?'
                  : 'What are you choosing between?',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              isTr
                  ? 'Yumurtadan bunlardan biri çıkacak.'
                  : 'One of these will hatch.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _visible; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _fields[i],
                  autofocus: i == 0 && widget.initial.isEmpty,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: isTr ? '${i + 1}. seçenek' : 'Option ${i + 1}',
                    counterText: '',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            if (_visible < _max)
              TextButton.icon(
                onPressed: () => setState(() => _visible++),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(isTr ? 'Seçenek ekle' : 'Add option'),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (widget.initial.isNotEmpty)
                  TextButton(
                    onPressed: () => Navigator.pop(context, const <String>[]),
                    child: Text(isTr ? 'Temizle' : 'Clear'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: values.length < 2
                      ? null
                      : () => Navigator.pop(context, values),
                  child: Text(isTr ? 'Yumurtalara koy' : 'Hide in the eggs'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
