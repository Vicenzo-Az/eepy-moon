import '../errors.dart';

/// Etiqueta livre para anotar uma noite (café, treino, estresse...).
class Tag {
  Tag({
    required this.id,
    required String name,
    required this.updatedAt,
    this.isDeleted = false,
  }) : name = name.trim() {
    if (this.name.isEmpty || this.name.length > maxNameLength) {
      throw const InvalidEntryException(
        'O nome da etiqueta deve ter de 1 a 30 caracteres.',
      );
    }
  }

  static const int maxNameLength = 30;

  final String id;
  final String name;
  final DateTime updatedAt;
  final bool isDeleted;

  Tag withDeleted(bool deleted, DateTime at) =>
      Tag(id: id, name: name, updatedAt: at, isDeleted: deleted);
}
