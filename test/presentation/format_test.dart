import 'package:eepy_moon/presentation/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDuration', () {
    test('horas e minutos com minutos de dois dígitos', () {
      expect(formatDuration(437), '7h 17min');
      expect(formatDuration(420), '7h 00min');
      expect(formatDuration(65), '1h 05min');
    });

    test('menos de uma hora', () {
      expect(formatDuration(45), '45min');
      expect(formatDuration(0), '0min');
    });

    test('negativo vira "--"', () {
      expect(formatDuration(-1), '--');
    });
  });

  group('formatClock', () {
    test('dois dígitos', () {
      expect(formatClock(23 * 60 + 40), '23:40');
      expect(formatClock(5), '00:05');
      expect(formatClock(7 * 60 + 12), '07:12');
    });
  });

  group('dias', () {
    final today = DateTime.utc(2026, 10, 12); // segunda-feira

    test('formatDayShort', () {
      expect(formatDayShort(DateTime.utc(2026, 10, 12)), 'seg 12 out');
      expect(formatDayShort(DateTime.utc(2026, 10, 10)), 'sáb 10 out');
      expect(formatDayShort(DateTime.utc(2026, 10, 11)), 'dom 11 out');
    });

    test('formatDayLong: hoje, ontem e outros dias', () {
      expect(formatDayLong(today, today: today), 'hoje, seg 12 out');
      expect(
        formatDayLong(DateTime.utc(2026, 10, 11), today: today),
        'ontem, dom 11 out',
      );
      expect(
        formatDayLong(DateTime.utc(2026, 10, 10), today: today),
        'sáb 10 out',
      );
    });
  });

  test('formatWeekdayShort e formatPercent', () {
    expect(formatWeekdayShort(DateTime.utc(2026, 10, 12)), 'seg');
    expect(formatWeekdayShort(DateTime.utc(2026, 10, 11)), 'dom');
    expect(formatPercent(0.948152), '95%');
    expect(formatPercent(1), '100%');
  });

  test('formatMonthYear e formatDayRange', () {
    expect(formatMonthYear(DateTime.utc(2026, 10, 12)), 'outubro de 2026');
    expect(formatMonthYear(DateTime.utc(2026, 3)), 'março de 2026');
    expect(formatDayRange(DateTime.utc(2026, 10, 5), DateTime.utc(2026, 10, 11)),
        '5 – 11 out');
    expect(formatDayRange(DateTime.utc(2026, 9, 28), DateTime.utc(2026, 10, 4)),
        '28 set – 4 out');
  });
}
