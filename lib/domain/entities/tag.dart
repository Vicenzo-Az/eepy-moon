import '../errors.dart';

/// Em que momento a etiqueta se aplica. Separar as duas famílias deixa a
/// análise honesta: o que se faz *antes* de dormir pode influenciar a noite; o
/// que acontece *durante* a noite é efeito (ou ruído).
enum TagKind {
  beforeSleep('before', 'Antes de dormir',
      'O que você fez antes de deitar (café, treino, tela).'),
  duringNight('during', 'Durante a noite',
      'O que aconteceu na noite (barulho, calor, acordei no meio).');

  const TagKind(this.dbValue, this.label, this.hint);

  /// Valor gravado no banco.
  final String dbValue;
  final String label;
  final String hint;

  static TagKind fromDb(String value) => TagKind.values.firstWhere(
        (k) => k.dbValue == value,
        orElse: () => TagKind.beforeSleep,
      );
}

/// Etiqueta para anotar uma noite (café, treino, barulho...).
class Tag {
  Tag({
    required this.id,
    required String name,
    required this.updatedAt,
    this.kind = TagKind.beforeSleep,
    this.position = 0,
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
  final TagKind kind;
  final DateTime updatedAt;
  final bool isDeleted;

  /// Ordem escolhida pela pessoa, dentro da família (menor = primeiro).
  final int position;

  /// Ordem de exibição: posição e, no empate, nome.
  static int compare(Tag a, Tag b) {
    final byPos = a.position.compareTo(b.position);
    return byPos != 0 ? byPos : a.name.compareTo(b.name);
  }

  Tag withDeleted(bool deleted, DateTime at) => Tag(
        id: id,
        name: name,
        kind: kind,
        position: position,
        updatedAt: at,
        isDeleted: deleted,
      );

  /// Cópia na nova posição.
  Tag moved(int newPosition, DateTime at) => Tag(
        id: id,
        name: name,
        kind: kind,
        position: newPosition,
        updatedAt: at,
        isDeleted: isDeleted,
      );

  /// Cópia com nome e/ou família novos (edição).
  Tag edited({String? name, TagKind? kind, required DateTime at}) => Tag(
        id: id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        position: position,
        updatedAt: at,
        isDeleted: isDeleted,
      );
}

/// Mensagem de erro para um nome de etiqueta, ou null se estiver válido.
/// [existing] são as etiquetas ativas; [ignoreId] é a que está sendo editada.
String? tagNameError(
  String raw,
  Iterable<Tag> existing, {
  String? ignoreId,
}) {
  final name = raw.trim();
  if (name.isEmpty) return 'Dê um nome à etiqueta.';
  if (name.length > Tag.maxNameLength) {
    return 'No máximo ${Tag.maxNameLength} caracteres.';
  }
  final lower = name.toLowerCase();
  final clash = existing.any(
    (t) => t.id != ignoreId && t.name.toLowerCase() == lower,
  );
  return clash ? 'Já existe uma etiqueta com esse nome.' : null;
}

/// Posição para uma etiqueta nova: no fim da família.
int nextTagPosition(Iterable<Tag> tags, TagKind kind) {
  var max = -1;
  for (final t in tags) {
    if (t.kind == kind && t.position > max) max = t.position;
  }
  return max + 1;
}
