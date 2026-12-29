import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';
import '../repositories/sleep_repository.dart';
import 'backup_file.dart';
import 'backup_merge.dart';

/// Exportar e importar o backup, sobre as portas de repositório.
class BackupService {
  const BackupService(this._sleep, this._settings);

  final SleepRepository _sleep;
  final SettingsRepository _settings;

  /// Nome sugerido para o arquivo: `eepy-moon-backup-2026-12-25.json`.
  static String fileNameFor(DateTime day) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'eepy-moon-backup-${day.year}-${two(day.month)}-${two(day.day)}.json';
  }

  /// Lê tudo o que está ativo no aparelho.
  Future<BackupFile> export({
    required DateTime now,
    required String appVersion,
  }) async {
    return BackupFile(
      exportedAt: now,
      appVersion: appVersion,
      tags: await _sleep.tags(),
      nights: await _sleep.nights(),
      naps: await _sleep.naps(),
      settings: await _settings.load(),
    );
  }

  /// Calcula o que a importação faria, sem gravar nada.
  Future<ImportPlan> plan(BackupFile file) async => BackupMerge.plan(
        file: file,
        localTags: await _sleep.tags(),
        localNights: await _sleep.nights(),
        localNaps: await _sleep.naps(),
      );

  /// Grava o plano: etiquetas primeiro (as noites dependem delas), depois as
  /// noites substituídas, as noites e as sonecas. Repetir a importação do mesmo
  /// arquivo não muda nada, então uma falha no meio se resolve importando de
  /// novo. Com [restoreSettings], aplica as configurações do arquivo (menos a
  /// data do último backup, que é deste aparelho).
  Future<void> apply(
    ImportPlan plan, {
    required DateTime now,
    bool restoreSettings = false,
  }) async {
    for (final t in plan.tagsToSave) {
      await _sleep.saveTag(t);
    }
    for (final id in plan.nightsToDelete) {
      await _sleep.deleteNight(id, now);
    }
    for (final n in plan.nightsToSave) {
      await _sleep.saveNight(n);
    }
    for (final n in plan.napsToSave) {
      await _sleep.saveNap(n);
    }
    final fs = plan.fileSettings;
    if (restoreSettings && fs != null) {
      final current = await _settings.load();
      await _settings.save(
        AppSettings(
          sleepGoalMinutes: fs.sleepGoalMinutes,
          themePreset: fs.themePreset,
          sriWindowDays: fs.sriWindowDays,
          bedtimeReminderEnabled: fs.bedtimeReminderEnabled,
          bedtimeReminderMinutes: fs.bedtimeReminderMinutes,
          logReminderEnabled: fs.logReminderEnabled,
          logReminderMinutes: fs.logReminderMinutes,
          lastBackupAt: current.lastBackupAt,
          updatedAt: now,
        ),
      );
    }
  }

  /// Anota que um backup foi exportado agora.
  Future<void> markExported(DateTime now) async {
    final current = await _settings.load();
    await _settings.save(current.copyWith(lastBackupAt: now, updatedAt: now));
  }
}
