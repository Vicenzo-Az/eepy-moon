/// Violação de regra de negócio: o registro informado não faz sentido.
///
/// A UI mostra [message] ao usuário. A camada de dados nunca deveria produzir
/// um registro que dispare isto.
class InvalidEntryException implements Exception {
  const InvalidEntryException(this.message);

  final String message;

  @override
  String toString() => 'InvalidEntryException: $message';
}

/// Já existe uma noite ativa no mesmo dia de acordar (regra do MVP: um
/// registro por `logDate`). A UI deve abrir [existingId] para edição.
class DuplicateNightException implements Exception {
  const DuplicateNightException({required this.logDate, required this.existingId});

  final DateTime logDate;
  final String existingId;

  @override
  String toString() =>
      'DuplicateNightException: já existe a noite $existingId em $logDate';
}

/// O registro pedido não existe.
class EntryNotFoundException implements Exception {
  const EntryNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'EntryNotFoundException: $id';
}
