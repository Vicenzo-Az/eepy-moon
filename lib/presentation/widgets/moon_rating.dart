import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import 'moon_painter.dart';

/// Qualidade percebida: lua grande que muda de fase (650ms, easeOutCubic) e
/// cinco luas de escolha. Tocar na nota escolhida de novo limpa a escolha.
class MoonRating extends StatelessWidget {
  const MoonRating({super.key, required this.value, required this.onChanged});

  /// 1 a 5, ou null (sem resposta).
  final int? value;
  final ValueChanged<int?> onChanged;

  static const double _bigSize = 88;
  static const Duration _duration = Duration(milliseconds: 650);

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final v = value;
    final target = v == null ? 0.0 : kMoonPhases[v - 1];
    final reduce = MediaQuery.disableAnimationsOf(context);
    final disc = Color.alphaBlend(AppPalette.field, p.surface);

    // Largura total: sem isto a coluna encolhe ao conteúdo e o pai (alinhado à
    // esquerda) a deixa fora do centro do cartão.
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: reduce ? Duration.zero : _duration,
              curve: Curves.easeOutCubic,
              builder: (context, fraction, _) => CustomPaint(
                size: const Size.square(_bigSize),
                painter: MoonPainter(
                  fraction: fraction,
                  discColor: disc,
                  litColor: AppPalette.moonLit,
                  borderColor: AppPalette.line,
                  glowColor: p.accent,
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.s8),
          Semantics(
            liveRegion: true,
            child: Text(
              v == null ? 'Como foi a noite?' : kQualityLabels[v - 1],
              style: AppText.value,
            ),
          ),
          const SizedBox(height: Space.s12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              for (var i = 1; i <= 5; i++)
                _MoonChoice(
                  key: ValueKey('moon-$i'),
                  number: i,
                  selected: v == i,
                  onTap: () => onChanged(v == i ? null : i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoonChoice extends StatelessWidget {
  const _MoonChoice({
    super.key,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final disc = Color.alphaBlend(AppPalette.field, p.surface);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Qualidade $number de 5: ${kQualityLabels[number - 1]}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: Sizes.minTap / 2,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: Sizes.minTap,
          height: Sizes.minTap,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppPalette.field : Colors.transparent,
            border: Border.all(
              color: selected ? p.accent2 : AppPalette.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: CustomPaint(
            size: const Size.square(30),
            painter: MoonPainter(
              fraction: kMoonPhases[number - 1],
              discColor: disc,
              litColor: AppPalette.moonLit,
              radiusFactor: 11 / 30,
            ),
          ),
        ),
      ),
    );
  }
}
