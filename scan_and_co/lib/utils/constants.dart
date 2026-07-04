/// Constantes globales de l'application Scan & Co.
class AppConstants {
  AppConstants._();

  static const String appName = 'Scan & Co';
  static const String appTagline = 'Scanner. Générer. Mémoriser.';

  // Endpoints / API
  static const String openFoodFactsUrl =
      'https://world.openfoodfacts.org/api/v2/product';

  // Stockage local
  static const String historyKey = 'scan_and_co.history.v1';
  static const int maxHistoryItems = 500;

  // Scanner
  static const Duration scanCooldown = Duration(milliseconds: 800);
  static const int scanViewport = 250;

  // QR
  static const int defaultQrSize = 320;
  static const int maxQrPayloadLength = 1200;
}
