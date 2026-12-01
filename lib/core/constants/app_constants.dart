/// Application-wide constants, keys, and monetization/policy configuration.
class AppConstants {
  AppConstants._();

  static const String appNameEn = 'Vyavhar Register';
  static const String appNameHi = 'व्यवहार रजिस्टर';
  static const String databaseFileName = 'vyavhar_register.sqlite';

  // Free tier limit
  static const int freeEventLimit = 2;

  // Google Play IAP product ID (one-time non-consumable)
  static const String proProductId = 'vyavhar_pro';

  // AdMob Banner Ad Unit IDs
  // Official Google AdMob test banner ID for debug builds:
  static const String debugBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  // TODO: Replace with your real AdMob Banner Ad Unit ID before Play Store release.
  static const String releaseBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  // Privacy Policy URL (host privacy_policy.html on GitHub Pages / your domain)
  static const String privacyPolicyUrl =
      'https://example.com/vyavhar-register/privacy-policy.html';
  static const String supportEmail = 'support@example.com';

  // Event Types
  static const List<String> eventTypes = [
    'shaadi',
    'tilak',
    'bhaat',
    'mundan',
    'grih_pravesh',
    'other',
  ];

  // Relations
  static const List<String> relations = [
    'rishtedar',
    'mama',
    'chacha',
    'bua',
    'mausi',
    'samdhi',
    'padosi',
    'dost',
    'gaon_wale',
    'other',
  ];

  // Directions
  static const String dirReceived = 'received'; // आया
  static const String dirGiven = 'given'; // गया

  // Gift types
  static const String giftCash = 'cash';
  static const String giftItem = 'item';

  // Quick cash presets in INR
  static const List<int> quickAmounts = [101, 201, 501, 1100, 2100, 5100];
}
