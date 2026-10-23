import '../../domain/calendar.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/services/sleep_analytics.dart';
import '../../domain/services/sri_calculator.dart';

/// Dados de um mês para o gráfico mensal: um [DaySleep] por dia do mês.
class MonthChartData {
  const MonthChartData._({
    required this.month,
    required this.days,
    required this.stats,
    required this.summary,
  });

  factory MonthChartData.compute({
    required Iterable<SleepEntry> nights,
    required Iterable<NapEntry> naps,
    required DateTime month,
    required int goalMinutes,
  }) {
    final first = DateTime.utc(month.year, month.month);
    final last = addCalendarDays(DateTime.utc(month.year, month.month + 1), -1);
    final stats = SleepAnalytics.statsFor(
      nights,
      from: first,
      to: last,
      goalMinutes: goalMinutes,
    );
    final sri = SriCalculator.compute(nights, from: first, to: last);
    return MonthChartData._(
      month: first,
      days: SleepAnalytics.daySeries(nights, from: first, to: last, naps: naps),
      stats: stats,
      summary: MonthSummary(
        avgMinutes: stats.avgSleepMinutes?.round(),
        efficiencyPct: stats.avgEfficiency == null
            ? null
            : (stats.avgEfficiency! * 100).round(),
        goalPct: stats.nightsAtGoalFraction == null
            ? null
            : (stats.nightsAtGoalFraction! * 100).round(),
        sri: sri.displayScore?.round(),
      ),
    );
  }

  /// Primeiro dia do mês.
  final DateTime month;
  final List<DaySleep> days;
  final RangeStats stats;

  /// Números da tabela de comparação (já arredondados, como são exibidos).
  final MonthSummary summary;

  int get length => days.length;

  /// Índice (0-based) do último dia com noite registrada; null se não há.
  int? get lastRecordedIndex {
    for (var i = days.length - 1; i >= 0; i--) {
      if (days[i].sleepMinutes != null) return i;
    }
    return null;
  }

  /// Dia a selecionar ao abrir o mês: [today] se cair neste mês; senão o
  /// último dia com registro; senão o dia 1.
  int defaultSelectedIndex(DateTime today) {
    if (today.year == month.year && today.month == month.month) {
      return today.day - 1;
    }
    return lastRecordedIndex ?? 0;
  }
}

/// Os quatro números da tabela de comparação de um mês, já arredondados:
/// a diferença entre dois meses é feita sobre o que o usuário lê.
class MonthSummary {
  const MonthSummary({
    required this.avgMinutes,
    required this.efficiencyPct,
    required this.goalPct,
    required this.sri,
  });

  /// Média de sono por noite, em minutos.
  final int? avgMinutes;

  /// Eficiência média, em %.
  final int? efficiencyPct;

  /// Noites que atingiram a meta, em % das noites registradas.
  final int? goalPct;

  /// SRI de 0 a 100; null sem 7 noites seguidas no mês.
  final int? sri;
}

/// `a - b`, ou null se um dos lados não existe.
int? diffOf(int? a, int? b) => (a == null || b == null) ? null : a - b;
