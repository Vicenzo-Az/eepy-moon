// Precisa do código gerado (dart run build_runner build) e da biblioteca
// nativa libsqlite3 na máquina de teste (macOS: já vem; Linux: libsqlite3-dev;
// Windows: sqlite3.dll no PATH).
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:eepy_moon/data/local/database.dart';
import 'package:eepy_moon/data/repositories/drift_settings_repository.dart';
import 'package:eepy_moon/data/repositories/drift_sleep_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import 'settings_repository_contract.dart';
import 'sleep_repository_contract.dart';

AppDatabase _memoryDb() => AppDatabase(NativeDatabase.memory());

void main() {
  // Cada teste abre o próprio banco em memória; o aviso é só ruído aqui.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  // A mesma suíte do fake, agora contra SQLite de verdade.
  sleepRepositoryContract('Drift', () async {
    final db = _memoryDb();
    return (DriftSleepRepository(db), db.close);
  });
  settingsRepositoryContract('Drift', () async {
    final db = _memoryDb();
    return (DriftSettingsRepository(db), db.close);
  });

  group('Drift: específicos do banco', () {
    late AppDatabase db;
    late DriftSleepRepository repo;

    setUp(() {
      db = _memoryDb();
      repo = DriftSleepRepository(db);
    });
    tearDown(() => db.close());

    test('o índice único parcial barra duas noites ativas no mesmo dia', () async {
      await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
      // Contorna o repositório e escreve direto na tabela.
      await expectLater(
        db.into(db.sleepEntries).insert(
              SleepEntriesCompanion.insert(
                id: 'b',
                bedtime: DateTime.utc(2026, 10, 8, 22),
                solMinutes: 0,
                wakeTime: DateTime.utc(2026, 10, 9, 6),
                logDate: DateTime.utc(2026, 10, 9),
                updatedAt: DateTime.utc(2026, 10, 9, 7),
              ),
            ),
        throwsA(anything),
      );
    });

    test('o índice único parcial não barra noites apagadas', () async {
      await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
      await repo.deleteNight('a', DateTime.utc(2026, 10, 10));
      await repo.saveNight(night(9, '22:00', '06:00', id: 'b'));
      await repo.deleteNight('b', DateTime.utc(2026, 10, 11));
      await repo.saveNight(night(9, '21:00', '05:00', id: 'c'));
      expect((await repo.nightOn(DateTime.utc(2026, 10, 9)))!.id, 'c');
    });

    test('apagar mantém a linha no banco (sync futuro enxerga a remoção)',
        () async {
      await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
      final at = DateTime.utc(2026, 10, 10, 8);
      await repo.deleteNight('a', at);

      final rows = await db.select(db.sleepEntries).get();
      expect(rows, hasLength(1));
      expect(rows.single.isDeleted, isTrue);
      expect(rows.single.updatedAt.toUtc(), at);
    });
  });
}
