import '../../domain/calendar.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/services/sleep_analytics.dart';

/// Noites de uma semana (segunda a domingo) dentro do mês mostrado.
class WeekGroup {
  const WeekGroup({
    required this.start,
    required this.end,
    required this.entries,
    required this.avgSleepMinutes,
  });

  /// Segunda e domingo da semana (podem cair fora do mês).
  final DateTime start;
  final DateTime end;

  /// Da noite mais recente para a mais antiga.
  final List<SleepEntry> entries;
  final double avgSleepMinutes;
}

/// O que a tela de Histórico mostra para um mês: resumo e semanas.
class MonthHistory {
  const MonthHistory._({
    required this.month,
    required this.stats,
    required this.weeks,
    required this.napMinutesByDate,
  });

  factory MonthHistory.compute({
    required Iterable<SleepEntry> nights,
    required Iterable<NapEntry> naps,
    required DateTime month,
    required int goalMinutes,
  }) {
    final first = month.isUtc
        ? DateTime.utc(month.year, month.month)
        : DateTime(month.year, month.month);
    final last = addCalendarDays(
      month.isUtc
          ? DateTime.utc(month.year, month.month + 1)
          : DateTime(month.year, month.month + 1),
      -1,
    );

    final inMonth = nights
        .where((e) =>
            !e.isDeleted &&
            !e.logDate.isBefore(first) &&
            !e.logDate.isAfter(last))
        .toList()
      ..sort((a, b) => b.logDate.compareTo(a.logDate));

    final byWeek = <DateTime, List<SleepEntry>>{};
    for (final e in inMonth) {
      final monday = addCalendarDays(e.logDate, -(e.logDate.weekday - 1));
      byWeek.putIfAbsent(monday, () => []).add(e);
    }
    final weeks = [
      for (final k in byWeek.keys.toList()..sort((a, b) => b.compareTo(a)))
        WeekGroup(
          start: k,
          end: addCalendarDays(k, 6),
          entries: byWeek[k]!,
          avgSleepMinutes: byWeek[k]!
                  .map((e) => e.totalSleepMinutes)
                  .reduce((a, b) => a + b) /
              byWeek[k]!.length,
        ),
    ];

    final napMinutes = <DateTime, int>{};
    for (final n in naps) {
      if (n.isDeleted) continue;
      napMinutes[n.logDate] = (napMinutes[n.logDate] ?? 0) + n.durationMinutes;
    }

    return MonthHistory._(
      month: first,
      stats: SleepAnalytics.statsFor(
        inMonth,
        from: first,
        to: last,
        goalMinutes: goalMinutes,
      ),
      weeks: weeks,
      napMinutesByDate: napMinutes,
    );
  }

  /// Primeiro dia do mês.
  final DateTime month;
  final RangeStats stats;
  final List<WeekGroup> weeks;

  /// Soma das sonecas por dia (informativa; não entra no sono da noite).
  final Map<DateTime, int> napMinutesByDate;

  bool get isEmpty => stats.nights == 0;
}
