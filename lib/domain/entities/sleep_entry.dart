import '../calendar.dart';
import '../errors.dart';

/// Uma noite de sono principal.
///
/// O registro é hora de deitar + latência estimada ([solMinutes]) + hora de
/// acordar, como no Consensus Sleep Diary. A hora exata em que a pessoa
/// adormeceu nunca é perguntada: [sleepOnset] é calculada.
///
/// Os horários são "hora de parede" do aparelho (DateTime local no app).
/// [updatedAt] e [isDeleted] existem para sincronização futura
/// (last-write-wins e exclusão lógica).
class SleepEntry {
  SleepEntry({
    required this.id,
    required this.bedtime,
    required this.solMinutes,
    required this.wakeTime,
    required this.updatedAt,
    this.qualityRating,
    this.notes,
    List<String> tagIds = const [],
    this.isDeleted = false,
  }) : tagIds = List<String>.unmodifiable(tagIds) {
    if (solMinutes < 0) {
      throw const InvalidEntryException('A latência não pode ser negativa.');
    }
    if (!wakeTime.isAfter(bedtime)) {
      throw const InvalidEntryException(
        'Acordar precisa ser depois de deitar.',
      );
    }
    if (timeInBedMinutes > maxTimeInBedMinutes) {
      throw const InvalidEntryException(
        'O tempo na cama não pode passar de 24 horas.',
      );
    }
    if (solMinutes >= timeInBedMinutes) {
      throw const InvalidEntryException(
        'A latência precisa ser menor que o tempo na cama.',
      );
    }
    final q = qualityRating;
    if (q != null && (q < 1 || q > 5)) {
      throw const InvalidEntryException('A qualidade vai de 1 a 5.');
    }
  }

  static const int maxTimeInBedMinutes = 24 * 60;

  final String id;

  /// Quando foi deitar.
  final DateTime bedtime;

  /// Quanto tempo a pessoa acha que levou para dormir, em minutos.
  final int solMinutes;

  /// Quando acordou.
  final DateTime wakeTime;

  /// Qualidade percebida, de 1 a 5 (opcional).
  final int? qualityRating;
  final String? notes;
  final List<String> tagIds;
  final DateTime updatedAt;
  final bool isDeleted;

  /// Momento estimado em que adormeceu: deitar + latência.
  DateTime get sleepOnset => bedtime.add(Duration(minutes: solMinutes));

  int get timeInBedMinutes => wakeTime.difference(bedtime).inMinutes;

  /// Tempo total de sono da noite (acordar menos o início do sono). Sonecas
  /// não entram aqui.
  int get totalSleepMinutes => wakeTime.difference(sleepOnset).inMinutes;

  /// Eficiência do sono, de 0 a 1: tempo dormindo dividido pelo tempo na cama.
  double get efficiency => totalSleepMinutes / timeInBedMinutes;

  /// Dia lógico do registro: o dia em que a pessoa acordou.
  DateTime get logDate => dateOnly(wakeTime);

  /// Cópia com a marca de exclusão trocada (exclusão lógica e desfazer).
  SleepEntry withDeleted(bool deleted, DateTime at) {
    return SleepEntry(
      id: id,
      bedtime: bedtime,
      solMinutes: solMinutes,
      wakeTime: wakeTime,
      updatedAt: at,
      qualityRating: qualityRating,
      notes: notes,
      tagIds: tagIds,
      isDeleted: deleted,
    );
  }

  @override
  String toString() =>
      'SleepEntry($id, $bedtime -> $wakeTime, sol=${solMinutes}min)';
}
