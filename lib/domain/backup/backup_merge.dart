import '../entities/app_settings.dart';
import '../entities/nap_entry.dart';
import '../entities/sleep_entry.dart';
import '../entities/tag.dart';
import 'backup_file.dart';

/// O que a importação vai fazer com um tipo de registro.
class MergeCounts {
  const MergeCounts({
    this.added = 0,
    this.updated = 0,
    this.replaced = 0,
    this.unchanged = 0,
    this.keptLocal = 0,
  });

  /// Não existia no aparelho: será adicionado.
  final int added;

  /// Existia (mesmo registro) e a versão do arquivo é mais recente: atualiza.
  final int updated;

  /// Outra noite do mesmo dia, mais antiga que a do arquivo: é substituída.
  final int replaced;

  /// Já está igual no aparelho.
  final int unchanged;

  /// O aparelho tem uma versão mais recente (ou ocupa o dia): mantida.
  final int keptLocal;

  /// Quantos registros o arquivo muda no aparelho.
  int get changes => added + updated + replaced;
}

/// Plano de uma importação por mesclagem: calculado sem gravar nada, para a
/// pessoa ver e confirmar antes.
class ImportPlan {
  const ImportPlan({
    required this.tagsToSave,
    required this.nightsToDelete,
    required this.nightsToSave,
    required this.napsToSave,
    required this.tags,
    required this.nights,
    required this.naps,
    required this.fileSettings,
  });

  final List<Tag> tagsToSave;

  /// Noites do aparelho substituídas por uma mais recente do mesmo dia.
  final List<String> nightsToDelete;
  final List<SleepEntry> nightsToSave;
  final List<NapEntry> napsToSave;

  final MergeCounts tags;
  final MergeCounts nights;
  final MergeCounts naps;

  /// Configurações do arquivo (restauradas só se a pessoa pedir).
  final AppSettings? fileSettings;

  /// Nada a mudar nos registros.
  bool get isEmpty => tags.changes + nights.changes + naps.changes == 0;
}

/// Regras da mesclagem. Nada é apagado por falta no arquivo: o que só existe
/// no aparelho fica. Para o mesmo registro vale a edição mais recente
/// (`updatedAt`); empate mantém o do aparelho.
class BackupMerge {
  const BackupMerge._();

  static ImportPlan plan({
    required BackupFile file,
    required List<Tag> localTags,
    required List<SleepEntry> localNights,
    required List<NapEntry> localNaps,
  }) {
    // --- etiquetas ---
    final tagById = {for (final t in localTags) t.id: t};
    final tagByName = {for (final t in localTags) t.name.toLowerCase(): t};
    // id do arquivo -> id no aparelho (etiquetas de mesmo nome se fundem).
    final tagMap = <String, String>{};
    final tagsToSave = <Tag>[];
    var tAdded = 0, tUpdated = 0, tUnchanged = 0, tKept = 0;

    final ordered = [...file.tags]..sort((a, b) {
        final k = a.kind.index.compareTo(b.kind.index);
        return k != 0 ? k : a.position.compareTo(b.position);
      });
    final all = [...localTags];

    for (final ft in ordered) {
      final byId = tagById[ft.id];
      if (byId != null) {
        tagMap[ft.id] = byId.id;
        if (ft.updatedAt.isAfter(byId.updatedAt)) {
          final clash = tagByName[ft.name.toLowerCase()];
          if (clash != null && clash.id != byId.id) {
            tKept++; // o novo nome já é de outra etiqueta daqui
            continue;
          }
          final next = byId.edited(name: ft.name, kind: ft.kind, at: ft.updatedAt);
          tagsToSave.add(next);
          tagById[next.id] = next;
          tagByName.remove(byId.name.toLowerCase());
          tagByName[next.name.toLowerCase()] = next;
          all
            ..removeWhere((t) => t.id == next.id)
            ..add(next);
          tUpdated++;
        } else if (byId.updatedAt.isAfter(ft.updatedAt)) {
          tKept++;
        } else {
          tUnchanged++;
        }
        continue;
      }
      final byName = tagByName[ft.name.toLowerCase()];
      if (byName != null) {
        tagMap[ft.id] = byName.id; // mesma etiqueta, outro id
        tUnchanged++;
        continue;
      }
      final created = Tag(
        id: ft.id,
        name: ft.name,
        kind: ft.kind,
        position: nextTagPosition(all, ft.kind),
        updatedAt: ft.updatedAt,
      );
      tagsToSave.add(created);
      tagById[created.id] = created;
      tagByName[created.name.toLowerCase()] = created;
      all.add(created);
      tagMap[ft.id] = created.id;
      tAdded++;
    }

    // --- noites ---
    final nightById = {for (final n in localNights) n.id: n};
    final nightByDay = {for (final n in localNights) n.logDate: n};
    final nightsToSave = <SleepEntry>[];
    final nightsToDelete = <String>[];
    var nAdded = 0, nUpdated = 0, nReplaced = 0, nUnchanged = 0, nKept = 0;

    for (final fn in file.nights) {
      final remapped = _withTags(fn, tagMap, tagById);
      final same = nightById[fn.id];
      if (same != null && !fn.updatedAt.isAfter(same.updatedAt)) {
        same.updatedAt.isAfter(fn.updatedAt) ? nKept++ : nUnchanged++;
        continue;
      }
      final occupant = nightByDay[fn.logDate];
      var replacedOther = false;
      if (occupant != null && occupant.id != fn.id) {
        if (!fn.updatedAt.isAfter(occupant.updatedAt)) {
          nKept++; // o dia já tem uma noite igual ou mais recente
          continue;
        }
        nightsToDelete.add(occupant.id);
        nightById.remove(occupant.id);
        nightByDay.remove(occupant.logDate);
        replacedOther = true;
      }
      if (same != null) nightByDay.remove(same.logDate);
      nightsToSave.add(remapped);
      nightById[remapped.id] = remapped;
      nightByDay[remapped.logDate] = remapped;
      if (replacedOther) {
        nReplaced++;
      } else if (same != null) {
        nUpdated++;
      } else {
        nAdded++;
      }
    }

    // --- sonecas ---
    final napById = {for (final n in localNaps) n.id: n};
    final napsToSave = <NapEntry>[];
    var pAdded = 0, pUpdated = 0, pUnchanged = 0, pKept = 0;
    for (final fp in file.naps) {
      final same = napById[fp.id];
      if (same == null) {
        napsToSave.add(fp);
        pAdded++;
      } else if (fp.updatedAt.isAfter(same.updatedAt)) {
        napsToSave.add(fp);
        pUpdated++;
      } else if (same.updatedAt.isAfter(fp.updatedAt)) {
        pKept++;
      } else {
        pUnchanged++;
      }
    }

    return ImportPlan(
      tagsToSave: tagsToSave,
      nightsToDelete: nightsToDelete,
      nightsToSave: nightsToSave,
      napsToSave: napsToSave,
      tags: MergeCounts(
        added: tAdded,
        updated: tUpdated,
        unchanged: tUnchanged,
        keptLocal: tKept,
      ),
      nights: MergeCounts(
        added: nAdded,
        updated: nUpdated,
        replaced: nReplaced,
        unchanged: nUnchanged,
        keptLocal: nKept,
      ),
      naps: MergeCounts(
        added: pAdded,
        updated: pUpdated,
        unchanged: pUnchanged,
        keptLocal: pKept,
      ),
      fileSettings: file.settings,
    );
  }

  /// Etiquetas da noite no vocabulário do aparelho: as do arquivo pelo mapa;
  /// ids que já existem aqui ficam; o resto (etiqueta que não vem no arquivo
  /// nem existe aqui) é descartado.
  static SleepEntry _withTags(
    SleepEntry n,
    Map<String, String> tagMap,
    Map<String, Tag> localById,
  ) {
    final ids = <String>[];
    for (final id in n.tagIds) {
      final mapped = tagMap[id] ?? (localById.containsKey(id) ? id : null);
      if (mapped != null && !ids.contains(mapped)) ids.add(mapped);
    }
    if (ids.length == n.tagIds.length &&
        ids.indexed.every((e) => e.$2 == n.tagIds[e.$1])) {
      return n;
    }
    return SleepEntry(
      id: n.id,
      bedtime: n.bedtime,
      solMinutes: n.solMinutes,
      wakeTime: n.wakeTime,
      updatedAt: n.updatedAt,
      qualityRating: n.qualityRating,
      notes: n.notes,
      tagIds: ids,
    );
  }
}
