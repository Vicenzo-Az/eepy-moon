import '../calendar.dart';
import '../entities/nap_entry.dart';
import '../entities/sleep_entry.dart';

/// Resultado do cálculo do SRI.
class SriResult {
  const SriResult({
    required this.score,
    required this.comparedPairs,
    required this.observedNights,
  });

  /// Índice de -100 a 100, ou null quando há menos pares de noites
  /// consecutivas do que o mínimo pedido (dados insuficientes).
  final double? score;

  /// Quantos pares de noites consecutivas foram comparados.
  final int comparedPairs;

  /// Quantas noites com registro entraram na janela.
  final int observedNights;

  bool get hasScore => score != null;

  /// Nota para mostrar na UI, de 0 a 100. O índice original vai de -100 a 100
  /// (0 = aleatório), mas valores negativos só aparecem com rotinas quase
  /// opostas de uma noite para outra, então a UI fixa o piso em 0.
  double? get displayScore {
    final s = score;
    return s == null ? null : s.clamp(0.0, 100.0).toDouble();
  }
}

/// Sleep Regularity Index (Phillips et al., 2017, Scientific Reports,
/// PMC5468315): a probabilidade de a pessoa estar no mesmo estado (dormindo
/// ou acordada) em dois instantes separados por 24 horas, reescalada para
/// -100..100:
///
///     SRI = -100 + 200 * (épocas iguais) / (épocas comparadas)
///
/// Como cada noite é modelada aqui:
/// - Estado "dormindo" = dentro de [início do sono, acordar). A latência conta
///   como acordado. Fora de qualquer registro, acordado.
/// - Cada noite observada cobre a janela de meio-dia a meio-dia que termina
///   no meio-dia do seu `logDate`. Compara-se a mesma posição, minuto a minuto
///   (1440 épocas), entre noites com `logDate` consecutivos.
/// - Noite sem registro não entra e não é interpolada: um buraco no calendário
///   elimina os pares que o atravessam.
/// - O estado de cada minuto vem da união de todos os sonos ativos, inclusive
///   de noites fora do intervalo pedido. Assim um sono que atravessa o
///   meio-dia é lido corretamente nas duas janelas vizinhas.
/// - Sonecas só entram se [compute] receber `includeNaps: true`.
///
/// Limitação conhecida: para quem dorme atravessando o meio-dia, a primeira
/// janela do intervalo pode subestimar o índice em alguns minutos, porque a
/// noite anterior (que não faz parte do intervalo) pode não existir. Fora
/// dessa borda o cálculo é exato.
///
/// Horários em "hora de parede" e janelas de exatamente 24h: não trata
/// mudança de horário de verão.
class SriCalculator {
  const SriCalculator._();

  static const int epochsPerDay = 1440;

  /// Pares mínimos para mostrar um índice (6 pares = 7 noites seguidas).
  static const int defaultMinPairs = 6;

  /// SRI da janela móvel dos últimos [windowDays] dias, terminando em
  /// [endDate] (inclusive). Usado na Home (14 ou 28 dias, ver Configurações).
  static SriResult rolling(
    Iterable<SleepEntry> entries, {
    required DateTime endDate,
    required int windowDays,
    Iterable<NapEntry> naps = const [],
    bool includeNaps = false,
    int minPairs = defaultMinPairs,
  }) {
    final to = dateOnly(endDate);
    final from = addCalendarDays(to, -(windowDays - 1));
    return compute(
      entries,
      from: from,
      to: to,
      naps: naps,
      includeNaps: includeNaps,
      minPairs: minPairs,
    );
  }

  /// SRI das noites com `logDate` entre [from] e [to], inclusive.
  static SriResult compute(
    Iterable<SleepEntry> entries, {
    required DateTime from,
    required DateTime to,
    Iterable<NapEntry> naps = const [],
    bool includeNaps = false,
    int minPairs = defaultMinPairs,
  }) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    final active = entries.where((e) => !e.isDeleted).toList();

    final observed = <DateTime>{};
    for (final e in active) {
      final d = e.logDate;
      if (!d.isBefore(start) && !d.isAfter(end)) observed.add(d);
    }
    final days = observed.toList()..sort();

    final intervals = <_Interval>[
      for (final e in active) _Interval(e.sleepOnset, e.wakeTime),
    ];
    if (includeNaps) {
      for (final n in naps) {
        if (!n.isDeleted) intervals.add(_Interval(n.start, n.end));
      }
    }

    final states = <DateTime, List<bool>>{
      for (final d in days) d: _paint(d, intervals),
    };

    var matches = 0;
    var pairs = 0;
    for (final d in days) {
      final next = states[addCalendarDays(d, 1)];
      if (next == null) continue;
      final current = states[d]!;
      pairs++;
      for (var i = 0; i < epochsPerDay; i++) {
        if (current[i] == next[i]) matches++;
      }
    }

    final double? score = (pairs > 0 && pairs >= minPairs)
        ? -100 + 200 * matches / (epochsPerDay * pairs)
        : null;
    return SriResult(
      score: score,
      comparedPairs: pairs,
      observedNights: days.length,
    );
  }

  /// Vetor de 1440 estados (true = dormindo) da janela da noite [logDate]:
  /// de meio-dia do dia anterior até o meio-dia de [logDate].
  static List<bool> _paint(DateTime logDate, List<_Interval> intervals) {
    final windowStart = addCalendarDays(logDate, -1, hour: 12);
    final windowEnd = windowStart.add(const Duration(minutes: epochsPerDay));
    final asleep = List<bool>.filled(epochsPerDay, false);

    for (final iv in intervals) {
      if (!iv.end.isAfter(windowStart) || !iv.start.isBefore(windowEnd)) {
        continue;
      }
      final from = iv.start.isAfter(windowStart) ? iv.start : windowStart;
      final to = iv.end.isBefore(windowEnd) ? iv.end : windowEnd;
      // Minuto k está dormindo se início <= janela + k min < fim.
      final first = _ceilMinutes(from.difference(windowStart));
      final last = _ceilMinutes(to.difference(windowStart));
      for (var k = first; k < last && k < epochsPerDay; k++) {
        asleep[k] = true;
      }
    }
    return asleep;
  }

  static int _ceilMinutes(Duration d) {
    const per = Duration.microsecondsPerMinute;
    return (d.inMicroseconds + per - 1) ~/ per;
  }
}

class _Interval {
  const _Interval(this.start, this.end);

  final DateTime start;
  final DateTime end;
}
