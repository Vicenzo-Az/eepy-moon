import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';

// Tudo em UTC para os testes não dependerem do fuso da máquina.
final DateTime _stamp = DateTime.utc(2026, 10, 1);

int _minutes(String hm) {
  final parts = hm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// Noite que termina no dia [wakeDay] de outubro de 2026.
///
/// [bed] e [wake] no formato "HH:MM". Se o horário de deitar for maior que o
/// de acordar, a pessoa deitou na véspera; senão, deitou no mesmo dia (por
/// exemplo, deitar 00:30 e acordar 07:05).
SleepEntry night(
  int wakeDay,
  String bed,
  String wake, {
  int sol = 0,
  int? quality,
  String? id,
  List<String> tags = const [],
  bool isDeleted = false,
}) {
  final bedMinutes = _minutes(bed);
  final wakeMinutes = _minutes(wake);
  final wakeDate = DateTime.utc(2026, 10, wakeDay);
  final bedDate =
      bedMinutes > wakeMinutes ? DateTime.utc(2026, 10, wakeDay - 1) : wakeDate;
  return SleepEntry(
    id: id ?? 'n$wakeDay',
    bedtime: bedDate.add(Duration(minutes: bedMinutes)),
    solMinutes: sol,
    wakeTime: wakeDate.add(Duration(minutes: wakeMinutes)),
    updatedAt: _stamp,
    qualityRating: quality,
    tagIds: tags,
    isDeleted: isDeleted,
  );
}

/// Soneca no dia [day] de outubro de 2026, de [start] a [end] ("HH:MM").
NapEntry nap(int day, String start, String end, {String? id}) {
  final date = DateTime.utc(2026, 10, day);
  return NapEntry(
    id: id ?? 'p$day',
    start: date.add(Duration(minutes: _minutes(start))),
    end: date.add(Duration(minutes: _minutes(end))),
    updatedAt: _stamp,
  );
}

/// Noites com o mesmo horário nos dias [days].
List<SleepEntry> sameNights(
  Iterable<int> days, {
  String bed = '22:00',
  String wake = '06:00',
}) =>
    [for (final d in days) night(d, bed, wake)];

/// As nove noites de outubro usadas no histórico dos mockups (dias 1 a 9).
List<SleepEntry> octoberFixture() => [
      night(9, '23:40', '07:12', sol: 15),
      night(8, '00:30', '07:05', sol: 40),
      night(7, '23:15', '06:50', sol: 10),
      night(6, '23:50', '07:30', sol: 25),
      night(5, '22:55', '06:40', sol: 10),
      night(4, '01:10', '09:20', sol: 30),
      night(3, '00:20', '08:45', sol: 20),
      night(2, '23:30', '06:50', sol: 45),
      night(1, '23:00', '07:00', sol: 15),
    ];
