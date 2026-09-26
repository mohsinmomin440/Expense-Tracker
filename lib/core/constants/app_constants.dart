class AppConstants {
  AppConstants._();

  static const String appName = 'ExpenseFlow';
  static const String appVersion = '1.0.0';

  // Supported Currencies
  static const String defaultCurrencySymbol = '₹';
  static const String defaultCurrencyCode = 'INR';

  static const List<Map<String, String>> supportedCurrencies = [
    {'code': 'INR', 'symbol': '₹', 'name': 'Indian Rupee'},
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
    {'code': 'AED', 'symbol': 'د.إ', 'name': 'UAE Dirham'},
    {'code': 'SGD', 'symbol': 'S\$', 'name': 'Singapore Dollar'},
    {'code': 'CAD', 'symbol': 'C\$', 'name': 'Canadian Dollar'},
    {'code': 'AUD', 'symbol': 'A\$', 'name': 'Australian Dollar'},
    {'code': 'JPY', 'symbol': '¥', 'name': 'Japanese Yen'},
  ];

  // Payment Methods
  static const List<String> paymentMethods = [
    'Cash',
    'UPI',
    'Credit Card',
    'Debit Card',
    'Bank Transfer',
    'Wallet',
    'Other',
  ];

  // Storage Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyCurrencyCode = 'currency_code';
  static const String keyCurrencySymbol = 'currency_symbol';
  static const String keyAppLockEnabled = 'app_lock_enabled';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyPinCode = 'pin_code';
  static const String keyMonthlyBudget = 'monthly_budget';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyDailyReminder = 'daily_reminder';
  static const String keyBudgetAlerts = 'budget_alerts';
  static const String keyMonthlySummary = 'monthly_summary';
  static const String keyAutoLockOnBackground = 'auto_lock_background';
}
