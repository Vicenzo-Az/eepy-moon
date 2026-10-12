import '../calendar.dart';
import '../entities/nap_entry.dart';
import '../entities/sleep_entry.dart';

/// Estatísticas de um intervalo de dias (mês, ou janela móvel).
///
/// Considera só as noites registradas: dia sem registro não vira zero.
class RangeStats {
  const RangeStats({
    required this.nights,
    required this.avgSleepMinutes,
    required this.avgEfficiency,
    required this.nightsAtGoalFraction,
  });

  /// Noites com registro no intervalo.
  final int nights;

  /// Média do tempo total de sono, em minutos (null sem noites).
  final double? avgSleepMinutes;

  /// Média da eficiência por noite, de 0 a 1 (null sem noites).
  final double? avgEfficiency;

  /// Fração das noites que atingiram a meta, de 0 a 1 (null sem noites).
  final double? nightsAtGoalFraction;
}

/// Um dia no gráfico: a noite que terminou nele e as sonecas que começaram
/// nele.
class DaySleep {
  const DaySleep({
    required this.date,
    required this.sleepMinutes,
    this.napMinutes = 0,
  });

  final DateTime date;

  /// Sono da noite que terminou neste dia; null = sem registro.
  final int? sleepMinutes;

  /// Soma das sonecas do dia. Fica separada: não entra em [sleepMinutes].
  final int napMinutes;
}

/// Métricas calculadas sobre os registros. Pressuposto: a camada de dados
/// garante no máximo uma noite ativa por `logDate`.
class SleepAnalytics {
  const SleepAnalytics._();

  /// Estatísticas das noites com `logDate` entre [from] e [to], inclusive.
  /// [goalMinutes] é a meta por noite (Configurações).
  static RangeStats statsFor(
    Iterable<SleepEntry> entries, {
    required DateTime from,
    required DateTime to,
    required int goalMinutes,
  }) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    final inRange = entries.where((e) {
      if (e.isDeleted) return false;
      final d = e.logDate;
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();

    if (inRange.isEmpty) {
      return const RangeStats(
        nights: 0,
        avgSleepMinutes: null,
        avgEfficiency: null,
        nightsAtGoalFraction: null,
      );
    }

    var totalSleep = 0;
    var totalEfficiency = 0.0;
    var atGoal = 0;
    for (final e in inRange) {
      totalSleep += e.totalSleepMinutes;
      totalEfficiency += e.efficiency;
      if (e.totalSleepMinutes >= goalMinutes) atGoal++;
    }
    final n = inRange.length;
    return RangeStats(
      nights: n,
      avgSleepMinutes: totalSleep / n,
      avgEfficiency: totalEfficiency / n,
      nightsAtGoalFraction: atGoal / n,
    );
  }

  /// Um [DaySleep] por dia de [from] até [to], inclusive, para o gráfico.
  static List<DaySleep> daySeries(
    Iterable<SleepEntry> entries, {
    required DateTime from,
    required DateTime to,
    Iterable<NapEntry> naps = const [],
  }) {
    final start = dateOnly(from);
    final end = dateOnly(to);

    final nightByDate = <DateTime, SleepEntry>{};
    for (final e in entries) {
      if (e.isDeleted) continue;
      assert(
        !nightByDate.containsKey(e.logDate),
        'Duas noites ativas no mesmo dia: ${e.logDate}',
      );
      nightByDate[e.logDate] = e;
    }

    final napMinutesByDate = <DateTime, int>{};
    for (final n in naps) {
      if (n.isDeleted) continue;
      napMinutesByDate[n.logDate] =
          (napMinutesByDate[n.logDate] ?? 0) + n.durationMinutes;
    }

    final series = <DaySleep>[];
    for (var d = start; !d.isAfter(end); d = addCalendarDays(d, 1)) {
      series.add(
        DaySleep(
          date: d,
          sleepMinutes: nightByDate[d]?.totalSleepMinutes,
          napMinutes: napMinutesByDate[d] ?? 0,
        ),
      );
    }
    return series;
  }
}
