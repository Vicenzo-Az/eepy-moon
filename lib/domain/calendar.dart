/// Utilitários de calendário do domínio.
///
/// O domínio trabalha com "hora flutuante": os componentes (ano, mês, dia,
/// hora, minuto) são a hora de parede que a pessoa viu no relógio, guardados
/// num DateTime marcado como UTC. Assim nada depende do fuso do aparelho
/// (ver wall_clock.dart). Estas funções preservam o tipo (local ou UTC) do
/// DateTime recebido; misturar os dois numa mesma consulta não é suportado.
library;

/// Meia-noite do dia de [d].
DateTime dateOnly(DateTime d) => d.isUtc
    ? DateTime.utc(d.year, d.month, d.day)
    : DateTime(d.year, d.month, d.day);

/// Dia de calendário [days] dias depois (ou antes, se negativo) de [d], na
/// hora cheia [hour]. Não é soma de 24h: respeita o calendário.
DateTime addCalendarDays(DateTime d, int days, {int hour = 0}) => d.isUtc
    ? DateTime.utc(d.year, d.month, d.day + days, hour)
    : DateTime(d.year, d.month, d.day + days, hour);
