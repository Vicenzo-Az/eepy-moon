import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';

/// Cartão padrão: surface, raio 16, padding 16.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.s16),
      decoration: BoxDecoration(color: p.surface, borderRadius: Radii.r16),
      child: child,
    );
  }
}
