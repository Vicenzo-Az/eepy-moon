import 'package:drift/drift.dart';

import '../../domain/calendar.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/entities/tag.dart';
import '../../domain/errors.dart';
import '../../domain/repositories/sleep_repository.dart';
import '../../domain/wall_clock.dart';
import '../local/database.dart';

/// [SleepRepository] sobre SQLite (Drift).
class DriftSleepRepository implements SleepRepository {
  DriftSleepRepository(this._db);

  final AppDatabase _db;

  // --- Conversões -----------------------------------------------------------
  // Hora flutuante: gravada como UTC com os mesmos componentes. O Drift
  // devolve DateTime local; toUtc() recupera o valor original.

  static DateTime _readWall(DateTime v) => v.toUtc();
  static DateTime _writeWall(DateTime v) => toWallClock(v);
  static DateTime _writeInstant(DateTime v) => v.toUtc();

  SleepEntry _toNight(SleepEntryRow r, List<String> tagIds) => SleepEntry(
        id: r.id,
        bedtime: _readWall(r.bedtime),
        solMinutes: r.solMinutes,
        wakeTime: _readWall(r.wakeTime),
        updatedAt: r.updatedAt.toUtc(),
        qualityRating: r.qualityRating,
        notes: r.notes,
        tagIds: tagIds,
        isDeleted: r.isDeleted,
      );

  NapEntry _toNap(NapEntryRow r) => NapEntry(
        id: r.id,
        start: _readWall(r.start),
        end: _readWall(r.endTime),
        updatedAt: r.updatedAt.toUtc(),
        isDeleted: r.isDeleted,
      );

  Tag _toTag(TagRow r) => Tag(
        id: r.id,
        name: r.name,
        kind: TagKind.fromDb(r.kind),
        position: r.position,
        updatedAt: r.updatedAt.toUtc(),
        isDeleted: r.isDeleted,
      );

  // --- Noites ---------------------------------------------------------------

  SimpleSelectStatement<$SleepEntriesTable, SleepEntryRow> _nightsQuery(
    DateTime? from,
    DateTime? to,
  ) {
    return _db.select(_db.sleepEntries)
      ..where((t) {
        Expression<bool> c = t.isDeleted.equals(false);
        if (from != null) {
          c = c & t.logDate.isBiggerOrEqualValue(_writeWall(dateOnly(from)));
        }
        if (to != null) {
          c = c & t.logDate.isSmallerOrEqualValue(_writeWall(dateOnly(to)));
        }
        return c;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.logDate)]);
  }

  /// Junta as etiquetas (ignorando as apagadas) a cada noite.
  Future<List<SleepEntry>> _hydrate(List<SleepEntryRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final join = _db.select(_db.sleepEntryTags).join([
      innerJoin(_db.tags, _db.tags.id.equalsExp(_db.sleepEntryTags.tagId)),
    ])
      ..where(
        _db.sleepEntryTags.entryId.isIn(ids) & _db.tags.isDeleted.equals(false),
      );

    final byEntry = <String, List<String>>{};
    for (final r in await join.get()) {
      byEntry
          .putIfAbsent(r.read(_db.sleepEntryTags.entryId)!, () => [])
          .add(r.read(_db.sleepEntryTags.tagId)!);
    }
    return [
      for (final r in rows)
        _toNight(r, [...?byEntry[r.id]]..sort()),
    ];
  }

  @override
  Future<List<SleepEntry>> nights({DateTime? from, DateTime? to}) async =>
      _hydrate(await _nightsQuery(from, to).get());

  // Limite conhecido: apagar uma etiqueta não reemite este stream (ele só
  // observa a tabela de noites). A UI de etiquetas deve observar watchTags().
  @override
  Stream<List<SleepEntry>> watchNights({DateTime? from, DateTime? to}) =>
      _nightsQuery(from, to).watch().asyncMap(_hydrate);

  @override
  Future<SleepEntry?> nightOn(DateTime logDate) async {
    final day = _writeWall(dateOnly(logDate));
    final row = await (_db.select(_db.sleepEntries)
          ..where((t) => t.logDate.equals(day) & t.isDeleted.equals(false)))
        .getSingleOrNull();
    if (row == null) return null;
    return (await _hydrate([row])).single;
  }

  /// Lança [DuplicateNightException] se outra noite ativa ocupa o dia de [e].
  Future<void> _checkFree(SleepEntry e) async {
    final clash = await (_db.select(_db.sleepEntries)
          ..where(
            (t) =>
                t.logDate.equals(_writeWall(e.logDate)) &
                t.isDeleted.equals(false) &
                t.id.equals(e.id).not(),
          ))
        .getSingleOrNull();
    if (clash != null) {
      throw DuplicateNightException(logDate: e.logDate, existingId: clash.id);
    }
  }

  @override
  Future<void> saveNight(SleepEntry entry) {
    return _db.transaction(() async {
      if (!entry.isDeleted) await _checkFree(entry);

      await _db.into(_db.sleepEntries).insertOnConflictUpdate(
            SleepEntriesCompanion(
              id: Value(entry.id),
              bedtime: Value(_writeWall(entry.bedtime)),
              solMinutes: Value(entry.solMinutes),
              wakeTime: Value(_writeWall(entry.wakeTime)),
              logDate: Value(_writeWall(entry.logDate)),
              qualityRating: Value(entry.qualityRating),
              notes: Value(entry.notes),
              updatedAt: Value(_writeInstant(entry.updatedAt)),
              isDeleted: Value(entry.isDeleted),
            ),
          );

      await (_db.delete(_db.sleepEntryTags)
            ..where((t) => t.entryId.equals(entry.id)))
          .go();
      for (final tagId in entry.tagIds.toSet()) {
        await _db.into(_db.sleepEntryTags).insert(
              SleepEntryTagsCompanion(
                entryId: Value(entry.id),
                tagId: Value(tagId),
              ),
            );
      }
    });
  }

  @override
  Future<void> deleteNight(String id, DateTime at) async {
    await (_db.update(_db.sleepEntries)..where((t) => t.id.equals(id))).write(
      SleepEntriesCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(_writeInstant(at)),
      ),
    );
  }

  @override
  Future<void> restoreNight(String id, DateTime at) {
    return _db.transaction(() async {
      final row = await (_db.select(_db.sleepEntries)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) throw EntryNotFoundException(id);

      await _checkFree(_toNight(row, const []));
      await (_db.update(_db.sleepEntries)..where((t) => t.id.equals(id))).write(
        SleepEntriesCompanion(
          isDeleted: const Value(false),
          updatedAt: Value(_writeInstant(at)),
        ),
      );
    });
  }

  // --- Sonecas --------------------------------------------------------------

  SimpleSelectStatement<$NapEntriesTable, NapEntryRow> _napsQuery(
    DateTime? from,
    DateTime? to,
  ) {
    return _db.select(_db.napEntries)
      ..where((t) {
        Expression<bool> c = t.isDeleted.equals(false);
        if (from != null) {
          c = c & t.logDate.isBiggerOrEqualValue(_writeWall(dateOnly(from)));
        }
        if (to != null) {
          c = c & t.logDate.isSmallerOrEqualValue(_writeWall(dateOnly(to)));
        }
        return c;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.start)]);
  }

  @override
  Future<List<NapEntry>> naps({DateTime? from, DateTime? to}) async =>
      (await _napsQuery(from, to).get()).map(_toNap).toList();

  @override
  Stream<List<NapEntry>> watchNaps({DateTime? from, DateTime? to}) =>
      _napsQuery(from, to).watch().map((rows) => rows.map(_toNap).toList());

  @override
  Future<void> saveNap(NapEntry nap) async {
    await _db.into(_db.napEntries).insertOnConflictUpdate(
          NapEntriesCompanion(
            id: Value(nap.id),
            start: Value(_writeWall(nap.start)),
            endTime: Value(_writeWall(nap.end)),
            logDate: Value(_writeWall(nap.logDate)),
            updatedAt: Value(_writeInstant(nap.updatedAt)),
            isDeleted: Value(nap.isDeleted),
          ),
        );
  }

  @override
  Future<void> deleteNap(String id, DateTime at) async {
    await (_db.update(_db.napEntries)..where((t) => t.id.equals(id))).write(
      NapEntriesCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(_writeInstant(at)),
      ),
    );
  }

  @override
  Future<void> restoreNap(String id, DateTime at) async {
    final changed =
        await (_db.update(_db.napEntries)..where((t) => t.id.equals(id))).write(
      NapEntriesCompanion(
        isDeleted: const Value(false),
        updatedAt: Value(_writeInstant(at)),
      ),
    );
    if (changed == 0) throw EntryNotFoundException(id);
  }

  // --- Etiquetas ------------------------------------------------------------

  SimpleSelectStatement<$TagsTable, TagRow> _tagsQuery() {
    return _db.select(_db.tags)
      ..where((t) => t.isDeleted.equals(false))
      ..orderBy([
        (t) => OrderingTerm.asc(t.position),
        (t) => OrderingTerm.asc(t.name),
      ]);
  }

  @override
  Future<List<Tag>> tags() async =>
      (await _tagsQuery().get()).map(_toTag).toList();

  @override
  Stream<List<Tag>> watchTags() =>
      _tagsQuery().watch().map((rows) => rows.map(_toTag).toList());

  @override
  Future<void> saveTag(Tag tag) async {
    await _db.into(_db.tags).insertOnConflictUpdate(
          TagsCompanion(
            id: Value(tag.id),
            name: Value(tag.name),
            kind: Value(tag.kind.dbValue),
            position: Value(tag.position),
            updatedAt: Value(_writeInstant(tag.updatedAt)),
            isDeleted: Value(tag.isDeleted),
          ),
        );
  }

  @override
  Future<void> reorderTags(List<String> orderedIds, DateTime at) async {
    await _db.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (_db.update(_db.tags)..where((t) => t.id.equals(orderedIds[i])))
            .write(
          TagsCompanion(
            position: Value(i),
            updatedAt: Value(_writeInstant(at)),
          ),
        );
      }
    });
  }

  @override
  Future<void> deleteTag(String id, DateTime at) async {
    await (_db.update(_db.tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(_writeInstant(at)),
      ),
    );
  }
}
