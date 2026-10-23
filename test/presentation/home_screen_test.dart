import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/presentation/home/home_screen.dart';
import 'package:eepy_moon/presentation/home/week_chart.dart';
import 'package:eepy_moon/domain/services/sleep_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

Future<InMemorySleepRepository> pumpHome(
  WidgetTester tester, {
  List<SleepEntry> nights = const [],
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(1080, 5400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemorySleepRepository();
  for (final n in nights) {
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
      home: const HomeScreen(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(useTestFonts);

  testWidgets('carregando mostra o esqueleto, sem spinner', (tester) async {
    await pumpHome(tester, settle: false);
    expect(find.byKey(const ValueKey('home-skeleton')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-skeleton')), findsNothing);
  });

  testWidgets('sem registros: mensagem vazia e métricas com "—"',
      (tester) async {
    await pumpHome(tester);
    expect(find.text('Nenhuma noite registrada'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('Faltam 7 noites'), findsOneWidget);
    expect(find.text('Registrar'), findsOneWidget);
  });

  testWidgets('com as noites de outubro mostra última noite, SRI e eficiência',
      (tester) async {
    await pumpHome(tester, nights: octoberFixture());
    expect(find.text('7h 17min'), findsOneWidget);
    expect(find.textContaining('SEX 9 OUT'), findsOneWidget);
    expect(find.text('17min acima da meta'), findsOneWidget);
    expect(find.textContaining('Deitou 23:40'), findsOneWidget);
    expect(find.textContaining('82'), findsWidgets);
    expect(find.text('95%'), findsOneWidget);
    expect(find.textContaining('9 noites'), findsOneWidget);
  });

  testWidgets('abaixo da meta é dito por extenso', (tester) async {
    await pumpHome(tester, nights: [night(9, '00:00', '06:00')]);
    expect(find.text('1h 00min abaixo da meta'), findsOneWidget);
  });

  testWidgets('tocar no card de SRI abre a explicação e fecha em "Entendi"',
      (tester) async {
    await pumpHome(tester, nights: octoberFixture());
    await tester.tap(find.text('REGULARIDADE'));
    await tester.pumpAndSettle();
    expect(find.text('Regularidade (SRI)'), findsOneWidget);
    // estado atual do usuário (fixture de outubro: SRI 82, 9 noites, 8 pares)
    expect(find.text('SEU ESTADO ATUAL'), findsOneWidget);
    expect(find.text('82 de 100'), findsOneWidget);
    expect(find.text('Pares de dias comparados'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();
    expect(find.text('Regularidade (SRI)'), findsNothing);
  });

  testWidgets('tocar no card de Eficiência abre a explicação', (tester) async {
    await pumpHome(tester, nights: octoberFixture());
    await tester.tap(find.text('EFICIÊNCIA'));
    await tester.pumpAndSettle();
    expect(find.text('Eficiência do sono'), findsOneWidget);
    expect(find.text('SEU ESTADO ATUAL'), findsOneWidget);
    expect(find.text('Média (14 dias)'), findsOneWidget);
    expect(find.text('Sono médio por noite'), findsOneWidget);
    expect(find.text('Última noite'), findsOneWidget);
  });

  testWidgets('sem dados, o diálogo do SRI diz quantas noites faltam',
      (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('REGULARIDADE'));
    await tester.pumpAndSettle();
    expect(find.text('SEU ESTADO ATUAL'), findsOneWidget);
    expect(find.text('faltam 7 noites'), findsOneWidget);
  });

  testWidgets('os cards de métrica têm o ícone de informação', (tester) async {
    await pumpHome(tester, nights: octoberFixture());
    expect(find.byIcon(Icons.info_outline_rounded), findsNWidgets(2));
  });

  testWidgets('"Registrar" abre a tela de registro', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
    expect(find.text('Dia em que acordou'), findsOneWidget);
  });

  testWidgets('tocar no gráfico leva para a aba Análises', (tester) async {
    await pumpHome(tester, nights: octoberFixture());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    expect(container.read(shellTabProvider), kTabHome);
    await tester.tap(find.byType(WeekChart));
    await tester.pump();
    expect(container.read(shellTabProvider), kTabAnalysis);
  });

  test('descrição falada do gráfico cita dias sem registro e a meta', () {
    final chart = WeekChart(
      days: [
        DaySleep(date: DateTime.utc(2026, 10, 11), sleepMinutes: 437),
        DaySleep(date: DateTime.utc(2026, 10, 12), sleepMinutes: null),
      ],
      goalMinutes: 420,
      today: DateTime.utc(2026, 10, 12),
    );
    expect(chart.semanticsLabel, contains('dom 11 out: 7h 17min'));
    expect(chart.semanticsLabel, contains('seg 12 out: sem registro'));
    expect(chart.semanticsLabel, contains('Meta 7h 00min'));
  });
}
