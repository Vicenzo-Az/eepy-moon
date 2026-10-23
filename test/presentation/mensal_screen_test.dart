import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/presentation/mensal/mensal_screen.dart';
import 'package:eepy_moon/presentation/mensal/month_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

/// Noite de setembro (dia 9, 6h00 de sono) para comparar com outubro.
SleepEntry september9() => SleepEntry(
      id: 'set9',
      bedtime: DateTime.utc(2026, 9, 8, 23),
      solMinutes: 0,
      wakeTime: DateTime.utc(2026, 9, 9, 5),
      updatedAt: DateTime.utc(2026, 9, 1),
    );

Future<void> pumpMensal(
  WidgetTester tester, {
  List<SleepEntry> nights = const [],
  List<NapEntry> naps = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 9000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemorySleepRepository();
  for (final n in nights) {
    await repo.saveNight(n);
  }
  for (final n in naps) {
    await repo.saveNap(n);
  }
  await tester.pumpWidget(
    testApp(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(repo),
        settingsRepositoryProvider
            .overrideWithValue(InMemorySettingsRepository()),
        clockProvider.overrideWithValue(testClock),
      ],
      home: const MensalScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Centro do dia [day] (1-based) no gráfico.
Offset dayPoint(WidgetTester tester, int day) {
  final rect = tester.getRect(find.byType(MonthBarChart));
  final slot = (rect.width - MonthBarChart.leftGutter) / 31;
  return Offset(
    rect.left + MonthBarChart.leftGutter + slot * (day - 0.5),
    rect.center.dy,
  );
}

Future<void> toggleCompare(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('switch-compare')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(useTestFonts);

  testWidgets('abre no mês atual com hoje selecionado e a tabela do mês',
      (tester) async {
    await pumpMensal(tester, nights: octoberFixture());
    expect(find.text('Análises'), findsOneWidget);
    expect(find.text('Outubro 2026'), findsOneWidget); // chip do mês
    expect(find.text('9 noites'), findsOneWidget);
    expect(find.text('Comparar com outro mês'), findsOneWidget);
    expect(find.text('Horas dormidas por dia'), findsOneWidget);
    expect(find.byType(MonthBarChart), findsOneWidget);
    expect(find.textContaining('Dia 12 ·'), findsOneWidget);
    expect(find.text('sem registro'), findsOneWidget); // hoje sem noite

    // Tabela sem comparação: só o mês, sem coluna "Dif."
    expect(find.text('Média de sono'), findsOneWidget);
    expect(find.text('7h17'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
    expect(find.text('78%'), findsOneWidget); // 7 de 9 noites na meta
    expect(find.text('82'), findsOneWidget); // SRI de outubro
    expect(find.text('Dif.'), findsNothing);
  });

  testWidgets('tocar escolhe o dia e arrastar percorre os dias',
      (tester) async {
    await pumpMensal(tester, nights: octoberFixture());
    await tester.tapAt(dayPoint(tester, 9));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dia 9 ·'), findsOneWidget);
    expect(find.textContaining('sex 9 out'), findsOneWidget);

    // Movimento bem maior que o limiar de 18px que o Flutter usa para
    // distinguir arrasto de toque.
    final g = await tester.startGesture(dayPoint(tester, 9));
    await g.moveTo(dayPoint(tester, 1));
    await g.up();
    await tester.pumpAndSettle();
    expect(find.textContaining('Dia 1 ·'), findsOneWidget);
    expect(find.textContaining('qui 1 out'), findsOneWidget);
  });

  testWidgets('botões de dia andam um a um', (tester) async {
    await pumpMensal(tester, nights: octoberFixture());
    await tester.tap(find.byTooltip('Dia anterior'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dia 11 ·'), findsOneWidget);
    await tester.tap(find.byTooltip('Próximo dia'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dia 12 ·'), findsOneWidget);
  });

  testWidgets('chip abre a folha com o ano e a grade de meses', (tester) async {
    await pumpMensal(tester, nights: [...octoberFixture(), september9()]);
    await tester.tap(find.byKey(const ValueKey('chip-a')));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
    // 12 meses na grade; outubro tem 9 noites e setembro 1.
    for (var m = 1; m <= 12; m++) {
      expect(find.byKey(ValueKey('month-2026-$m')), findsOneWidget);
    }
    // Meses futuros não podem ser escolhidos; o ano seguinte também não.
    expect(
      tester.widget<InkWell>(find.byKey(const ValueKey('month-2026-11'))).onTap,
      isNull,
    );
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_right_rounded).last,
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('month-2026-9')));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsNothing); // folha fechou
    expect(find.text('Setembro 2026'), findsOneWidget); // chip atualizado
    expect(
        find.textContaining('Dia 9 ·'), findsOneWidget); // último com registro
  });

  testWidgets('com histórico de vários anos, as setas trocam o ano',
      (tester) async {
    final dec2025 = SleepEntry(
      id: 'dez25',
      bedtime: DateTime.utc(2025, 12, 9, 23),
      solMinutes: 0,
      wakeTime: DateTime.utc(2025, 12, 10, 7),
      updatedAt: DateTime.utc(2025, 12, 1),
    );
    await pumpMensal(tester, nights: [...octoberFixture(), dec2025]);
    await tester.tap(find.byKey(const ValueKey('chip-a')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ano anterior'));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);
    // não há registro antes de 2025: a seta de ano anterior trava.
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_left_rounded).last,
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('month-2025-12')));
    await tester.pumpAndSettle();
    expect(find.text('Dezembro 2025'), findsOneWidget);
    expect(find.textContaining('Dia 10 ·'), findsOneWidget);
  });

  testWidgets('comparação detalhada: colunas, diferenças e leitura do dia',
      (tester) async {
    await pumpMensal(tester, nights: [...octoberFixture(), september9()]);
    await toggleCompare(tester);

    expect(find.text('Setembro 2026'), findsOneWidget); // chip B
    expect(find.text('Dif.'), findsOneWidget);

    // Tabela: out = 7h17 / 95% / 78% / SRI 82; set = 6h00 / 100% / 0% / --
    expect(find.text('6h00'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('↑ +1h17'), findsOneWidget);
    expect(find.text('↓ −5%'), findsOneWidget);
    expect(find.text('↑ +78%'), findsOneWidget);

    // Leitura do dia 9: uma linha por mês e a diferença.
    await tester.tapAt(dayPoint(tester, 9));
    await tester.pumpAndSettle();
    expect(find.text('out · sex'), findsOneWidget);
    expect(find.text('set · qua'), findsOneWidget);
    expect(find.text('7h 17min'), findsOneWidget);
    expect(find.text('6h 00min'), findsOneWidget);
    expect(find.text('Diferença'), findsOneWidget);
    expect(find.text('↑ +1h 17min'), findsOneWidget);
  });

  testWidgets('no seletor de comparação o outro mês fica bloqueado',
      (tester) async {
    await pumpMensal(tester, nights: [...octoberFixture(), september9()]);
    await toggleCompare(tester);
    await tester.tap(find.byKey(const ValueKey('chip-b')));
    await tester.pumpAndSettle();
    // Outubro (mês principal) fica bloqueado; setembro (o próprio) não.
    expect(
      tester.widget<InkWell>(find.byKey(const ValueKey('month-2026-10'))).onTap,
      isNull,
    );
    expect(
      tester.widget<InkWell>(find.byKey(const ValueKey('month-2026-9'))).onTap,
      isNotNull,
    );
  });

  testWidgets('interruptor de sonecas mostra/oculta a soneca na leitura',
      (tester) async {
    await pumpMensal(
      tester,
      nights: octoberFixture(),
      naps: [nap(9, '14:00', '14:30')],
    );
    await tester.tapAt(dayPoint(tester, 9));
    await tester.pumpAndSettle();
    expect(find.text('+30m de soneca'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('switch-naps')));
    await tester.pumpAndSettle();
    expect(find.text('+30m de soneca'), findsNothing);
  });
}
