import 'package:drift/drift.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [SleepEntries, NapEntries, Tags, SleepEntryTags, AppSettingsTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Regra do MVP no próprio banco: no máximo uma noite ativa por dia
          // de acordar. Índice parcial, então noites apagadas não bloqueiam.
          await customStatement(
            'CREATE UNIQUE INDEX uq_sleep_entries_active_log_date '
            'ON sleep_entries (log_date) WHERE is_deleted = 0',
          );
          await customStatement(
            'CREATE INDEX ix_nap_entries_log_date ON nap_entries (log_date)',
          );
        },
      );
}
