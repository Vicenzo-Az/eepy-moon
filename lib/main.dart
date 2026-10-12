import 'package:flutter/material.dart';

import 'core/theme/app_palette.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_tokens.dart';

void main() => runApp(const EepyMoonApp());

class EepyMoonApp extends StatelessWidget {
  const EepyMoonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eepy Moon',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(AppPalette.defaultPreset),
      home: const _TokensPreview(),
    );
  }
}

/// Tela provisória só para ver os tokens no aparelho. As telas reais entram
/// no passo 4 da Etapa 5.
class _TokensPreview extends StatelessWidget {
  const _TokensPreview();

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.s20,
            Space.s28,
            Space.s20,
            Space.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Boa noite', style: AppText.title),
              const SizedBox(height: Space.s20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Space.s16),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: Radii.r16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sono de hoje',
                      style: AppText.caption.copyWith(color: AppPalette.muted),
                    ),
                    const SizedBox(height: Space.s4),
                    Text('7h 17min', style: AppText.display),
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
