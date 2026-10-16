import '../../domain/calendar.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/services/sleep_analytics.dart';
import '../../domain/services/sri_calculator.dart';

/// Tudo que a Home mostra, calculado de uma vez a partir dos registros.
///
/// É uma função pura dos dados: fácil de testar sem widget algum.
class HomeSummary {
  const HomeSummary._({
    required this.today,
    required this.windowDays,
    required this.goalMinutes,
    required this.lastNight,
    required this.sri,
    required this.stats,
    required this.week,
    required this.weekAvgMinutes,
  });

  factory HomeSummary.compute({
    required Iterable<SleepEntry> nights,
    required Iterable<NapEntry> naps,
    required DateTime today,
    required int windowDays,
    required int goalMinutes,
  }) {
    final day = dateOnly(today);
    final active = nights.where((e) => !e.isDeleted).toList();

    SleepEntry? last;
    for (final e in active) {
      if (e.logDate.isAfter(day)) continue;
      if (last == null || e.logDate.isAfter(last.logDate)) last = e;
    }

    final windowStart = addCalendarDays(day, -(windowDays - 1));
    final weekStart = addCalendarDays(day, -6);
    final week = SleepAnalytics.daySeries(
      active,
      from: weekStart,
      to: day,
      naps: naps,
    );
    final weekNights =
        week.where((d) => d.sleepMinutes != null).map((d) => d.sleepMinutes!);

    return HomeSummary._(
      today: day,
      windowDays: windowDays,
      goalMinutes: goalMinutes,
      lastNight: last,
      sri: SriCalculator.rolling(
        active,
        endDate: day,
        windowDays: windowDays,
      ),
      stats: SleepAnalytics.statsFor(
        active,
        from: windowStart,
        to: day,
        goalMinutes: goalMinutes,
      ),
      week: week,
      weekAvgMinutes: weekNights.isEmpty
          ? null
          : weekNights.reduce((a, b) => a + b) / weekNights.length,
    );
  }

  final DateTime today;

  /// Janela (14 ou 28 dias) do SRI e da Eficiência, vinda das Configurações.
  final int windowDays;
  final int goalMinutes;

  /// Noite mais recente até hoje; null se nunca registrou.
  final SleepEntry? lastNight;
  final SriResult sri;

  /// Estatísticas da janela (Eficiência = média das noites da janela).
  final RangeStats stats;

  /// Sete dias terminando hoje, do mais antigo para hoje.
  final List<DaySleep> week;

  /// Média do sono nas noites registradas da semana; null sem noites.
  final double? weekAvgMinutes;

  bool get isEmpty => lastNight == null;

  /// Quantas noites ainda faltam para o SRI aparecer. 0 quando já há índice.
  ///
  /// Cada noite nova ao lado de uma sequência soma no máximo um par, então
  /// "pares que faltam" é o menor número de noites que ainda precisa registrar.
  /// Sem nenhuma noite na janela são 7 (6 pares = 7 noites seguidas).
  int get sriNightsMissing {
    if (sri.hasScore) return 0;
    if (sri.observedNights == 0) return SriCalculator.defaultMinPairs + 1;
    final missing = SriCalculator.defaultMinPairs - sri.comparedPairs;
    return missing < 1 ? 1 : missing;
  }

  /// Diferença da última noite para a meta, em minutos (positivo = acima).
  int? get lastNightVsGoal {
    final n = lastNight;
    return n == null ? null : n.totalSleepMinutes - goalMinutes;
  }
}
