import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/presentation/historico/historico_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

Future<InMemorySleepRepository> pumpHistorico(
  WidgetTester tester, {
  List<SleepEntry> nights = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 7200);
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
      home: const HistoricoScreen(),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Finder card(String id) => find.byKey(ValueKey('entry-$id'));

void main() {
  setUpAll(useTestFonts);

  testWidgets('mostra mês, resumo e semanas', (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    expect(find.text('outubro de 2026'), findsOneWidget);
    expect(find.text('RESUMO DO MÊS'), findsOneWidget);
    expect(find.text('7/9'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
    expect(find.text('SEMANA 5 – 11 OUT'), findsOneWidget);
    expect(find.text('SEMANA 28 SET – 4 OUT'), findsOneWidget);
    expect(card('n9'), findsOneWidget);
    expect(card('n1'), findsOneWidget);
  });

  testWidgets('tocar no card expande e mostra os detalhes', (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    expect(find.text('Dormiu (estimado)'), findsNothing);
    await tester.tap(card('n9'));
    await tester.pumpAndSettle();
    expect(find.text('Dormiu (estimado)'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    // abrir outro fecha o primeiro
    await tester.tap(card('n8'));
    await tester.pumpAndSettle();
    expect(find.text('Dormiu (estimado)'), findsOneWidget);
  });

  testWidgets('excluir pede confirmação, remove e permite desfazer',
      (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    await tester.tap(card('n9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir este registro?'), findsOneWidget);
    expect(card('n9'), findsOneWidget); // ainda não apagou

    await tester.tap(find.text('Excluir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    expect(card('n9'), findsNothing);
    expect(find.text('Registro excluído.'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(card('n9'), findsOneWidget);
  });

  testWidgets('cancelar a exclusão mantém o registro', (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    await tester.tap(card('n9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir este registro?'), findsNothing);
    expect(card('n9'), findsOneWidget);
  });

  testWidgets('Editar abre o registro da noite', (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    await tester.tap(card('n9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Dia em que acordou'), findsOneWidget);
  });

  testWidgets('mês anterior vazio mostra o estado vazio; próximo bloqueado '
      'no mês atual', (tester) async {
    await pumpHistorico(tester, nights: octoberFixture());
    IconButton next() => tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_right_rounded));
    expect(next().onPressed, isNull);

    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pumpAndSettle();
    expect(find.text('setembro de 2026'), findsOneWidget);
    expect(find.text('Nenhuma noite em setembro de 2026'), findsOneWidget);
    expect(find.text('Registrar noite'), findsOneWidget);
    expect(next().onPressed, isNotNull);

    await tester.tap(find.text('Registrar noite'));
    await tester.pumpAndSettle();
    expect(find.text('Dia em que acordou'), findsOneWidget);
  });
}
