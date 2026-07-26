class ApiEndpoints {
  static const String baseUrl = '/api/v1';

  // Auth
  static const String signup = '$baseUrl/auth/signup';
  static const String signin = '$baseUrl/auth/signin';
  static const String refresh = '$baseUrl/auth/refresh';
  static const String logout = '$baseUrl/auth/logout';
  static const String me = '$baseUrl/auth/me';

  // Profile
  static const String profile = '$baseUrl/profile';
  static const String profileSound = '$baseUrl/profile/sound';
  static const String profileAvatar = '$baseUrl/profile/avatar';

  // Transactions
  static const String transactions = '$baseUrl/transactions';
  static const String transactionsBulk = '$baseUrl/transactions/bulk';
  static const String transactionsSummary = '$baseUrl/transactions/summary';
  static const String transactionsDaily = '$baseUrl/transactions/daily';

  // Inventory
  static const String inventory = '$baseUrl/inventory';
  static const String inventoryMoves = '$baseUrl/inventory/moves';
  static const String inventoryTotals = '$baseUrl/inventory/totals';

  // Subscription
  static const String subscription = '$baseUrl/subscription';
  static const String subscriptionPlan = '$baseUrl/subscription/plan';
  static const String subscriptionBilling = '$baseUrl/subscription/billing';
  static const String subscriptionTrial = '$baseUrl/subscription/trial';

  // Pension
  static const String pension = '$baseUrl/pension';
  static const String pensionContributions = '$baseUrl/pension/contributions';
  static const String pensionEnsureMonth = '$baseUrl/pension/ensure-month';

  // Notifications
  static const String notifications = '$baseUrl/notifications';
  static const String notificationsUnreadCount = '$baseUrl/notifications/unread-count';
  static const String notificationsReadAll = '$baseUrl/notifications/read-all';

  // Referrals
  static const String referralCode = '$baseUrl/referral/code';
  static const String referralStats = '$baseUrl/referral/stats';
  static const String referralShareLink = '$baseUrl/referral/share-link';

  // NLP
  static const String nlpTts = '$baseUrl/nlp/tts';
  static const String nlpTranslate = '$baseUrl/nlp/translate';
  static const String nlpAsr = '$baseUrl/nlp/asr';

  // Media
  static const String mediaUpload = '$baseUrl/media/upload';
  static const String media = '$baseUrl/media';

  // Admin
  static const String adminUsers = '$baseUrl/admin/users';
  static const String adminTransactions = '$baseUrl/admin/transactions';
  static const String adminInventory = '$baseUrl/admin/inventory';
  static const String adminStockMoves = '$baseUrl/admin/stock-moves';
  static const String adminExportTransactions = '$baseUrl/admin/export/transactions';
  static const String adminExportInventory = '$baseUrl/admin/export/inventory';
  static const String adminRoles = '$baseUrl/admin/roles';
  static const String adminStats = '$baseUrl/admin/stats';

  // Health
  static const String health = '$baseUrl/health';
}
