import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/presentation/home/week_chart.dart';
import 'package:eepy_moon/presentation/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  setUpAll(useTestFonts);

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final repo = InMemorySleepRepository();
    for (final n in octoberFixture()) {
      await repo.saveNight(n);
    }
    await tester.pumpWidget(
      testApp(
        overrides: [
          sleepRepositoryProvider.overrideWithValue(repo),
          settingsRepositoryProvider
              .overrideWithValue(InMemorySettingsRepository()),
          clockProvider.overrideWithValue(testClock),
        ],
        home: const AppShell(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a barra tem as quatro abas e Análises é uma delas',
      (tester) async {
    await pumpShell(tester);
    for (final label in ['Início', 'Histórico', 'Análises', 'Ajustes']) {
      expect(find.text(label), findsWidgets);
    }
    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('Análises')));
    await tester.pumpAndSettle();
    expect(find.text('Comparar com outro mês'), findsOneWidget);
  });

  testWidgets('tocar no gráfico de 7 dias da Home abre a aba Análises',
      (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byType(WeekChart));
    await tester.pumpAndSettle();
    expect(find.text('Comparar com outro mês'), findsOneWidget);
    final container =
        ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    expect(container.read(shellTabProvider), kTabAnalysis);
  });
}
