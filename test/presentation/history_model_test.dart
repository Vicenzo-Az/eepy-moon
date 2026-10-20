import 'package:eepy_moon/presentation/historico/history_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

MonthHistory october({List<dynamic> extra = const [], List<dynamic> naps = const []}) =>
    MonthHistory.compute(
      nights: [...octoberFixture(), ...extra.cast()],
      naps: naps.cast(),
      month: DateTime.utc(2026, 10),
      goalMinutes: 420,
    );

void main() {
  test('resumo do mês bate com a referência independente', () {
    final h = october();
    expect(h.isEmpty, isFalse);
    expect(h.stats.nights, 9);
    expect(h.stats.avgSleepMinutes, closeTo(436.89, 0.01));
    expect(h.stats.avgEfficiency, closeTo(0.948152, 1e-6));
    expect(h.stats.nightsAtGoalFraction! * 9, closeTo(7, 1e-9));
  });

  test('semanas de segunda a domingo, da mais recente para a mais antiga', () {
    final h = october();
    expect(h.weeks, hasLength(2));
    // 1º de outubro de 2026 é quinta: dias 1–4 são da semana de 28 set.
    expect(h.weeks[0].start, DateTime.utc(2026, 10, 5));
    expect(h.weeks[0].end, DateTime.utc(2026, 10, 11));
    expect(h.weeks[0].entries.map((e) => e.logDate.day), [9, 8, 7, 6, 5]);
    expect(h.weeks[1].start, DateTime.utc(2026, 9, 28));
    expect(h.weeks[1].entries.map((e) => e.logDate.day), [4, 3, 2, 1]);
  });

  test('média da semana é só das noites daquela semana', () {
    final h = october();
    final w = h.weeks[0];
    final expected =
        w.entries.map((e) => e.totalSleepMinutes).reduce((a, b) => a + b) / 5;
    expect(w.avgSleepMinutes, closeTo(expected, 1e-9));
  });

  test('mês sem noites é vazio; noites de outro mês e apagadas ficam fora', () {
    final h = MonthHistory.compute(
      nights: [...octoberFixture(), night(10, '23:00', '07:00', isDeleted: true)],
      naps: const [],
      month: DateTime.utc(2026, 9),
      goalMinutes: 420,
    );
    expect(h.isEmpty, isTrue);
    expect(h.weeks, isEmpty);
    expect(october(extra: [night(10, '23:00', '07:00', isDeleted: true, id: 'x')])
        .stats.nights, 9);
  });

  test('sonecas somam por dia, sem entrar no sono da noite', () {
    final h = october(naps: [nap(5, '14:00', '14:30'), nap(5, '16:00', '16:20')]);
    expect(h.napMinutesByDate[DateTime.utc(2026, 10, 5)], 50);
    expect(h.stats.nights, 9);
  });
}
