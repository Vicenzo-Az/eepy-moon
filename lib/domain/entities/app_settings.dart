import '../errors.dart';

/// Configurações do usuário. Existe uma única instância por instalação.
class AppSettings {
  AppSettings({
    this.sleepGoalMinutes = defaultGoalMinutes,
    this.themePreset = 'midnight',
    this.sriWindowDays = 14,
    this.bedtimeReminderEnabled = false,
    this.bedtimeReminderMinutes = 22 * 60,
    this.logReminderEnabled = false,
    this.logReminderMinutes = 9 * 60,
    this.lastBackupAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.utc(1970) {
    if (sleepGoalMinutes < minGoalMinutes || sleepGoalMinutes > maxGoalMinutes) {
      throw const InvalidEntryException('A meta deve ficar entre 4h e 12h.');
    }
    if (!allowedSriWindows.contains(sriWindowDays)) {
      throw const InvalidEntryException('A janela do SRI deve ser 14 ou 28 dias.');
    }
    for (final m in [bedtimeReminderMinutes, logReminderMinutes]) {
      if (m < 0 || m >= 24 * 60) {
        throw const InvalidEntryException('Horário de lembrete inválido.');
      }
    }
  }

  static const int defaultGoalMinutes = 7 * 60;
  static const int minGoalMinutes = 4 * 60;
  static const int maxGoalMinutes = 12 * 60;
  static const List<int> allowedSriWindows = [14, 28];

  /// Meta de sono por noite, em minutos.
  final int sleepGoalMinutes;

  /// Id do preset de tema (ver AppPalette.byId).
  final String themePreset;

  /// 14 ou 28 dias.
  final int sriWindowDays;

  final bool bedtimeReminderEnabled;

  /// Minutos desde a meia-noite (0..1439).
  final int bedtimeReminderMinutes;

  final bool logReminderEnabled;
  final int logReminderMinutes;

  /// Quando o último backup foi exportado (null = nunca).
  final DateTime? lastBackupAt;

  final DateTime updatedAt;

  AppSettings copyWith({
    int? sleepGoalMinutes,
    String? themePreset,
    int? sriWindowDays,
    bool? bedtimeReminderEnabled,
    int? bedtimeReminderMinutes,
    bool? logReminderEnabled,
    int? logReminderMinutes,
    DateTime? lastBackupAt,
    DateTime? updatedAt,
  }) {
    return AppSettings(
      sleepGoalMinutes: sleepGoalMinutes ?? this.sleepGoalMinutes,
      themePreset: themePreset ?? this.themePreset,
      sriWindowDays: sriWindowDays ?? this.sriWindowDays,
      bedtimeReminderEnabled:
          bedtimeReminderEnabled ?? this.bedtimeReminderEnabled,
      bedtimeReminderMinutes:
          bedtimeReminderMinutes ?? this.bedtimeReminderMinutes,
      logReminderEnabled: logReminderEnabled ?? this.logReminderEnabled,
      logReminderMinutes: logReminderMinutes ?? this.logReminderMinutes,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
