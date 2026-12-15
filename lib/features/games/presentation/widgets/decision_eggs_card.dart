import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../design_system/nature/biome.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/nature/nature.dart';
import '../../../habit/presentation/widgets/today_widgets.dart';
import 'decision_egg_painter.dart';

/// Think of a question, pick an egg, see what hatches. With options of your
/// own, each hatch is one of them instead of a general answer.
class DecisionEggsCard extends StatefulWidget {
  const DecisionEggsCard(
      {super.key, this.random, this.inset = EdgeInsets.zero});
  final math.Random? random;

  /// What the page needs of the scene for itself.
  final EdgeInsets inset;

  static Color sky(NaturePalette p) => Biome.of(p.seed)
      .skyOf(p.dark ? const Color(0xFF2E2921) : const Color(0xFFF0DFBE));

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
    final p = NaturePalette(context);
    final compactButton = TextButton.styleFrom(
      foregroundColor: p.ink,
      disabledForegroundColor: p.ink.withValues(alpha: .4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    );
    final heading = sceneTitle(p.ink);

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
                if (_options.length > 1)
                  Text(
                    _options.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: p.ink.withValues(alpha: .84)),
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

    return CustomPaint(
      painter: _StrawPainter(p, widget.inset.bottom + 40),
      child: Padding(
        padding: widget.inset,
        child: LayoutBuilder(
          builder: (context, box) => AnimatedBuilder(
            animation: Listenable.merge([_idle, _hatch]),
            builder: (context, _) {
              final t = _hatch.value;
              final introOpacity = 1 - _part(t, 0, .2);
              final reveal = Curves.easeOutCubic.transform(_part(t, .72, 1));
              return Stack(
                children: [
                  if (introOpacity > 0)
                    Positioned(
                      left: 24,
                      right: 14,
                      top: 8,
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
      ),
    );
  }
}

/// A barn floor with straw, where the eggs lie.
class _StrawPainter extends CustomPainter {
  const _StrawPainter(this.p, this.floor);
  final NaturePalette p;

  /// The height of the floor.
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final dark = p.dark;
    // Straw is straw in every place.
    Color tint(Color color) => color;
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DecisionEggsCard.sky(p),
              tint(dark ? const Color(0xFF3B3427) : const Color(0xFFFBF3E2)),
            ],
          ).createShader(box));

    void heap(double top, double phase, Color color) {
      final path = Path()..moveTo(0, size.height);
      for (var i = 0; i <= 40; i++) {
        final u = i / 40;
        path.lineTo(size.width * u, top + math.sin(u * 5.2 + phase) * 5);
      }
      canvas.drawPath(
          path..lineTo(size.width, size.height), Paint()..color = color);
    }

    final top = size.height - floor;
    final back = tint(dark ? const Color(0xFF4A4130) : const Color(0xFFEBD6AB));
    final front =
        tint(dark ? const Color(0xFF554A35) : const Color(0xFFE2C78F));
    heap(top - 12, .4, back);
    heap(top + 4, 2.6, front);
    final straw = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 64; i++) {
      final at = Offset((i * .618 % 1) * size.width,
          top + 12 + (i * .377 % 1) * (floor - 12));
      final angle = (i * .271 % 1 - .5) * 1.1;
      final reach = 7.0 + i % 5 * 2;
      final way = Offset(math.cos(angle), math.sin(angle)) * reach;
      straw.color = (i.isEven ? back : const Color(0xFFB99654))
          .withValues(alpha: i.isEven ? .8 : .34);
      canvas.drawLine(at - way, at + way, straw);
    }
  }

  @override
  bool shouldRepaint(_StrawPainter old) =>
      old.p.dark != p.dark || old.p.seed != p.seed || old.floor != floor;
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
