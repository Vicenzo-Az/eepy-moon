import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';

/// Controle segmentado: fundo `field`, opção ativa em `accent`.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        color: AppPalette.field,
        borderRadius: Radii.r12,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                label: labels[i],
                excludeSemantics: true,
                onTap: () => onChanged(i),
                child: InkWell(
                  borderRadius: Radii.r8,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    height: Sizes.minTap,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: Radii.r8,
                      color: i == selectedIndex ? p.accent : Colors.transparent,
                    ),
                    child: Text(
                      labels[i],
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color:
                            i == selectedIndex ? p.onAccent : AppPalette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
