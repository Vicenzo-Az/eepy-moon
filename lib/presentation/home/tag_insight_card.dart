import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/services/tag_insights.dart';
import '../etiquetas/tag_insight_text.dart';

/// Destaque discreto na Home: aparece só quando há um padrão forte entre uma
/// etiqueta de "antes de dormir" e o sono. Toque abre as Análises.
class TagInsightCard extends StatelessWidget {
  const TagInsightCard({super.key, required this.effect, required this.onTap});

  final TagEffect effect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Semantics(
      button: true,
      label: '${highlightTitle(effect)}. ${highlightBody(effect)}',
      hint: 'Abre as análises',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: const ValueKey('tag-insight'),
        onTap: onTap,
        borderRadius: Radii.r16,
        child: Ink(
          padding: const EdgeInsets.all(Space.s16),
          decoration: BoxDecoration(
            borderRadius: Radii.r16,
            border: Border.all(color: p.accent.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 20, color: p.accent),
              const SizedBox(width: Space.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(highlightTitle(effect), style: AppText.value),
                    const SizedBox(height: Space.s4),
                    Text(highlightBody(effect), style: AppText.body),
                    const SizedBox(height: Space.s4),
                    Text(
                      highlightFootnote(effect),
                      style: AppText.caption.copyWith(color: AppPalette.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
