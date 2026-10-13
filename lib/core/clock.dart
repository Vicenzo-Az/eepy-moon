import '../domain/calendar.dart';
import '../domain/wall_clock.dart';

/// Fonte de "agora", injetável para os testes.
abstract class AppClock {
  const AppClock();

  /// Instante real em UTC (para `updatedAt`).
  DateTime now();

  /// Agora em hora flutuante (hora de parede), sem segundos.
  DateTime wallNow();

  /// Meia-noite de hoje em hora flutuante.
  DateTime wallToday() => dateOnly(wallNow());
}

class SystemClock extends AppClock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();

  @override
  DateTime wallNow() => wallClockNow();
}

/// Relógio parado, para testes.
class FixedClock extends AppClock {
  const FixedClock({required this.instant, required this.wall});

  final DateTime instant;
  final DateTime wall;

  @override
  DateTime now() => instant;

  @override
  DateTime wallNow() => wall;
}
