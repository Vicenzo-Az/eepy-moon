import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../presentation/intro/starry_intro.dart';
import '../presentation/shell/app_shell.dart';
import 'providers.dart';

class EepyMoonApp extends ConsumerWidget {
  const EepyMoonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider);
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
      home: const IntroGate(child: AppShell()),
    );
  }
}
