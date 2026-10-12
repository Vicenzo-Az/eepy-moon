/// Utilitários de calendário do domínio.
///
/// O domínio trabalha com "hora de parede": no app, DateTime local do
/// aparelho; nos testes, UTC (para não depender do fuso da máquina). Estas
/// funções preservam o tipo (local ou UTC) do DateTime recebido. Misturar os
/// dois tipos dentro de uma mesma consulta não é suportado.

/// Meia-noite do dia de [d].
DateTime dateOnly(DateTime d) =>
    d.isUtc ? DateTime.utc(d.year, d.month, d.day) : DateTime(d.year, d.month, d.day);

/// Dia de calendário [days] dias depois (ou antes, se negativo) de [d], na
/// hora cheia [hour]. Não é soma de 24h: respeita o calendário.
DateTime addCalendarDays(DateTime d, int days, {int hour = 0}) => d.isUtc
    ? DateTime.utc(d.year, d.month, d.day + days, hour)
    : DateTime(d.year, d.month, d.day + days, hour);
