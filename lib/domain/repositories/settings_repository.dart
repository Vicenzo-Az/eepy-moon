import '../entities/app_settings.dart';

/// Porta de persistência das configurações (uma única linha).
abstract class SettingsRepository {
  /// Configurações atuais; os padrões de [AppSettings] se nada foi salvo.
  Future<AppSettings> load();

  /// Emite as configurações atuais ao assinar e a cada mudança.
  Stream<AppSettings> watch();

  Future<void> save(AppSettings settings);
}
