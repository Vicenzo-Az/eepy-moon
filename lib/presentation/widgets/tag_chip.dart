import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';

/// Etiqueta: contorno `line`; selecionada preenche com `accent` e usa
/// `onAccent`. O desenho tem 32dp, mas o alvo de toque tem 48dp.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final fg = selected ? p.onAccent : AppPalette.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.full,
        // 8dp acima e abaixo do desenho de 32dp => alvo de toque de 48dp, sem
        // esticar a largura (um Container com `alignment` ocuparia a linha toda).
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: Space.s12),
            decoration: BoxDecoration(
              borderRadius: Radii.full,
              color: selected ? p.accent : Colors.transparent,
              border: Border.all(color: selected ? p.accent : AppPalette.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  Icon(leading, size: 16, color: fg),
                  const SizedBox(width: Space.s4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
