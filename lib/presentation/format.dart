import '../domain/calendar.dart';

/// Duração no estilo do app: "7h 17min", "7h 00min", "45min". Negativo vira "--".
String formatDuration(int minutes) {
  if (minutes < 0) return '--';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  return '${h}h ${m.toString().padLeft(2, '0')}min';
}

/// Minutos desde a meia-noite como "23:40".
String formatClock(int minuteOfDay) {
  final h = (minuteOfDay ~/ 60) % 24;
  final m = minuteOfDay % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

const List<String> _weekdays = ['dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sáb'];

const List<String> _months = [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
  'jul', 'ago', 'set', 'out', 'nov', 'dez', //
];

/// "seg 12 out".
String formatDayShort(DateTime d) =>
    '${_weekdays[d.weekday % 7]} ${d.day} ${_months[d.month - 1]}';

/// "hoje, seg 12 out" / "ontem, dom 11 out" / "sáb 10 out".
String formatDayLong(DateTime d, {required DateTime today}) {
  final day = dateOnly(d);
  final t = dateOnly(today);
  final diff = t.difference(day).inDays;
  final base = formatDayShort(day);
  if (diff == 0) return 'hoje, $base';
  if (diff == 1) return 'ontem, $base';
  return base;
}

/// "seg", "ter"… (abreviação do dia da semana).
String formatWeekdayShort(DateTime d) => _weekdays[d.weekday % 7];

/// Fração de 0 a 1 como "95%".
String formatPercent(double fraction) => '${(fraction * 100).round()}%';

const List<String> _monthsLong = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro', //
];

/// "outubro de 2026".
String formatMonthYear(DateTime d) => '${_monthsLong[d.month - 1]} de ${d.year}';

/// "6 – 12 out" (ou "28 set – 4 out" quando cruza o mês).
String formatDayRange(DateTime a, DateTime b) {
  if (a.month == b.month) return '${a.day} – ${b.day} ${_months[b.month - 1]}';
  return '${a.day} ${_months[a.month - 1]} – ${b.day} ${_months[b.month - 1]}';
}

/// "outubro".
String formatMonthName(DateTime d) => _monthsLong[d.month - 1];

/// Diferença de duração com sinal: "+17min", "−1h 05min", "±0min".
String formatDelta(int minutes) {
  if (minutes == 0) return '±0min';
  final sign = minutes > 0 ? '+' : '−';
  return '$sign${formatDuration(minutes.abs())}';
}

/// Duração compacta para tabelas: "7h17", "45min".
String formatDurationCompact(int minutes) {
  if (minutes < 0) return '--';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  return '${h}h${m.toString().padLeft(2, '0')}';
}

/// "out" ou, com [withYear], "out/26".
String formatMonthShort(DateTime d, {bool withYear = false}) {
  final base = _months[d.month - 1];
  return withYear ? '$base/${(d.year % 100).toString().padLeft(2, '0')}' : base;
}
