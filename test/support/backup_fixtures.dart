import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/entities/tag.dart';

/// Mesma noite com outro `updatedAt` (as fixtures usam sempre o mesmo).
SleepEntry stamped(SleepEntry n, DateTime at, {List<String>? tags}) =>
    SleepEntry(
      id: n.id,
      bedtime: n.bedtime,
      solMinutes: n.solMinutes,
      wakeTime: n.wakeTime,
      updatedAt: at,
      qualityRating: n.qualityRating,
      notes: n.notes,
      tagIds: tags ?? n.tagIds,
    );

NapEntry stampedNap(NapEntry n, DateTime at) =>
    NapEntry(id: n.id, start: n.start, end: n.end, updatedAt: at);

Tag tagOf(
  String id,
  String name, {
  TagKind kind = TagKind.beforeSleep,
  int position = 0,
  DateTime? at,
}) =>
    Tag(
      id: id,
      name: name,
      kind: kind,
      position: position,
      updatedAt: at ?? DateTime.utc(2026, 10, 1),
    );

final DateTime older = DateTime.utc(2026, 10, 1);
final DateTime newer = DateTime.utc(2026, 11, 1);
