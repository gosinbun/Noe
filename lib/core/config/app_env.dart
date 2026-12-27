/// Pembaca konfigurasi publik build-time dari `--dart-define-from-file=config/app_config.json`.
/// Rahasia seperti Gemini API Key dilarang berada di sini (wajib Android Keystore).
final class AppEnv {
  const AppEnv._();

  static const String geminiBaseUrl = String.fromEnvironment(
    'GEMINI_BASE_URL',
    defaultValue: 'https://generativelanguage.googleapis.com',
  );

  static const String geminiModelId = String.fromEnvironment(
    'GEMINI_MODEL_ID',
    defaultValue: 'gemini-2.5-flash',
  );

  static const int httpTimeoutSeconds = int.fromEnvironment(
    'HTTP_TIMEOUT_SECONDS',
    defaultValue: 15,
  );

  static const String appFlavor = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'dev',
  );
}
