import 'package:flutter_test/flutter_test.dart';
import 'package:eepy_moon/domain/services/sleep_analytics.dart';

import '../support/fixtures.dart';

DateTime d(int day) => DateTime.utc(2026, 10, day);

void main() {
  group('SleepAnalytics.statsFor (fixture de outubro, meta 7h)', () {
    // TST por noite (dias 1..9): 465, 395, 485, 460, 455, 435, 445, 355, 437.
    test('dias 1 a 9', () {
      final s = SleepAnalytics.statsFor(
        octoberFixture(),
        from: d(1),
        to: d(9),
        goalMinutes: 420,
      );
      expect(s.nights, 9);
      expect(s.avgSleepMinutes, closeTo(3932 / 9, 1e-9)); // 436,89
      expect(s.avgEfficiency, closeTo(0.948152, 1e-6));
      expect(s.nightsAtGoalFraction, closeTo(7 / 9, 1e-9));
    });

    test('dias 5 a 9', () {
      final s = SleepAnalytics.statsFor(
        octoberFixture(),
        from: d(5),
        to: d(9),
        goalMinutes: 420,
      );
      expect(s.nights, 5);
      expect(s.avgSleepMinutes, closeTo(425.4, 1e-9));
      expect(s.avgEfficiency, closeTo(0.953543, 1e-6));
      expect(s.nightsAtGoalFraction, closeTo(0.8, 1e-9));
    });

    test('a meta é inclusiva: 437 min atinge 437', () {
      final s = SleepAnalytics.statsFor(
        [night(9, '23:40', '07:12', sol: 15)],
        from: d(9),
        to: d(9),
        goalMinutes: 437,
      );
      expect(s.nightsAtGoalFraction, 1.0);
    });
  });

  group('SleepAnalytics.statsFor: bordas', () {
    test('sem noites no intervalo: tudo null, sem divisão por zero', () {
      final s = SleepAnalytics.statsFor(
        octoberFixture(),
        from: d(20),
        to: d(25),
        goalMinutes: 420,
      );
      expect(s.nights, 0);
      expect(s.avgSleepMinutes, isNull);
      expect(s.avgEfficiency, isNull);
      expect(s.nightsAtGoalFraction, isNull);
    });

    test('noite apagada não entra', () {
      final s = SleepAnalytics.statsFor(
        [
          night(1, '22:00', '06:00'),
          night(2, '22:00', '06:00', isDeleted: true),
        ],
        from: d(1),
        to: d(2),
        goalMinutes: 420,
      );
      expect(s.nights, 1);
    });

    test('dia sem registro não vira zero na média', () {
      final s = SleepAnalytics.statsFor(
        [night(1, '22:00', '06:00'), night(5, '22:00', '06:00')],
        from: d(1),
        to: d(5),
        goalMinutes: 420,
      );
      expect(s.nights, 2);
      expect(s.avgSleepMinutes, 480);
    });

    test('limites do intervalo são inclusivos', () {
      final s = SleepAnalytics.statsFor(
        sameNights(1.to(10)),
        from: d(3),
        to: d(7),
        goalMinutes: 420,
      );
      expect(s.nights, 5);
    });
  });

  group('SleepAnalytics.daySeries', () {
    test('um item por dia, null onde não há registro', () {
      final series = SleepAnalytics.daySeries(
        [night(2, '22:00', '06:00'), night(4, '23:00', '06:00')],
        from: d(1),
        to: d(5),
      );
      expect(series.length, 5);
      expect(series.map((e) => e.date), [d(1), d(2), d(3), d(4), d(5)]);
      expect(series.map((e) => e.sleepMinutes), [null, 480, null, 420, null]);
      expect(series.every((e) => e.napMinutes == 0), isTrue);
    });

    test('sonecas somam por dia e não entram no sono da noite', () {
      final series = SleepAnalytics.daySeries(
        [night(2, '22:00', '06:00')],
        from: d(1),
        to: d(3),
        naps: [
          nap(2, '14:00', '14:30', id: 'a'),
          nap(2, '17:00', '17:20', id: 'b'),
          nap(3, '15:00', '16:00', id: 'c'),
        ],
      );
      expect(series[1].sleepMinutes, 480);
      expect(series[1].napMinutes, 50);
      expect(series[2].sleepMinutes, isNull);
      expect(series[2].napMinutes, 60);
    });

    test('soneca apagada é ignorada', () {
      final n = nap(2, '14:00', '14:30').withDeleted(true, d(3));
      final series = SleepAnalytics.daySeries(
        const [],
        from: d(2),
        to: d(2),
        naps: [n],
      );
      expect(series.single.napMinutes, 0);
    });

    test('intervalo de um dia só', () {
      final series = SleepAnalytics.daySeries(
        [night(9, '23:40', '07:12', sol: 15)],
        from: d(9),
        to: d(9),
      );
      expect(series.single.sleepMinutes, 437);
    });
  });
}

extension on int {
  List<int> to(int end) => [for (var i = this; i <= end; i++) i];
}
