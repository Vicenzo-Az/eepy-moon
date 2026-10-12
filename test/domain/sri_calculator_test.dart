import 'package:flutter_test/flutter_test.dart';
import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/services/sri_calculator.dart';

import '../support/fixtures.dart';

// Valores esperados: derivados à mão e conferidos por tools/sri_reference.py,
// uma implementação independente (conjuntos de minutos absolutos).

SriResult sri(
  Iterable<SleepEntry> entries, {
  required int from,
  required int to,
  Iterable<NapEntry> naps = const [],
  bool includeNaps = false,
  int minPairs = 1,
}) =>
    SriCalculator.compute(
      entries,
      from: DateTime.utc(2026, 10, from),
      to: DateTime.utc(2026, 10, to),
      naps: naps,
      includeNaps: includeNaps,
      minPairs: minPairs,
    );

void expectSri(
  SriResult r,
  double? score, {
  required int pairs,
  required int nights,
}) {
  if (score == null) {
    expect(r.score, isNull);
  } else {
    expect(r.score, closeTo(score, 1e-9));
  }
  expect(r.comparedPairs, pairs);
  expect(r.observedNights, nights);
}

void main() {
  group('SriCalculator.compute', () {
    test('noites idênticas: 100', () {
      expectSri(
        sri(sameNights(1.to(7)), from: 1, to: 7),
        100,
        pairs: 6,
        nights: 7,
      );
    });

    test('noites sem nenhuma sobreposição: -100 + 200/3', () {
      final r = sri(
        [night(1, '20:00', '04:00'), night(2, '04:00', '12:00')],
        from: 1,
        to: 2,
      );
      expectSri(r, -100 + 200 / 3, pairs: 1, nights: 2);
    });

    test('sobreposição parcial de 2h: 0', () {
      final r = sri(
        [night(1, '22:00', '06:00'), night(2, '04:00', '12:00')],
        from: 1,
        to: 2,
      );
      expectSri(r, 0, pairs: 1, nights: 2);
    });

    test('deriva de 1h por noite: iguais em 22h de 24h', () {
      final entries = [
        for (var k = 0; k < 7; k++)
          night(k + 1, '${(20 + k) % 24}:00'.padLeft(5, '0'),
              '${4 + k}:00'.padLeft(5, '0')),
      ];
      expectSri(
        sri(entries, from: 1, to: 7),
        -100 + 200 * 22 / 24,
        pairs: 6,
        nights: 7,
      );
    });

    test('buraco no calendário elimina o par que o atravessa', () {
      final entries = [...sameNights([1, 2]), night(4, '04:00', '12:00')];
      expectSri(sri(entries, from: 1, to: 7), 100, pairs: 1, nights: 3);
    });

    test('três noites idênticas: 2 pares', () {
      expectSri(
        sri(sameNights(1.to(3)), from: 1, to: 7),
        100,
        pairs: 2,
        nights: 3,
      );
    });

    test('só noites dentro do intervalo contam, mas o sono vizinho é lido', () {
      expectSri(
        sri(sameNights(1.to(10)), from: 3, to: 7),
        100,
        pairs: 4,
        nights: 5,
      );
    });

    test('noite apagada some, com o sono dela', () {
      final entries = [
        night(1, '22:00', '06:00'),
        night(2, '22:00', '06:00', isDeleted: true),
        night(3, '22:00', '06:00'),
      ];
      expectSri(sri(entries, from: 1, to: 7), null, pairs: 0, nights: 2);
    });

    test('sono que cruza o meio-dia, no interior do intervalo: 100', () {
      final entries = [for (var d = 1; d <= 7; d++) night(d, '04:00', '13:00')];
      expectSri(sri(entries, from: 3, to: 7), 100, pairs: 4, nights: 5);
    });
  });

  group('SriCalculator: sonecas', () {
    final naps = [nap(2, '14:00', '15:00')];
    final four = sameNights(1.to(4));

    test('ignoradas por padrão', () {
      expectSri(
        sri(four, from: 1, to: 4, naps: naps),
        100,
        pairs: 3,
        nights: 4,
      );
    });

    test('com includeNaps, 60 min de diferença em 2 dos 3 pares', () {
      expectSri(
        sri(four, from: 1, to: 4, naps: naps, includeNaps: true),
        -100 + 200 * (3 * 1440 - 120) / (3 * 1440),
        pairs: 3,
        nights: 4,
      );
    });

    test('soneca apagada não conta', () {
      final deleted = [naps.first.withDeleted(true, DateTime.utc(2026, 10, 5))];
      expectSri(
        sri(four, from: 1, to: 4, naps: deleted, includeNaps: true),
        100,
        pairs: 3,
        nights: 4,
      );
    });
  });

  group('SriCalculator: mínimo de pares', () {
    test('abaixo do mínimo não há índice, mas os contadores aparecem', () {
      final r = sri(sameNights(1.to(5)), from: 1, to: 5, minPairs: 6);
      expect(r.score, isNull);
      expect(r.hasScore, isFalse);
      expect(r.displayScore, isNull);
      expect(r.comparedPairs, 4);
      expect(r.observedNights, 5);
    });

    test('padrão exige 6 pares (7 noites seguidas)', () {
      final six = SriCalculator.compute(
        sameNights(1.to(6)),
        from: DateTime.utc(2026, 10, 1),
        to: DateTime.utc(2026, 10, 6),
      );
      expect(six.hasScore, isFalse);

      final seven = SriCalculator.compute(
        sameNights(1.to(7)),
        from: DateTime.utc(2026, 10, 1),
        to: DateTime.utc(2026, 10, 7),
      );
      expect(seven.hasScore, isTrue);
    });

    test('sem registros', () {
      final r = sri(const [], from: 1, to: 7);
      expectSri(r, null, pairs: 0, nights: 0);
    });
  });

  group('SriCalculator.rolling', () {
    final fourteen = sameNights(1.to(14));

    test('7 dias terminando no dia 14: 6 pares', () {
      final r = SriCalculator.rolling(
        fourteen,
        endDate: DateTime.utc(2026, 10, 14),
        windowDays: 7,
      );
      expectSri(r, 100, pairs: 6, nights: 7);
    });

    test('7 dias terminando no dia 17: só 4 noites na janela, sem índice', () {
      final r = SriCalculator.rolling(
        fourteen,
        endDate: DateTime.utc(2026, 10, 17),
        windowDays: 7,
        minPairs: 1,
      );
      expectSri(r, 100, pairs: 3, nights: 4);

      final padrao = SriCalculator.rolling(
        fourteen,
        endDate: DateTime.utc(2026, 10, 17),
        windowDays: 7,
      );
      expect(padrao.hasScore, isFalse);
    });
  });

  group('SriCalculator: fixture de outubro', () {
    test('dias 1 a 9', () {
      expectSri(
        sri(octoberFixture(), from: 1, to: 9),
        82.0833333333,
        pairs: 8,
        nights: 9,
      );
    });

    test('dias 5 a 9', () {
      expectSri(
        sri(octoberFixture(), from: 5, to: 9),
        85.6944444444,
        pairs: 4,
        nights: 5,
      );
    });
  });

  group('SriResult.displayScore', () {
    test('piso em 0, teto em 100', () {
      expect(
        const SriResult(score: -33.3, comparedPairs: 6, observedNights: 7)
            .displayScore,
        0,
      );
      expect(
        const SriResult(score: 82.5, comparedPairs: 6, observedNights: 7)
            .displayScore,
        82.5,
      );
    });
  });
}

extension on int {
  /// 1.to(3) -> [1, 2, 3]
  List<int> to(int end) => [for (var i = this; i <= end; i++) i];
}
