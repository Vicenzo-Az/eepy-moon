import '../calendar.dart';
import '../errors.dart';

/// Uma soneca. Entidade separada da noite principal: não entra no total de
/// sono da noite, nem na eficiência (decisão de requisitos, Etapa 1).
class NapEntry {
  NapEntry({
    required this.id,
    required this.start,
    required this.end,
    required this.updatedAt,
    this.isDeleted = false,
  }) {
    if (!end.isAfter(start)) {
      throw const InvalidEntryException(
        'O fim da soneca precisa ser depois do início.',
      );
    }
    if (durationMinutes > maxDurationMinutes) {
      throw const InvalidEntryException(
        'Uma soneca não pode passar de 12 horas.',
      );
    }
  }

  static const int maxDurationMinutes = 12 * 60;

  final String id;
  final DateTime start;
  final DateTime end;
  final DateTime updatedAt;
  final bool isDeleted;

  int get durationMinutes => end.difference(start).inMinutes;

  /// Dia do calendário em que a soneca começou. É nesse dia que ela aparece
  /// no gráfico, junto da noite que terminou nele.
  DateTime get logDate => dateOnly(start);

  /// Cópia com a marca de exclusão trocada (exclusão lógica e desfazer).
  NapEntry withDeleted(bool deleted, DateTime at) {
    return NapEntry(
      id: id,
      start: start,
      end: end,
      updatedAt: at,
      isDeleted: deleted,
    );
  }

  @override
  String toString() => 'NapEntry($id, $start -> $end)';
}
