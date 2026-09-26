import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_settings_model.dart';

class SettingsRepository {
  Future<UserSettingsModel> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final themeStr = prefs.getString(AppConstants.keyThemeMode) ?? 'system';
    final themeMode = _themeFromString(themeStr);

    final currencyCode = prefs.getString(AppConstants.keyCurrencyCode) ?? AppConstants.defaultCurrencyCode;
    final currencySymbol = prefs.getString(AppConstants.keyCurrencySymbol) ?? AppConstants.defaultCurrencySymbol;

    final appLock = prefs.getBool(AppConstants.keyAppLockEnabled) ?? false;
    final biometric = prefs.getBool(AppConstants.keyBiometricEnabled) ?? false;
    final pin = prefs.getString(AppConstants.keyPinCode);

    final budget = prefs.getDouble(AppConstants.keyMonthlyBudget) ?? 50000.0;
    final onboarding = prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;

    final daily = prefs.getBool(AppConstants.keyDailyReminder) ?? true;
    final alerts = prefs.getBool(AppConstants.keyBudgetAlerts) ?? true;
    final summary = prefs.getBool(AppConstants.keyMonthlySummary) ?? true;
    final autoLock = prefs.getBool(AppConstants.keyAutoLockOnBackground) ?? true;

    return UserSettingsModel(
      themeMode: themeMode,
      currencyCode: currencyCode,
      currencySymbol: currencySymbol,
      appLockEnabled: appLock,
      biometricEnabled: biometric,
      pinCode: pin,
      monthlyBudget: budget,
      onboardingCompleted: onboarding,
      dailyReminderEnabled: daily,
      budgetAlertsEnabled: alerts,
      monthlySummaryEnabled: summary,
      autoLockOnBackground: autoLock,
    );
  }

  Future<void> saveSettings(UserSettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(AppConstants.keyThemeMode, settings.themeMode.name);
    await prefs.setString(AppConstants.keyCurrencyCode, settings.currencyCode);
    await prefs.setString(AppConstants.keyCurrencySymbol, settings.currencySymbol);
    await prefs.setBool(AppConstants.keyAppLockEnabled, settings.appLockEnabled);
    await prefs.setBool(AppConstants.keyBiometricEnabled, settings.biometricEnabled);

    if (settings.pinCode != null) {
      await prefs.setString(AppConstants.keyPinCode, settings.pinCode!);
    } else {
      await prefs.remove(AppConstants.keyPinCode);
    }

    await prefs.setDouble(AppConstants.keyMonthlyBudget, settings.monthlyBudget);
    await prefs.setBool(AppConstants.keyOnboardingCompleted, settings.onboardingCompleted);
    await prefs.setBool(AppConstants.keyDailyReminder, settings.dailyReminderEnabled);
    await prefs.setBool(AppConstants.keyBudgetAlerts, settings.budgetAlertsEnabled);
    await prefs.setBool(AppConstants.keyMonthlySummary, settings.monthlySummaryEnabled);
    await prefs.setBool(AppConstants.keyAutoLockOnBackground, settings.autoLockOnBackground);
  }

  ThemeMode _themeFromString(String str) {
    switch (str.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
