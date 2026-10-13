import 'package:flutter/material.dart';

/// Frações iluminadas da lua para as notas 1 a 5.
const List<double> kMoonPhases = [0.1, 0.3, 0.5, 0.75, 1.0];

/// Rótulos falados e exibidos para as notas 1 a 5.
const List<String> kQualityLabels = [
  'Péssima',
  'Ruim',
  'Razoável',
  'Boa',
  'Ótima',
];

/// Parte iluminada da lua: [fraction] de 0 (nada) a 1 (cheia), à direita.
///
/// Um semicírculo da direita (de cima para baixo) fechado por meia elipse de
/// largura `r * |1 - 2f|`: abaixo de 0,5 a elipse bulge para a direita
/// (crescente), acima de 0,5 para a esquerda (gibosa).
Path moonLitPath(Offset center, double r, double fraction) {
  final rx = (r * (1 - 2 * fraction)).abs();
  final path = Path()..moveTo(center.dx, center.dy - r);
  path.arcToPoint(
    Offset(center.dx, center.dy + r),
    radius: Radius.circular(r),
  );
  if (rx < 0.01) {
    path.lineTo(center.dx, center.dy - r);
  } else {
    path.arcToPoint(
      Offset(center.dx, center.dy - r),
      radius: Radius.elliptical(rx, r),
      clockwise: fraction >= 0.5,
    );
  }
  return path..close();
}

class MoonPainter extends CustomPainter {
  const MoonPainter({
    required this.fraction,
    required this.discColor,
    required this.litColor,
    this.borderColor,
    this.glowColor,
    this.radiusFactor = 30 / 88,
  });

  final double fraction;
  final Color discColor;
  final Color litColor;
  final Color? borderColor;

  /// Se informado, desenha o brilho ao redor, mais forte quanto mais cheia.
  final Color? glowColor;

  /// Raio da lua como fração do lado (30/88 na lua grande, 11/30 nas pequenas).
  final double radiusFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final side = size.shortestSide;
    final r = side * radiusFactor;

    final glow = glowColor;
    if (glow != null && fraction > 0) {
      final alpha = ((0.45 * fraction * 0.9) * 255).round();
      final rect = Rect.fromCircle(center: c, radius: side * 43 / 88);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            glow.withAlpha(alpha),
            glow.withAlpha(alpha),
            glow.withAlpha(0),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(rect);
      canvas.drawCircle(c, rect.width / 2, paint);
    }

    canvas.drawCircle(c, r, Paint()..color = discColor);
    final border = borderColor;
    if (border != null) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = border,
      );
    }
    if (fraction > 0.001) {
      canvas.drawPath(moonLitPath(c, r, fraction), Paint()..color = litColor);
    }
  }

  @override
  bool shouldRepaint(MoonPainter old) =>
      old.fraction != fraction ||
      old.discColor != discColor ||
      old.litColor != litColor ||
      old.borderColor != borderColor ||
      old.glowColor != glowColor ||
      old.radiusFactor != radiusFactor;
}
