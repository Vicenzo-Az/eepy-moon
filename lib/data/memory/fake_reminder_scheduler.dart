import '../../domain/reminders/reminder_scheduler.dart';

/// Não faz nada e sempre "tem permissão". Padrão quando nenhum agendador real
/// é injetado (testes de widget, plataformas sem notificação).
class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily(
    ReminderKind kind, {
    required int minutesOfDay,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel(ReminderKind kind) async {}
}

/// Registra o que foi pedido, para os testes.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permissionGranted = true});

  bool permissionGranted;
  int permissionRequests = 0;

  /// Lembretes agendados agora: tipo → minutos do dia.
  final Map<ReminderKind, int> scheduled = {};

  /// Textos do último agendamento de cada tipo.
  final Map<ReminderKind, ({String title, String body})> texts = {};

  /// Quantas chamadas de agendar/cancelar houve (para provar que não repete).
  int calls = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily(
    ReminderKind kind, {
    required int minutesOfDay,
    required String title,
    required String body,
  }) async {
    calls++;
    scheduled[kind] = minutesOfDay;
    texts[kind] = (title: title, body: body);
  }

  @override
  Future<void> cancel(ReminderKind kind) async {
    calls++;
    scheduled.remove(kind);
    texts.remove(kind);
  }
}
