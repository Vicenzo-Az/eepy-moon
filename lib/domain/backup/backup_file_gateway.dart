/// Porta para sair do app com o arquivo de backup e para trazer um de volta.
/// A implementação real usa o compartilhar e o seletor de arquivos do sistema;
/// os testes usam um falso.
abstract class BackupFileGateway {
  /// Abre o compartilhar do sistema com o arquivo [fileName]. Devolve false se
  /// a pessoa fechou sem escolher um destino.
  Future<bool> share({required String fileName, required String content});

  /// Abre o seletor de arquivos e devolve o texto do arquivo escolhido, ou
  /// null se a pessoa cancelou.
  Future<String?> pick();
}
