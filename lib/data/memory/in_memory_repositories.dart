import 'dart:async';

import '../../domain/calendar.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/entities/tag.dart';
import '../../domain/errors.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/sleep_repository.dart';

/// Implementação em memória, para testes de widget e pré-visualização.
/// Segue o mesmo contrato do repositório Drift (test/data/*_contract.dart roda
/// a mesma suíte nos dois).
class InMemorySleepRepository implements SleepRepository {
  final Map<String, SleepEntry> _nights = {};
  final Map<String, NapEntry> _naps = {};
  final Map<String, Tag> _tags = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  void _notify() => _changes.add(null);

  Stream<T> _watch<T>(Future<T> Function() read) {
    late StreamController<T> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<T>(
      onListen: () async {
        sub = _changes.stream.listen((_) async => controller.add(await read()));
        controller.add(await read());
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  static bool _inRange(DateTime day, DateTime? from, DateTime? to) {
    if (from != null && day.isBefore(dateOnly(from))) return false;
    if (to != null && day.isAfter(dateOnly(to))) return false;
    return true;
  }

  /// Etiquetas apagadas somem de `tagIds` na leitura.
  SleepEntry _view(SleepEntry e) {
    final live = e.tagIds.where((id) => _tags[id]?.isDeleted == false).toList();
    if (live.length == e.tagIds.length) return e;
    return SleepEntry(
      id: e.id,
      bedtime: e.bedtime,
      solMinutes: e.solMinutes,
      wakeTime: e.wakeTime,
      updatedAt: e.updatedAt,
      qualityRating: e.qualityRating,
      notes: e.notes,
      tagIds: live,
      isDeleted: e.isDeleted,
    );
  }

  // --- Noites ---

  @override
  Future<List<SleepEntry>> nights({DateTime? from, DateTime? to}) async {
    final list = _nights.values
        .where((e) => !e.isDeleted && _inRange(e.logDate, from, to))
        .map(_view)
        .toList()
      ..sort((a, b) => a.logDate.compareTo(b.logDate));
    return list;
  }

  @override
  Stream<List<SleepEntry>> watchNights({DateTime? from, DateTime? to}) =>
      _watch(() => nights(from: from, to: to));

  @override
  Future<SleepEntry?> nightOn(DateTime logDate) async {
    final day = dateOnly(logDate);
    for (final e in _nights.values) {
      if (!e.isDeleted && e.logDate == day) return _view(e);
    }
    return null;
  }

  void _checkFree(SleepEntry e) {
    for (final other in _nights.values) {
      if (!other.isDeleted && other.id != e.id && other.logDate == e.logDate) {
        throw DuplicateNightException(
          logDate: e.logDate,
          existingId: other.id,
        );
      }
    }
  }

  @override
  Future<void> saveNight(SleepEntry entry) async {
    if (!entry.isDeleted) _checkFree(entry);
    _nights[entry.id] = entry;
    _notify();
  }

  @override
  Future<void> deleteNight(String id, DateTime at) async {
    final e = _nights[id];
    if (e == null) return;
    _nights[id] = e.withDeleted(true, at);
    _notify();
  }

  @override
  Future<void> restoreNight(String id, DateTime at) async {
    final e = _nights[id];
    if (e == null) throw EntryNotFoundException(id);
    final restored = e.withDeleted(false, at);
    _checkFree(restored);
    _nights[id] = restored;
    _notify();
  }

  // --- Sonecas ---

  @override
  Future<List<NapEntry>> naps({DateTime? from, DateTime? to}) async {
    return _naps.values
        .where((n) => !n.isDeleted && _inRange(n.logDate, from, to))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Stream<List<NapEntry>> watchNaps({DateTime? from, DateTime? to}) =>
      _watch(() => naps(from: from, to: to));

  @override
  Future<void> saveNap(NapEntry nap) async {
    _naps[nap.id] = nap;
    _notify();
  }

  @override
  Future<void> deleteNap(String id, DateTime at) async {
    final n = _naps[id];
    if (n == null) return;
    _naps[id] = n.withDeleted(true, at);
    _notify();
  }

  @override
  Future<void> restoreNap(String id, DateTime at) async {
    final n = _naps[id];
    if (n == null) throw EntryNotFoundException(id);
    _naps[id] = n.withDeleted(false, at);
    _notify();
  }

  // --- Etiquetas ---

  @override
  Future<List<Tag>> tags() async {
    return _tags.values.where((t) => !t.isDeleted).toList()
      ..sort(Tag.compare);
  }

  @override
  Stream<List<Tag>> watchTags() => _watch(tags);

  @override
  Future<void> saveTag(Tag tag) async {
    _tags[tag.id] = tag;
    _notify();
  }

  @override
  Future<void> reorderTags(List<String> orderedIds, DateTime at) async {
    for (var i = 0; i < orderedIds.length; i++) {
      final t = _tags[orderedIds[i]];
      if (t != null) _tags[t.id] = t.moved(i, at);
    }
    _notify();
  }

  @override
  Future<void> deleteTag(String id, DateTime at) async {
    final t = _tags[id];
    if (t == null) return;
    _tags[id] = t.withDeleted(true, at);
    _notify();
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  AppSettings _current = AppSettings();
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<AppSettings> load() async => _current;

  @override
  Stream<AppSettings> watch() {
    late StreamController<AppSettings> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<AppSettings>(
      onListen: () {
        sub = _changes.stream.listen((_) => controller.add(_current));
        controller.add(_current);
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> save(AppSettings settings) async {
    _current = settings;
    _changes.add(null);
  }
}
