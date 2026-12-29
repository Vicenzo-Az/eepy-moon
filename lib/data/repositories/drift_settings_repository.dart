import 'package:drift/drift.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../local/database.dart';

/// [SettingsRepository] sobre SQLite (Drift): uma linha com id = 1.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$AppSettingsTableTable, AppSettingsRow> _query() =>
      _db.select(_db.appSettingsTable)..where((t) => t.id.equals(1));

  AppSettings _toDomain(AppSettingsRow r) => AppSettings(
        sleepGoalMinutes: r.sleepGoalMinutes,
        themePreset: r.themePreset,
        sriWindowDays: r.sriWindowDays,
        bedtimeReminderEnabled: r.bedtimeReminderEnabled,
        bedtimeReminderMinutes: r.bedtimeReminderMinutes,
        logReminderEnabled: r.logReminderEnabled,
        logReminderMinutes: r.logReminderMinutes,
        lastBackupAt: r.lastBackupAt?.toUtc(),
        updatedAt: r.updatedAt.toUtc(),
      );

  @override
  Future<AppSettings> load() async {
    final row = await _query().getSingleOrNull();
    return row == null ? AppSettings() : _toDomain(row);
  }

  @override
  Stream<AppSettings> watch() => _query()
      .watchSingleOrNull()
      .map((row) => row == null ? AppSettings() : _toDomain(row));

  @override
  Future<void> save(AppSettings s) async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion(
            id: const Value(1),
            sleepGoalMinutes: Value(s.sleepGoalMinutes),
            themePreset: Value(s.themePreset),
            sriWindowDays: Value(s.sriWindowDays),
            bedtimeReminderEnabled: Value(s.bedtimeReminderEnabled),
            bedtimeReminderMinutes: Value(s.bedtimeReminderMinutes),
            logReminderEnabled: Value(s.logReminderEnabled),
            logReminderMinutes: Value(s.logReminderMinutes),
            lastBackupAt: Value(s.lastBackupAt?.toUtc()),
            updatedAt: Value(s.updatedAt.toUtc()),
          ),
        );
  }
}
