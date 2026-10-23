import 'package:eepy_moon/presentation/format.dart';
import 'package:eepy_moon/presentation/mensal/month_chart_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

MonthChartData data(DateTime month, {List<dynamic> naps = const []}) =>
    MonthChartData.compute(
      nights: octoberFixture(),
      naps: naps.cast(),
      month: month,
      goalMinutes: 420,
    );

void main() {
  test('um DaySleep por dia do mês, com lacunas como nulo', () {
    final d = data(DateTime.utc(2026, 10, 15));
    expect(d.month, DateTime.utc(2026, 10));
    expect(d.length, 31);
    expect(d.days[8].sleepMinutes, 437); // dia 9
    expect(d.days[9].sleepMinutes, isNull); // dia 10, sem registro
    expect(d.lastRecordedIndex, 8);
    expect(d.stats.nights, 9);
  });

  test('meses com 30 dias e fevereiro', () {
    expect(data(DateTime.utc(2026, 9)).length, 30);
    expect(data(DateTime.utc(2026, 2)).length, 28);
    expect(data(DateTime.utc(2028, 2)).length, 29);
  });

  test('mês de outro ano/sem noites: tudo nulo e sem estatísticas', () {
    final d = data(DateTime.utc(2026, 9));
    expect(d.stats.nights, 0);
    expect(d.lastRecordedIndex, isNull);
    expect(d.days.every((x) => x.sleepMinutes == null), isTrue);
  });

  test('dia padrão: hoje no mês atual; senão último com registro; senão 1', () {
    final today = DateTime.utc(2026, 10, 12);
    expect(data(DateTime.utc(2026, 10)).defaultSelectedIndex(today), 11);
    expect(data(DateTime.utc(2026, 10)).defaultSelectedIndex(DateTime.utc(2026, 11, 3)), 8);
    expect(data(DateTime.utc(2026, 9)).defaultSelectedIndex(today), 0);
  });

  test('sonecas entram por dia sem alterar a noite', () {
    final d = data(DateTime.utc(2026, 10), naps: [nap(5, '14:00', '14:30')]);
    expect(d.days[4].napMinutes, 30);
    expect(d.days[4].sleepMinutes, isNotNull);
  });

  test('formatDelta e formatMonthName', () {
    expect(formatDelta(17), '+17min');
    expect(formatDelta(-65), '−1h 05min');
    expect(formatDelta(0), '±0min');
    expect(formatMonthName(DateTime.utc(2026, 10)), 'outubro');
  });

  test('resumo do mês (valores arredondados como são exibidos)', () {
    final s = data(DateTime.utc(2026, 10)).summary;
    expect(s.avgMinutes, 437);
    expect(s.efficiencyPct, 95);
    expect(s.goalPct, 78); // 7 de 9 noites
    expect(s.sri, 82);
  });

  test('mês sem noites: resumo todo nulo', () {
    final s = data(DateTime.utc(2026, 9)).summary;
    expect(s.avgMinutes, isNull);
    expect(s.efficiencyPct, isNull);
    expect(s.goalPct, isNull);
    expect(s.sri, isNull);
  });

  test('SRI do mês some com menos de 7 noites seguidas', () {
    final d = MonthChartData.compute(
      nights: [night(1, '23:00', '07:00'), night(2, '23:00', '07:00')],
      naps: const [],
      month: DateTime.utc(2026, 10),
      goalMinutes: 420,
    );
    expect(d.summary.sri, isNull);
    expect(d.summary.avgMinutes, 480);
  });

  test('diffOf: nulo se faltar um lado', () {
    expect(diffOf(10, 4), 6);
    expect(diffOf(4, 10), -6);
    expect(diffOf(null, 4), isNull);
    expect(diffOf(4, null), isNull);
  });

  test('formatDurationCompact e formatMonthShort', () {
    expect(formatDurationCompact(437), '7h17');
    expect(formatDurationCompact(360), '6h00');
    expect(formatDurationCompact(45), '45min');
    expect(formatMonthShort(DateTime.utc(2026, 10)), 'out');
    expect(formatMonthShort(DateTime.utc(2026, 10), withYear: true), 'out/26');
  });
}
