import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';
import '../presentation/registro/registro_screen.dart';
import 'providers.dart';

class EepyMoonApp extends ConsumerWidget {
  const EepyMoonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presetId = ref.watch(settingsProvider).valueOrNull?.themePreset;
    final palette =
        presetId == null ? AppPalette.defaultPreset : AppPalette.byId(presetId);

    return MaterialApp(
      title: 'Eepy Moon',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _HomePlaceholder(),
    );
  }
}

/// Provisória: a Home real entra no próximo passo. Só leva ao Registro.
class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context) {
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
              Text('Eepy Moon', style: AppText.title),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: Radii.r12,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RegistroScreen(),
                    ),
                  ),
                  child: Text('Registrar', style: AppText.value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
