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
