/// Hora flutuante: a hora de parede vira um DateTime UTC com os mesmos
/// componentes. É o único formato que o domínio e o banco enxergam.
///
/// Consequências assumidas:
/// - viajar de fuso não reescreve o histórico ("dormi às 23h" continua 23h);
/// - durações são calculadas sobre a hora de parede, então uma noite que
///   atravessa mudança de horário de verão fica 1h errada (o Brasil não tem
///   horário de verão desde 2019).
DateTime toWallClock(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second);

/// Agora, em hora flutuante (minutos; sem segundos).
DateTime wallClockNow([DateTime? now]) {
  final n = now ?? DateTime.now();
  return DateTime.utc(n.year, n.month, n.day, n.hour, n.minute);
}
