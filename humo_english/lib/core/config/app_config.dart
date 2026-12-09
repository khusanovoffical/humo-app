/// Central configuration for Humo English.
///
/// Content is hosted in a public GitHub repository; user data and AI evaluation
/// live on the private Vercel backend.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Humo English';
  static const String appVersion = '1.0.0';

  /// Public GitHub content repository (owner/repo).
  static const String contentRepoOwner = 'humo-english';
  static const String contentRepoName = 'humo-content';
  static const String contentRepoBranch = 'main';

  static String get manifestRawUrl =>
      'https://raw.githubusercontent.com/$contentRepoOwner/$contentRepoName/$contentRepoBranch/manifest.json';

  /// Private Vercel backend base URL.
  static const String backendBaseUrl = 'https://humo-backend.vercel.app';

  /// Telegram bot username (without @).
  static const String telegramBotUsername = 'HumoEnglishBot';

  /// Default offline grace period in days before requiring online token check.
  static const int defaultOfflineGraceDays = 30;

  /// Warn user on mobile data for packs larger than this threshold (15 MB).
  static const int mobileDataWarnBytes = 15 * 1024 * 1024;
}
