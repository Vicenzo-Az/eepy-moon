import '../entities/app_settings.dart';

/// Os dois lembretes diários do app.
enum ReminderKind { bedtime, logNight }

/// Porta de agendamento de lembretes locais.
///
/// O domínio só diz *o quê* e *a que hora*; como isso vira notificação do
/// sistema é problema da implementação (`data/notifications`). Assim a lógica
/// de quando agendar é testável sem plugin nenhum.
abstract class ReminderScheduler {
  /// Pede permissão de notificação ao sistema. Devolve true se concedida (ou se
  /// a plataforma não exige).
  Future<bool> requestPermission();

  /// Agenda [kind] para todo dia em [minutesOfDay] (hora de parede local,
  /// 0..1439). Substitui o agendamento anterior do mesmo [kind].
  Future<void> scheduleDaily(
    ReminderKind kind, {
    required int minutesOfDay,
    required String title,
    required String body,
  });

  Future<void> cancel(ReminderKind kind);
}

/// Textos das notificações.
abstract final class ReminderTexts {
  static const bedtimeTitle = 'Hora de se preparar para dormir';
  static const bedtimeBody = 'Está chegando o seu horário de deitar.';
  static const logTitle = 'Como foi a sua noite?';
  static const logBody = 'Registre o sono de ontem para manter o histórico em dia.';
}

/// Deixa o agendador igual às configurações: liga agenda, desliga cancela.
Future<void> syncReminders(AppSettings s, ReminderScheduler scheduler) async {
  if (s.bedtimeReminderEnabled) {
    await scheduler.scheduleDaily(
      ReminderKind.bedtime,
      minutesOfDay: s.bedtimeReminderMinutes,
      title: ReminderTexts.bedtimeTitle,
      body: ReminderTexts.bedtimeBody,
    );
  } else {
    await scheduler.cancel(ReminderKind.bedtime);
  }
  if (s.logReminderEnabled) {
    await scheduler.scheduleDaily(
      ReminderKind.logNight,
      minutesOfDay: s.logReminderMinutes,
      title: ReminderTexts.logTitle,
      body: ReminderTexts.logBody,
    );
  } else {
    await scheduler.cancel(ReminderKind.logNight);
  }
}
