import '../entities/nap_entry.dart';
import '../entities/sleep_entry.dart';
import '../entities/tag.dart';

/// Porta de persistência de noites, sonecas e etiquetas.
///
/// A UI e os casos de uso dependem só desta interface. Hoje a implementação é
/// o Drift (SQLite local); um sync em nuvem entra depois como outra
/// implementação ou decorador, sem tocar nas telas.
///
/// Convenções:
/// - Datas em hora flutuante (ver wall_clock.dart).
/// - Exclusão é lógica (`isDeleted`), para o sync futuro enxergar a remoção.
///   As consultas daqui nunca devolvem registros apagados.
/// - `updatedAt` vem do chamador e é gravado como veio (último a escrever
///   ganha, no sync).
/// - Intervalos [from]/[to] são inclusivos e comparados por dia de calendário
///   (`logDate`; para sonecas, o dia em que começaram). Nulo = sem limite.
abstract class SleepRepository {
  // --- Noites -------------------------------------------------------------

  /// Noites ativas, da mais antiga para a mais recente. Emite de novo a cada
  /// mudança.
  Stream<List<SleepEntry>> watchNights({DateTime? from, DateTime? to});

  Future<List<SleepEntry>> nights({DateTime? from, DateTime? to});

  /// A noite ativa que termina em [logDate], se houver.
  Future<SleepEntry?> nightOn(DateTime logDate);

  /// Insere ou atualiza (pelo `id`).
  ///
  /// Regra do MVP: no máximo uma noite ativa por `logDate`. Se outra noite
  /// (id diferente) já ocupa o dia, lança [DuplicateNightException].
  Future<void> saveNight(SleepEntry entry);

  /// Apaga logicamente. Se o id não existe, não faz nada.
  Future<void> deleteNight(String id, DateTime at);

  /// Desfaz uma exclusão (botão "Desfazer"). Lança [EntryNotFoundException]
  /// se o id não existe e [DuplicateNightException] se, nesse meio tempo, o dia
  /// foi ocupado por outra noite.
  Future<void> restoreNight(String id, DateTime at);

  // --- Sonecas ------------------------------------------------------------

  /// Sonecas ativas, por início crescente. Podem ser várias no mesmo dia.
  Stream<List<NapEntry>> watchNaps({DateTime? from, DateTime? to});

  Future<List<NapEntry>> naps({DateTime? from, DateTime? to});

  Future<void> saveNap(NapEntry nap);

  Future<void> deleteNap(String id, DateTime at);

  /// Lança [EntryNotFoundException] se o id não existe.
  Future<void> restoreNap(String id, DateTime at);

  // --- Etiquetas ----------------------------------------------------------

  /// Etiquetas ativas, por nome.
  Stream<List<Tag>> watchTags();

  Future<List<Tag>> tags();

  Future<void> saveTag(Tag tag);

  /// Grava a ordem: cada id recebe como posição o seu índice em [orderedIds].
  /// Ids desconhecidos são ignorados.
  Future<void> reorderTags(List<String> orderedIds, DateTime at);

  /// Apaga a etiqueta. As noites deixam de listá-la em `tagIds`.
  Future<void> deleteTag(String id, DateTime at);
}
