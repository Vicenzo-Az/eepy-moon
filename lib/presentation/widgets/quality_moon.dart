import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import 'moon_painter.dart';

/// Lua pequena da qualidade (1 a 5), sem animação. Decorativa: quem usa deve
/// escrever o rótulo ao lado.
class QualityMoon extends StatelessWidget {
  const QualityMoon({super.key, required this.quality, this.size = 20});

  final int quality;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: MoonPainter(
            fraction: kMoonPhases[quality - 1],
            discColor: AppPalette.field,
            litColor: AppPalette.moonLit,
            radiusFactor: 0.4,
          ),
        ),
      ),
    );
  }
}
