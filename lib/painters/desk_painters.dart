import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/letter_theme.dart';

class WoodDeskPainter extends CustomPainter {
  final double flicker;
  final Color glow;
  final Color woodTop;
  final Color woodMid;
  final Color woodBottom;

  WoodDeskPainter({
    required this.flicker,
    required this.glow,
    this.woodTop = const Color(0xFF3D2418),
    this.woodMid = const Color(0xFF2A1A12),
    this.woodBottom = const Color(0xFF1A100A),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [woodTop, woodMid, woodBottom],
          const [0.0, 0.45, 1.0],
        ),
    );

    final grain = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFF3D2418).withValues(alpha: 0.22);
    for (var i = 0; i < 10; i++) {
      final y = size.height * (i / 10) + 8 * math.sin(i * 0.7);
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 3 * math.sin(i.toDouble())), grain);
    }

    final knot = Paint()..color = const Color(0xFF0A0604).withValues(alpha: 0.35);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.78, size.height * 0.22), width: 42, height: 18), knot);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.18, size.height * 0.62), width: 28, height: 12), knot);

    final light = 0.22 + 0.08 * flicker;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.16, size.height * 0.88),
          size.shortestSide * 0.95,
          [
            glow.withValues(alpha: light),
            glow.withValues(alpha: 0.06),
            Colors.transparent,
          ],
          const [0.0, 0.38, 1.0],
        ),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.45),
          size.longestSide * 0.72,
          [
            Colors.transparent,
            const Color(0xFF1A100A).withValues(alpha: 0.38),
          ],
        ),
    );
  }

  @override
  bool shouldRepaint(WoodDeskPainter oldDelegate) =>
      oldDelegate.flicker != flicker ||
      oldDelegate.glow != glow ||
      oldDelegate.woodTop != woodTop ||
      oldDelegate.woodMid != woodMid ||
      oldDelegate.woodBottom != woodBottom;
}

class DeskAtmospherePainter extends CustomPainter {
  final Color glow;

  const DeskAtmospherePainter({required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.18, size.height * 0.92),
          size.shortestSide * 0.95,
          [
            glow.withValues(alpha: 0.2),
            glow.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          const [0.0, 0.42, 1.0],
        ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [
            Colors.black.withValues(alpha: 0.22),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.38),
          ],
          const [0.0, 0.28, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(DeskAtmospherePainter oldDelegate) => oldDelegate.glow != glow;
}

class BlotterPainter extends CustomPainter {
  const BlotterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20));
    canvas.drawRRect(
      r.shift(const Offset(0, 10)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          const [Color(0xFF3A1A16), Color(0xFF1C0E0C)],
        ),
    );

    final stitch = Paint()
      ..color = const Color(0xFFE4C56A).withValues(alpha: 0.28)
      ..strokeWidth = 1.05
      ..style = PaintingStyle.stroke;
    final inner = r.deflate(9).outerRect;
    _dashedRect(canvas, inner, stitch);

    final gilt = Paint()
      ..color = const Color(0xFFE4C56A).withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const arm = 14.0;
    void corner(Offset o, double dx, double dy) {
      canvas.drawLine(o, o.translate(dx * arm, 0), gilt);
      canvas.drawLine(o, o.translate(0, dy * arm), gilt);
    }

    corner(Offset(14, 14), 1, 1);
    corner(Offset(size.width - 14, 14), -1, 1);
    corner(Offset(14, size.height - 14), 1, -1);
    corner(Offset(size.width - 14, size.height - 14), -1, -1);
  }

  void _dashedRect(Canvas canvas, Rect rect, Paint paint) {
    const dash = 5.0;
    const gap = 4.0;
    void run(Offset a, Offset b) {
      final d = b - a;
      final len = d.distance;
      final dir = d / len;
      var t = 0.0;
      while (t < len) {
        final n = math.min(dash, len - t);
        canvas.drawLine(a + dir * t, a + dir * (t + n), paint);
        t += dash + gap;
      }
    }

    run(rect.topLeft, rect.topRight);
    run(rect.topRight, rect.bottomRight);
    run(rect.bottomRight, rect.bottomLeft);
    run(rect.bottomLeft, rect.topLeft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PaperPainter extends CustomPainter {
  final bool lined;
  final double radius;
  final double lineStart;

  PaperPainter({this.lined = true, this.radius = 10, this.lineStart = 96});

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          const [Color(0xFFFFF6E8), Color(0xFFF3E2C4)],
        ),
    );

    final fiber = Paint()
      ..strokeWidth = 0.6
      ..color = const Color(0xFFC4A574).withValues(alpha: 0.14);
    for (var i = 0; i < 16; i++) {
      final y = size.height * (i / 16);
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y + 2 * math.sin(i.toDouble())), fiber);
    }

    canvas.drawLine(
      Offset(28, 18),
      Offset(28, size.height - 18),
      Paint()
        ..color = const Color(0xFFC44A6A).withValues(alpha: 0.22)
        ..strokeWidth = 1.4,
    );

    if (lined) {
      final line = Paint()
        ..strokeWidth = 1
        ..color = const Color(0xFFD4C09A).withValues(alpha: 0.55);
      for (var y = lineStart; y < size.height - 20; y += 30) {
        canvas.drawLine(Offset(40, y), Offset(size.width - 22, y), line);
      }
    }

    canvas.drawRRect(
      r.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFC9B48A).withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(PaperPainter oldDelegate) =>
      oldDelegate.lined != lined || oldDelegate.radius != radius || oldDelegate.lineStart != lineStart;
}

class WaxSealPainter extends CustomPainter {
  final WaxKind kind;
  final String monogram;
  final double crack;
  final bool simple;

  WaxSealPainter({
    required this.kind,
    required this.monogram,
    this.crack = 0,
    this.simple = false,
  });

  Path _scallop(Offset c, double r) {
    const n = 12;
    const steps = n * 4;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * math.pi * 2 - math.pi / 2;
      final s = 1 + 0.055 * math.sin(a * n);
      final p = Offset(c.dx + math.cos(a) * r * s, c.dy + math.sin(a) * r * s);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  void _drawSeal(Canvas canvas, Size size, {required double split}) {
    final c = Offset(size.width / 2 + split * 10, size.height / 2 + split.abs() * 4);
    final r = size.shortestSide * 0.42;
    final path = simple
        ? (Path()..addOval(Rect.fromCircle(center: c, radius: r)))
        : _scallop(c, r);

    canvas.drawPath(
      path.shift(const Offset(1.5, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(-r * 0.22, -r * 0.28),
          r * 1.15,
          [kind.light, kind.color, kind.dark],
          const [0.0, 0.45, 1.0],
        ),
    );

    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = kind.dark.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      c,
      r * 0.52,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = kind.light.withValues(alpha: 0.35),
    );

    if (monogram.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: monogram,
          style: TextStyle(
            fontSize: r * 0.55,
            fontWeight: FontWeight.w700,
            color: kind.dark.withValues(alpha: 0.82),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2 - 1));
    }

    canvas.drawArc(
      Rect.fromCircle(center: c.translate(-r * 0.18, -r * 0.22), radius: r * 0.42),
      -2.4,
      1.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (crack <= 0) {
      _drawSeal(canvas, size, split: 0);
      return;
    }
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width / 2, size.height));
    canvas.translate(-crack * 14, -crack * 6);
    canvas.rotate(-crack * 0.18);
    _drawSeal(canvas, size, split: -crack);
    canvas.restore();

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height));
    canvas.translate(crack * 14, crack * 8);
    canvas.rotate(crack * 0.2);
    _drawSeal(canvas, size, split: crack);
    canvas.restore();
  }

  @override
  bool shouldRepaint(WaxSealPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.monogram != monogram ||
      oldDelegate.crack != crack ||
      oldDelegate.simple != simple;
}

class FlamePainter extends CustomPainter {
  final double t;

  FlamePainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.62);
    final flicker = 0.92 + 0.08 * math.sin(t * math.pi * 2);

    Path tear(double w, double h) {
      final p = Path()
        ..moveTo(c.dx, c.dy - h)
        ..cubicTo(c.dx + w, c.dy - h * 0.35, c.dx + w * 0.7, c.dy + h * 0.15, c.dx, c.dy + h * 0.22)
        ..cubicTo(c.dx - w * 0.7, c.dy + h * 0.15, c.dx - w, c.dy - h * 0.35, c.dx, c.dy - h);
      return p;
    }

    canvas.drawPath(
      tear(18 * flicker, 28 * flicker),
      Paint()
        ..color = const Color(0xFFFF6A2A).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawPath(
      tear(11 * flicker, 22 * flicker),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(c.dx, c.dy - 24),
          Offset(c.dx, c.dy + 8),
          const [Color(0xFFFFF3C4), Color(0xFFFFB14A), Color(0xFFFF6A2A)],
          const [0.0, 0.55, 1.0],
        ),
    );
    canvas.drawPath(tear(5.5, 12), Paint()..color = const Color(0xFFFFFBEA));
    canvas.drawRect(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 14), width: 2.2, height: 8),
      Paint()..color = const Color(0xFF2A1810),
    );
  }

  @override
  bool shouldRepaint(FlamePainter oldDelegate) => oldDelegate.t != t;
}

class EnvelopePainter extends CustomPainter {
  final Color paper;
  final bool sealed;

  EnvelopePainter({required this.paper, required this.sealed});

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    canvas.drawRRect(
      r.shift(const Offset(0, 5)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    canvas.drawRRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [Color.lerp(paper, Colors.white, 0.06)!, Color.lerp(paper, const Color(0xFFDCC39A), 0.28)!],
        ),
    );

    final flapH = size.height * 0.34;
    final flap = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 8)
      ..lineTo(size.width / 2, flapH)
      ..lineTo(0, 8)
      ..close();
    canvas.drawPath(
      flap,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, flapH),
          [
            Color.lerp(paper, const Color(0xFFC9B48A), 0.12)!,
            Color.lerp(paper, const Color(0xFFB8956A), 0.28)!,
          ],
        ),
    );

    canvas.drawLine(
      Offset(0, 8),
      Offset(size.width / 2, flapH),
      Paint()
        ..color = const Color(0xFFB89A68).withValues(alpha: 0.55)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(size.width, 8),
      Offset(size.width / 2, flapH),
      Paint()
        ..color = const Color(0xFFB89A68).withValues(alpha: 0.55)
        ..strokeWidth = 1,
    );

    canvas.drawRRect(
      r.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFB89A68).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(EnvelopePainter oldDelegate) =>
      oldDelegate.paper != paper || oldDelegate.sealed != sealed;
}
