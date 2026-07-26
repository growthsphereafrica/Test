class AppConstants {
  static const String appName = 'Business Padi';
  static const String appTagline = 'Voice & Keypad Financial Assistant';

  // Laravel API Base URL
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.businesspadi.com',
  );

  // GhanaNLP API Endpoint (proxied through Laravel backend)
  static const String ghanaNlpBaseUrl = 'https://api.ghananlp.org';

  // Audio Route Mapping
  static const Map<String, String> routeAudio = {
    '/': 'assets/audio/home.ogg',
    '/dashboard': 'assets/audio/dashboard.ogg',
    '/inventory': 'assets/audio/stock.ogg',
    '/record/cost': 'assets/audio/cost.ogg',
    '/record/sale': 'assets/audio/sales.ogg',
    '/receipt': 'assets/audio/receipt.ogg',
    '/referral': 'assets/audio/referral.ogg',
    '/help': 'assets/audio/help.ogg',
    '/settings': 'assets/audio/settings.ogg',
    '/history': 'assets/audio/history.ogg',
    '/login': 'assets/audio/number-entry.ogg',
    '/type': 'assets/audio/number-entry.ogg',
  };

  // Transaction Categories (matches web labels)
  static const List<String> defaultCategories = [
    'Food',
    'Logistics',
    'Rent',
    'Utilities',
    'Inventory',
    'Other',
  ];

  // Polling intervals
  static const Duration pollingInterval = Duration(seconds: 15);
  static const Duration pollingIntervalSlow = Duration(seconds: 30);
}
