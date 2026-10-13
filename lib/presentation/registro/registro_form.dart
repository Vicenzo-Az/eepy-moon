import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/errors.dart';

const String kFillTimesMessage = 'Preencha os horários antes de salvar.';

/// Estado do formulário de noite, sem Flutter: só horas do relógio e regras.
///
/// A pessoa informa horas do relógio; as datas são inferidas:
/// - acordar acontece em [day] (o dia lógico do registro);
/// - deitar acontece no mesmo dia se for antes de acordar, senão na véspera
///   (deitar 23:40, acordar 07:12 => deitou no dia anterior).
class SleepFormState {
  const SleepFormState({
    required this.day,
    this.bedMinutes,
    this.wakeMinutes,
    this.solMinutes = defaultSolMinutes,
    this.quality,
    this.tagIds = const {},
    this.notes,
  });

  factory SleepFormState.fromEntry(SleepEntry e) => SleepFormState(
        day: e.logDate,
        bedMinutes: e.bedtime.hour * 60 + e.bedtime.minute,
        wakeMinutes: e.wakeTime.hour * 60 + e.wakeTime.minute,
        solMinutes: e.solMinutes,
        quality: e.qualityRating,
        tagIds: e.tagIds.toSet(),
        notes: e.notes,
      );

  static const int defaultSolMinutes = 15;

  /// Teto do controle de latência. Insônia pode passar de 1h30; 3h cobre.
  static const int maxSolMinutes = 180;

  /// Acima disso, a tela pede para conferir os horários (o domínio aceita 24h).
  static const int maxPlausibleTimeInBedMinutes = 16 * 60;

  /// Meia-noite do dia em que acordou, em hora flutuante (UTC).
  final DateTime day;
  final int? bedMinutes;
  final int? wakeMinutes;
  final int solMinutes;
  final int? quality;
  final Set<String> tagIds;
  final String? notes;

  SleepFormState copyWith({
    DateTime? day,
    int? bedMinutes,
    int? wakeMinutes,
    int? solMinutes,
    int? quality,
    bool clearQuality = false,
    Set<String>? tagIds,
  }) {
    return SleepFormState(
      day: day ?? this.day,
      bedMinutes: bedMinutes ?? this.bedMinutes,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      solMinutes: solMinutes ?? this.solMinutes,
      quality: clearQuality ? null : (quality ?? this.quality),
      tagIds: tagIds ?? this.tagIds,
      notes: notes,
    );
  }

  SleepFormState withTag(String id, {required bool selected}) {
    final next = {...tagIds};
    selected ? next.add(id) : next.remove(id);
    return copyWith(tagIds: next);
  }

  DateTime? get wakeTime {
    final w = wakeMinutes;
    return w == null ? null : day.add(Duration(minutes: w));
  }

  DateTime? get bedtime {
    final b = bedMinutes;
    final w = wakeMinutes;
    if (b == null || w == null) return null;
    final base = b > w ? day.subtract(const Duration(days: 1)) : day;
    return base.add(Duration(minutes: b));
  }

  int? get timeInBedMinutes {
    final bed = bedtime;
    final wake = wakeTime;
    if (bed == null || wake == null) return null;
    return wake.difference(bed).inMinutes;
  }

  /// Mensagem do primeiro problema, ou null se dá para salvar.
  String? validate() {
    final tib = timeInBedMinutes;
    if (tib == null) return kFillTimesMessage;
    if (tib <= 0) return 'Deitar e acordar não podem ser no mesmo horário.';
    if (tib > maxPlausibleTimeInBedMinutes) {
      return 'Confira os horários: o tempo na cama passou de 16 horas.';
    }
    if (solMinutes >= tib) {
      return 'O tempo para dormir precisa ser menor que o tempo na cama.';
    }
    return null;
  }

  /// Sono estimado (deitar + latência até acordar), ou null se inválido.
  int? get estimatedSleepMinutes {
    if (validate() != null) return null;
    return timeInBedMinutes! - solMinutes;
  }

  /// Monta a noite. Lança [InvalidEntryException] se o formulário é inválido.
  SleepEntry toEntry({required String id, required DateTime updatedAt}) {
    final issue = validate();
    if (issue != null) throw InvalidEntryException(issue);
    return SleepEntry(
      id: id,
      bedtime: bedtime!,
      solMinutes: solMinutes,
      wakeTime: wakeTime!,
      updatedAt: updatedAt,
      qualityRating: quality,
      notes: notes,
      tagIds: (tagIds.toList()..sort()),
    );
  }
}

/// Estado do formulário de soneca. Termina no mesmo dia se o fim é depois do
/// início; senão, no dia seguinte (soneca que atravessa a meia-noite).
class NapFormState {
  const NapFormState({required this.day, this.startMinutes, this.endMinutes});

  static const int maxNapMinutes = 12 * 60;

  /// Dia em que a soneca começa (meia-noite, hora flutuante).
  final DateTime day;
  final int? startMinutes;
  final int? endMinutes;

  NapFormState copyWith({DateTime? day, int? startMinutes, int? endMinutes}) {
    return NapFormState(
      day: day ?? this.day,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  DateTime? get start {
    final s = startMinutes;
    return s == null ? null : day.add(Duration(minutes: s));
  }

  DateTime? get end {
    final s = startMinutes;
    final e = endMinutes;
    if (s == null || e == null) return null;
    final base = e > s ? day : day.add(const Duration(days: 1));
    return base.add(Duration(minutes: e));
  }

  int? get durationMinutes {
    final s = start;
    final e = end;
    if (s == null || e == null) return null;
    return e.difference(s).inMinutes;
  }

  String? validate() {
    final d = durationMinutes;
    if (d == null) return kFillTimesMessage;
    if (startMinutes == endMinutes) {
      return 'Início e fim da soneca não podem ser no mesmo horário.';
    }
    if (d > maxNapMinutes) return 'A soneca não pode passar de 12 horas.';
    return null;
  }

  /// Duração válida, ou null.
  int? get validDurationMinutes => validate() == null ? durationMinutes : null;

  NapEntry toNap({required String id, required DateTime updatedAt}) {
    final issue = validate();
    if (issue != null) throw InvalidEntryException(issue);
    return NapEntry(id: id, start: start!, end: end!, updatedAt: updatedAt);
  }
}
