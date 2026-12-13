import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/presentation/home/week_chart.dart';
import 'package:eepy_moon/presentation/shell/app_bottom_bar.dart';
import 'package:eepy_moon/presentation/shell/app_shell.dart';
import 'package:eepy_moon/presentation/shell/register_fab.dart';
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
        of: find.byType(AppBottomBar), matching: find.text('Análises')));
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

  Future<void> goTo(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(
        of: find.byType(AppBottomBar), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  Size cta(WidgetTester tester) =>
      tester.getSize(find.byKey(const ValueKey('register-cta')));
  Rect rectOf(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(ValueKey(key)));

  testWidgets('"Registrar" ocupa a largura da página na Home e recolhe para '
      'dentro do "+" nas demais abas', (tester) async {
    await pumpShell(tester);
    final screen = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final fullWidth = screen - 2 * RegisterFab.expandedMargin;
    expect(cta(tester).width, closeTo(fullWidth, 0.5));
    expect(cta(tester).height, RegisterFab.size);

    await goTo(tester, 'Histórico');
    expect(rectOf(tester, 'register-cta'), rectOf(tester, 'bar-action'));

    await goTo(tester, 'Início');
    expect(cta(tester).width, closeTo(fullWidth, 0.5));
  });

  testWidgets('o "+" nunca sai do lugar: centralizado na barra, sobre a borda',
      (tester) async {
    await pumpShell(tester);
    final screenCenter = tester.view.physicalSize.width / 3 / 2;
    final barTop = tester.getTopLeft(find.byType(AppBottomBar)).dy;
    final before = rectOf(tester, 'bar-action');
    expect(before.size, const Size(RegisterFab.size, RegisterFab.size));
    expect(before.center.dx, closeTo(screenCenter, 0.5));
    expect(before.top, lessThan(barTop));
    expect(before.bottom, greaterThan(barTop));

    for (final tab in ['Histórico', 'Análises', 'Ajustes', 'Início']) {
      await goTo(tester, tab);
      expect(rectOf(tester, 'bar-action'), before, reason: tab);
    }
  });

  testWidgets('na Home o "Registrar" fica acima do "+", sem sobrepor',
      (tester) async {
    await pumpShell(tester);
    final plus = rectOf(tester, 'bar-action');
    final register = rectOf(tester, 'register-cta');
    expect(register.bottom, lessThan(plus.top));
    expect(register.center.dx, closeTo(plus.center.dx, 0.5));
  });

  // Invariante pedida: o botão grande só fica mais largo que o "+" quando está
  // inteiro acima da barra (nunca cobre a barra), na ida e na volta.
  Future<void> expectNeverWideOverBar(WidgetTester tester, String tab) async {
    final barTop = tester.getTopLeft(find.byType(AppBottomBar)).dy;
    await tester.tap(find.descendant(
        of: find.byType(AppBottomBar), matching: find.text(tab)));
    var sawWide = false;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      final r = tester.getRect(find.byKey(const ValueKey('register-cta')));
      if (r.width > RegisterFab.size + 0.5) {
        sawWide = true;
        expect(r.bottom, lessThanOrEqualTo(barTop + 0.5),
            reason: 'largo (${r.width}) cobrindo a barra em ${i * 20}ms');
      }
    }
    await tester.pumpAndSettle();
    expect(sawWide, isTrue);
  }

  testWidgets('ao sair da Home: encolhe na horizontal acima da barra e só '
      'depois desce para o "+"', (tester) async {
    await pumpShell(tester);
    await expectNeverWideOverBar(tester, 'Histórico');
  });

  testWidgets('ao voltar para a Home: sobe na vertical e só depois de fora da '
      'barra se espalha', (tester) async {
    await pumpShell(tester);
    await goTo(tester, 'Histórico');
    await expectNeverWideOverBar(tester, 'Início');
  });

  testWidgets('os destinos ficam no mesmo lugar ao trocar de aba',
      (tester) async {
    await pumpShell(tester);
    Offset at(String label) => tester.getCenter(find.descendant(
        of: find.byType(AppBottomBar), matching: find.text(label)));
    final before = {
      for (final l in ['Início', 'Histórico', 'Análises', 'Ajustes']) l: at(l),
    };
    await goTo(tester, 'Análises');
    await goTo(tester, 'Início');
    for (final e in before.entries) {
      expect(at(e.key), e.value, reason: e.key);
    }
  });

  testWidgets('o botão central abre o registro, na Home e nas outras abas',
      (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const ValueKey('register-cta')));
    await tester.pumpAndSettle();
    expect(find.text('Dia em que acordou'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar')); // o Registro tem seu próprio botão
    await tester.pumpAndSettle();

    await goTo(tester, 'Histórico');
    await tester.tap(find.byKey(const ValueKey('bar-action')));
    await tester.pumpAndSettle();
    expect(find.text('Dia em que acordou'), findsOneWidget);
  });
}
