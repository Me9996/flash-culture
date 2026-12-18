import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/quiz_category.dart';

/// Motifs décoratifs disponibles pour les fonds.
enum PatternKind { dots, plus, waves, diamonds, rings, stars, grid, stripes }

/// Chaque domaine a son motif : on reconnaît l’ambiance au premier coup d’œil.
PatternKind patternFor(QuizCategory category) => switch (category) {
      QuizCategory.animaux ||
      QuizCategory.nature ||
      QuizCategory.cuisine =>
        PatternKind.dots,
      QuizCategory.espace ||
      QuizCategory.cinema ||
      QuizCategory.mythologie =>
        PatternKind.stars,
      QuizCategory.football ||
      QuizCategory.sport ||
      QuizCategory.jeux =>
        PatternKind.rings,
      QuizCategory.histoire ||
      QuizCategory.arts ||
      QuizCategory.litterature ||
      QuizCategory.philosophie =>
        PatternKind.diamonds,
      QuizCategory.geographie ||
      QuizCategory.musique ||
      QuizCategory.langues =>
        PatternKind.waves,
      QuizCategory.sciences ||
      QuizCategory.corps ||
      QuizCategory.culture ||
      QuizCategory.economie =>
        PatternKind.plus,
      QuizCategory.technologie ||
      QuizCategory.inventions ||
      QuizCategory.architecture ||
      QuizCategory.mathematiques =>
        PatternKind.grid,
      QuizCategory.actualites || QuizCategory.institutions => PatternKind.stripes,
    };

/// Dessine un motif répétitif. Si [animation] est fournie (0 → 1 en boucle),
/// le motif dérive doucement, sans à-coup au bouclage.
class PatternPainter extends CustomPainter {
  PatternPainter({required this.kind, required this.color, this.animation})
      : super(repaint: animation);

  final PatternKind kind;
  final Color color;
  final Animation<double>? animation;

  Paint get _fill => Paint()..color = color;

  Paint _stroke([double width = 1.5]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation?.value ?? 0.0;
    switch (kind) {
      case PatternKind.dots:
        _dots(canvas, size, t);
      case PatternKind.plus:
        _plus(canvas, size, t);
      case PatternKind.waves:
        _waves(canvas, size, t);
      case PatternKind.diamonds:
        _diamonds(canvas, size, t);
      case PatternKind.rings:
        _rings(canvas, size, t);
      case PatternKind.stars:
        _stars(canvas, size, t);
      case PatternKind.grid:
        _grid(canvas, size, t);
      case PatternKind.stripes:
        _stripes(canvas, size, t);
    }
  }

  void _dots(Canvas canvas, Size size, double t) {
    const s = 26.0;
    final paint = _fill;
    final shift = t * s;
    for (var r = -1; r * s < size.height + s; r++) {
      final stagger = r.isOdd ? s / 2 : 0.0;
      for (var c = -2; c * s < size.width + s; c++) {
        canvas.drawCircle(Offset(c * s + stagger + shift, r * s), 2, paint);
      }
    }
  }

  void _plus(Canvas canvas, Size size, double t) {
    const s = 46.0;
    final paint = _stroke(1.6);
    final shift = t * s;
    for (var r = -1; r * s < size.height + s; r++) {
      for (var c = -2; c * s < size.width + s; c++) {
        final p = Offset(c * s + shift, r * s);
        canvas.drawLine(p.translate(-6, 0), p.translate(6, 0), paint);
        canvas.drawLine(p.translate(0, -6), p.translate(0, 6), paint);
      }
    }
  }

  void _waves(Canvas canvas, Size size, double t) {
    const s = 30.0;
    final paint = _stroke(1.5);
    for (var r = -1; r * s < size.height + s; r++) {
      final path = Path();
      var first = true;
      for (var x = -10.0; x < size.width + 10; x += 8) {
        final y = r * s +
            5 * math.sin((x / 70) * 2 * math.pi + t * 2 * math.pi + r * 0.8);
        if (first) {
          path.moveTo(x, y);
          first = false;
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  void _diamonds(Canvas canvas, Size size, double t) {
    const s = 38.0;
    const d = 4.5;
    final paint = _fill;
    final shift = t * s;
    for (var r = -1; r * s < size.height + s; r++) {
      final stagger = r.isOdd ? s / 2 : 0.0;
      for (var c = -2; c * s < size.width + s; c++) {
        final x = c * s + stagger + shift;
        final y = r * s;
        final path = Path()
          ..moveTo(x, y - d)
          ..lineTo(x + d, y)
          ..lineTo(x, y + d)
          ..lineTo(x - d, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  void _rings(Canvas canvas, Size size, double t) {
    const step = 46.0;
    final paint = _stroke(1.6);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height);
    final centers = [
      Offset(size.width * 0.9, size.height * 0.1),
      Offset(size.width * 0.05, size.height * 0.95),
    ];
    for (final center in centers) {
      for (var i = 0; i * step < maxR + step; i++) {
        final radius = i * step + t * step;
        if (radius > 0) canvas.drawCircle(center, radius, paint);
      }
    }
  }

  Path _sparkle(Offset c, double r) {
    final k = r * 0.28;
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
  }

  void _stars(Canvas canvas, Size size, double t) {
    final rnd = math.Random(11);
    for (var i = 0; i < 30; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = 3 + rnd.nextDouble() * 7;
      final twinkle =
          0.45 + 0.55 * (0.5 + 0.5 * math.sin(2 * math.pi * (t + i / 7)));
      final paint = Paint()..color = color.withValues(alpha: color.a * twinkle);
      canvas.drawPath(_sparkle(Offset(x, y), r), paint);
    }
  }

  void _grid(Canvas canvas, Size size, double t) {
    const s = 36.0;
    final line = Paint()
      ..color = color.withValues(alpha: color.a * 0.6)
      ..strokeWidth = 1;
    final node = _fill;
    final shift = t * s;
    for (var c = -2; c * s < size.width + s; c++) {
      final x = c * s + shift;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var r = 0; r * s < size.height + s; r++) {
      canvas.drawLine(Offset(0, r * s), Offset(size.width, r * s), line);
    }
    for (var r = 0; r * s < size.height + s; r++) {
      for (var c = -2; c * s < size.width + s; c++) {
        if ((c + r).isEven) {
          canvas.drawCircle(Offset(c * s + shift, r * s), 2.2, node);
        }
      }
    }
  }

  void _stripes(Canvas canvas, Size size, double t) {
    const s = 22.0;
    final paint = _stroke(1.4);
    final shift = t * s;
    final n = (size.height / s).ceil() + 2;
    for (var c = -n; c * s < size.width + s; c++) {
      final x = c * s + shift;
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(PatternPainter old) =>
      old.kind != kind || old.color != color || old.animation != animation;
}

/// Fond dégradé + halos de couleur + motif (qui dérive doucement si [animate]).
/// Respecte le réglage système « réduire les animations ».
class PatternBackground extends StatefulWidget {
  const PatternBackground({
    super.key,
    required this.gradient,
    required this.accent,
    required this.child,
    this.kind = PatternKind.dots,
    this.opacity = 0.14,
    this.animate = false,
    this.glassMotifs = false,
  });

  final List<Color> gradient;
  final Color accent;
  final Widget child;
  final PatternKind kind;
  final double opacity;
  final bool animate;
  final bool glassMotifs;

  @override
  State<PatternBackground> createState() => _PatternBackgroundState();
}

class _PatternBackgroundState extends State<PatternBackground>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 40),
      )..repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = _controller;
    if (controller == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradient,
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -70,
          child: _Blob(color: widget.accent.withValues(alpha: 0.16), size: 260),
        ),
        Positioned(
          bottom: -110,
          left: -80,
          child: _Blob(color: widget.accent.withValues(alpha: 0.12), size: 300),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: PatternPainter(
                  kind: widget.kind,
                  color: widget.accent.withValues(alpha: widget.opacity),
                  animation: _controller,
                ),
              ),
            ),
          ),
        ),
        if (widget.glassMotifs)
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.13,
                child: Image.asset(
                  'assets/images/motifs_verre_vert.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
