import 'package:drift/drift.dart';

// Schema da Etapa 3. Nomes de coluna em snake_case (o Drift converte).
//
// Convenções:
// - bedtime, wake_time, log_date, start, end_time: hora flutuante (hora de
//   parede guardada como UTC; ver domain/wall_clock.dart).
// - updated_at: instante real em UTC (desempate do sync, último a escrever
//   ganha).
// - is_deleted: exclusão lógica.
// - Sem chaves estrangeiras de propósito: no sync, linhas podem chegar fora de
//   ordem. Órfãos são filtrados na leitura.

@DataClassName('SleepEntryRow')
class SleepEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get bedtime => dateTime()();
  IntColumn get solMinutes => integer()();
  DateTimeColumn get wakeTime => dateTime()();

  /// Dia (meia-noite) em que a pessoa acordou. Derivado, mas guardado para o
  /// índice único e para filtrar por dia.
  DateTimeColumn get logDate => dateTime()();
  IntColumn get qualityRating => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NapEntryRow')
class NapEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get endTime => dateTime()();

  /// Dia em que a soneca começou.
  DateTimeColumn get logDate => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// 'before' (antes de dormir) ou 'during' (durante a noite).
  TextColumn get kind => text().withDefault(const Constant('before'))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Ordem escolhida pela pessoa dentro da família (menor = primeiro).
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SleepEntryTagRow')
class SleepEntryTags extends Table {
  TextColumn get entryId => text()();
  TextColumn get tagId => text()();

  @override
  Set<Column> get primaryKey => {entryId, tagId};
}

/// Uma única linha (id = 1).
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get sleepGoalMinutes => integer()();
  TextColumn get themePreset => text()();
  IntColumn get sriWindowDays => integer()();
  BoolColumn get bedtimeReminderEnabled => boolean()();
  IntColumn get bedtimeReminderMinutes => integer()();
  BoolColumn get logReminderEnabled => boolean()();
  IntColumn get logReminderMinutes => integer()();
  DateTimeColumn get lastBackupAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
