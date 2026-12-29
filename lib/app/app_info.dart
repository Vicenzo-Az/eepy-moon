/// Versão do app, lida do pacote na inicialização (ver `main.dart`).
class AppInfo {
  const AppInfo({required this.version, required this.build});

  /// Sem informação (testes): a tela Sobre não mostra a versão.
  const AppInfo.unknown()
      : version = '',
        build = '';

  /// `versionName` (ex.: 1.0.0).
  final String version;

  /// `versionCode` (ex.: 3).
  final String build;

  bool get isKnown => version.isNotEmpty;
}
