import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/core/clock.dart';
import 'package:eepy_moon/core/theme/app_palette.dart';
import 'package:eepy_moon/core/theme/app_text.dart';
import 'package:eepy_moon/core/theme/app_theme.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/presentation/registro/registro_form.dart';
import 'package:eepy_moon/presentation/registro/registro_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Segunda-feira, 12 de outubro de 2026, 09:00 (hora de parede).
final FixedClock testClock = FixedClock(
  instant: DateTime.utc(2026, 10, 12, 12),
  wall: DateTime.utc(2026, 10, 12, 9),
);

/// Chame em `setUpAll` de todo teste de widget: o google_fonts tentaria baixar
/// a fonte na rede.
void useTestFonts() => AppText.useGoogleFonts = false;

/// Tela inicial mínima com um botão "abrir" que empilha a tela testada, para
/// que `Navigator.pop` e a SnackBar funcionem como no app.
class Host extends StatelessWidget {
  const Host({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: builder)),
          child: const Text('abrir'),
        ),
      ),
    );
  }
}

Widget testApp({
  required List<Override> overrides,
  required Widget home,
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: buildTheme(AppPalette.defaultPreset),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

/// Abre a tela de Registro sobre o [Host] e devolve o repositório usado.
Future<InMemorySleepRepository> pumpRegistro(
  WidgetTester tester, {
  SleepEntry? editing,
  SleepFormState? initialSleep,
  NapFormState? initialNap,
  RegistroTab tab = RegistroTab.sono,
  InMemorySleepRepository? repo,
}) async {
  // Alto o bastante para a tela inteira caber sem rolar (a fonte de teste, Ahem,
  // é bem mais larga que a real e faz os textos quebrarem em mais linhas).
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final r = repo ?? InMemorySleepRepository();
  await tester.pumpWidget(
    testApp(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(r),
        settingsRepositoryProvider
            .overrideWithValue(InMemorySettingsRepository()),
        clockProvider.overrideWithValue(testClock),
        idGeneratorProvider.overrideWithValue(() => 'novo-id'),
      ],
      home: Host(
        builder: (_) => RegistroScreen(
          editing: editing,
          initialSleep: initialSleep,
          initialNap: initialNap,
          initialTab: tab,
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return r;
}
