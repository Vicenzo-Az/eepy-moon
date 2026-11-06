import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/reminders/reminder_scheduler.dart';

/// Lembretes diários com o `flutter_local_notifications`.
///
/// Todo o contato com o plugin fica neste arquivo (a API dele muda entre
/// versões maiores): o resto do app só conhece [ReminderScheduler].
///
/// Como o horário é guardado: o usuário escolhe uma hora de parede ("22:00").
/// Converte-se a próxima ocorrência para um instante em UTC e agenda-se com
/// repetição diária pelo horário (`DateTimeComponents.time`). Isso dispensa
/// descobrir o nome do fuso do aparelho. Se o fuso mudar (viagem), o
/// agendamento é refeito na próxima vez que o app abrir (o app reagenda a
/// cada abertura).
class LocalNotificationsScheduler implements ReminderScheduler {
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'lembretes';
  static const _channelName = 'Lembretes';
  static const _channelDescription =
      'Lembretes de hora de deitar e de registrar a noite';

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    // As permissões do iOS são pedidas só quando o usuário liga um lembrete.
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: darwin),
    );
  }

  int _id(ReminderKind kind) => kind.index + 1;

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return true;
  }

  @override
  Future<void> scheduleDaily(
    ReminderKind kind, {
    required int minutesOfDay,
    required String title,
    required String body,
  }) async {
    await _plugin.zonedSchedule(
      id: _id(kind),
      title: title,
      body: body,
      scheduledDate: nextOccurrence(DateTime.now(), minutesOfDay),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Aproximado: dispensa a permissão de "alarmes exatos" e, para um
      // lembrete diário, atrasar alguns minutos não importa.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(ReminderKind kind) => _plugin.cancel(id: _id(kind));

  /// Próxima vez em que o relógio local marca [minutesOfDay], a partir de
  /// [now], como instante em UTC.
  static tz.TZDateTime nextOccurrence(DateTime now, int minutesOfDay) {
    var t = DateTime(now.year, now.month, now.day, minutesOfDay ~/ 60,
        minutesOfDay % 60);
    if (!t.isAfter(now)) {
      t = DateTime(now.year, now.month, now.day + 1, minutesOfDay ~/ 60,
          minutesOfDay % 60);
    }
    return tz.TZDateTime.from(t, tz.UTC);
  }
}
