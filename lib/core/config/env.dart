/// Configuración de entorno.
///
/// La API key NO está escrita en el código: se inyecta en tiempo de compilación
/// desde un archivo `env.json` local (ignorado por git):
///
/// ```
/// flutter run --dart-define-from-file=env.json
/// flutter build apk --dart-define-from-file=env.json
/// ```
abstract final class Env {
  static const String footballApiKey = String.fromEnvironment(
    'FOOTBALL_API_KEY',
  );

  static const String footballBaseUrl = 'https://api.football-data.org/v4';

  static bool get hasFootballApiKey => footballApiKey.trim().isNotEmpty;
}
