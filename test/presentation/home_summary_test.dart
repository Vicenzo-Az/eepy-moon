import 'package:eepy_moon/presentation/home/home_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

HomeSummary summary(
  List<dynamic> nights, {
  int today = 12,
  int window = 14,
  int goal = 420,
  List<dynamic> naps = const [],
}) =>
    HomeSummary.compute(
      nights: nights.cast(),
      naps: naps.cast(),
      today: DateTime.utc(2026, 10, today),
      windowDays: window,
      goalMinutes: goal,
    );

void main() {
  test('sem noites: vazio, sem SRI e sem médias', () {
    final s = summary([]);
    expect(s.isEmpty, isTrue);
    expect(s.lastNight, isNull);
    expect(s.stats.avgEfficiency, isNull);
    expect(s.sri.hasScore, isFalse);
    expect(s.sriNightsMissing, 7);
    expect(s.weekAvgMinutes, isNull);
    expect(s.week, hasLength(7));
    expect(s.week.every((d) => d.sleepMinutes == null), isTrue);
  });

  test('outubro: valores batem com a referência independente', () {
    final s = summary(octoberFixture());
    expect(s.lastNight!.id, 'n9');
    expect(s.sri.displayScore, closeTo(82.0833, 0.001));
    expect(s.sriNightsMissing, 0);
    expect(s.stats.nights, 9);
    expect(s.stats.avgEfficiency, closeTo(0.948152, 1e-6));
    expect(s.lastNightVsGoal, 437 - 420);
  });

  test('semana tem 7 dias terminando hoje, dia sem registro fica nulo', () {
    final s = summary(octoberFixture()); // hoje = 12; noites até o dia 9
    expect(s.week.first.date, DateTime.utc(2026, 10, 6));
    expect(s.week.last.date, DateTime.utc(2026, 10, 12));
    expect(s.week.map((d) => d.sleepMinutes != null).toList(),
        [true, true, true, true, false, false, false]);
    // média só das noites registradas (dias 6..9), nunca contando zero
    final expected = (octoberFixture()
                .where((e) => e.logDate.day >= 6)
                .map((e) => e.totalSleepMinutes)
                .reduce((a, b) => a + b)) /
        4;
    expect(s.weekAvgMinutes, closeTo(expected, 1e-9));
  });

  test('poucas noites: SRI some e diz quantas faltam', () {
    final s = summary([night(7, '23:00', '07:00'), night(8, '23:00', '07:00'),
        night(9, '23:00', '07:00')]);
    expect(s.sri.hasScore, isFalse);
    expect(s.sri.comparedPairs, 2);
    expect(s.sriNightsMissing, 4);
  });

  test('a janela das Configurações limita SRI e Eficiência', () {
    // Hoje = 20 e janela 14 → começa no dia 7: só as noites 7, 8 e 9 entram.
    final s = summary(octoberFixture(), today: 20);
    expect(s.stats.nights, 3);
    expect(s.sri.hasScore, isFalse);
    // Janela de 28 dias traz as nove.
    expect(summary(octoberFixture(), today: 20, window: 28).stats.nights, 9);
  });

  test('noite apagada e noite futura não viram "última noite"', () {
    final s = summary([
      night(9, '23:00', '07:00'),
      night(11, '23:00', '07:00', isDeleted: true),
      night(14, '23:00', '07:00'), // depois de hoje (12)
    ]);
    expect(s.lastNight!.id, 'n9');
  });

  test('sonecas entram na série da semana, separadas da noite', () {
    final s = summary(
      [night(10, '23:00', '07:00')],
      naps: [nap(10, '14:00', '14:30')],
    );
    final d = s.week.firstWhere((d) => d.date.day == 10);
    expect(d.sleepMinutes, 480);
    expect(d.napMinutes, 30);
  });
}
