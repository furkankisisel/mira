import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The first screen: the three hills of the Mira mark rise from the ground
/// one after another, the sun comes up behind the middle one and the name
/// settles in underneath. Same colours as the launcher icon and the native
/// splash, so the hand-over from the system splash is seamless.
class SplashScreen extends StatefulWidget {
  final VoidCallback onInitializationComplete;

  const SplashScreen({super.key, required this.onInitializationComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) widget.onInitializationComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final look = dark ? MarkLook.dark : MarkLook.light;
    final name = Theme.of(context).textTheme.displaySmall!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          color: look.ink,
        );

    return Scaffold(
      backgroundColor: look.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final word = Curves.easeOutCubic.transform(_span(t, .62, 1));
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GroundPainter(
                    look: look,
                    rise: Curves.easeOutCubic.transform(_span(t, 0, .45)),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 150,
                      child: CustomPaint(
                        painter: MiraMarkPainter(look: look, progress: t),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: word,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - word)),
                        child: Text('Mira', style: name),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

double _span(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

/// Colours of the mark, matching the launcher icons.
class MarkLook {
  const MarkLook({
    required this.background,
    required this.tall,
    required this.middle,
    required this.cap,
    required this.middleCap,
    required this.sun,
    required this.ink,
    required this.far,
    required this.near,
  });

  final Color background, tall, middle, cap, middleCap, sun, ink, far, near;

  static const light = MarkLook(
    background: Color(0xFFF2EFE6),
    tall: Color(0xFF2F5A31),
    middle: Color(0xFF7F9C66),
    cap: Color(0xFFA9BF90),
    middleCap: Color(0xFFC3D3AE),
    sun: Color(0xFFE2A445),
    ink: Color(0xFF2F5A31),
    far: Color(0xFFE4E6D6),
    near: Color(0xFFD5DEC4),
  );

  static const dark = MarkLook(
    background: Color(0xFF1F2A1C),
    tall: Color(0xFF7E9C68),
    middle: Color(0xFF5E7A4D),
    cap: Color(0xFFEFEBDF),
    middleCap: Color(0xFFD9DFCB),
    sun: Color(0xFFE9C46A),
    ink: Color(0xFFEFEBDF),
    far: Color(0xFF243121),
    near: Color(0xFF2A3926),
  );
}

/// The Mira mark: three hills that read as an M, with a sun behind the
/// middle one. [progress] 0..1 grows it out of the ground; 1 is the still
/// mark.
class MiraMarkPainter extends CustomPainter {
  MiraMarkPainter({required this.look, this.progress = 1});

  final MarkLook look;
  final double progress;

  // x0, x1, top, cut at x0, cut at x1, delay; in a 24 unit box.
  static const _hills = [
    (3.0, 8.0, 3.0, 5.6, 9.2, 0.00),
    (16.0, 21.0, 3.0, 9.2, 5.6, 0.10),
    (9.5, 14.5, 8.0, 10.6, 14.2, 0.20),
  ];
  static const _bottom = 21.0;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / 24;
    canvas.save();
    canvas.translate(
      (size.width - 24 * u) / 2,
      (size.height - 24 * u) / 2,
    );
    canvas.scale(u);
    // Nothing shows below the ground line while the hills rise.
    canvas.clipRect(const Rect.fromLTRB(-2, -4, 26, _bottom));

    final sun = Curves.easeOutCubic.transform(_span(progress, .55, .95));
    canvas.drawCircle(
      Offset(12, 8.6 + (1 - sun) * 16),
      3.1,
      Paint()..color = look.sun,
    );

    for (final (x0, x1, top, c0, c1, delay) in _hills) {
      final p = Curves.easeOutCubic.transform(
        _span(progress, delay, delay + .45),
      );
      final drop = (1 - p) * (_bottom - top + 1);
      final w = x1 - x0;
      final middle = x0 == 9.5;
      final pillar = RRect.fromLTRBR(
        x0,
        top + drop,
        x1,
        _bottom + drop,
        Radius.circular(w / 2),
      );
      canvas.drawRRect(
        pillar,
        Paint()..color = middle ? look.middle : look.tall,
      );
      canvas.save();
      canvas.clipRRect(pillar);
      final slope = (c1 - c0) / w;
      canvas.drawPath(
        Path()
          ..moveTo(x0 - 1, top - 5 + drop)
          ..lineTo(x1 + 1, top - 5 + drop)
          ..lineTo(x1 + 1, c1 + slope + drop)
          ..lineTo(x0 - 1, c0 - slope + drop)
          ..close(),
        Paint()..color = middle ? look.middleCap : look.cap,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MiraMarkPainter old) =>
      old.progress != progress || old.look != look;
}

/// Two soft hills along the bottom of the screen.
class _GroundPainter extends CustomPainter {
  _GroundPainter({required this.look, required this.rise});

  final MarkLook look;
  final double rise;

  @override
  void paint(Canvas canvas, Size size) {
    final lift = (1 - rise) * 120;
    void ridge(double base, double amp, double k, double phase, Color c) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 8; x += 8) {
        final v = x / size.width;
        path.lineTo(
          x,
          base +
              lift +
              amp * math.sin(v * math.pi * k + phase) +
              amp * .5 * math.sin(v * math.pi * k * 2.3 + phase * 2),
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = c);
    }

    ridge(size.height * .86, 14, 1.6, .8, look.far);
    ridge(size.height * .92, 10, 1.2, 2.1, look.near);
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.rise != rise || old.look != look;
}
