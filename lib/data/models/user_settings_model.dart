import 'package:flutter/material.dart';

class UserSettingsModel {
  final ThemeMode themeMode;
  final String currencyCode;
  final String currencySymbol;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final String? pinCode;
  final double monthlyBudget;
  final bool onboardingCompleted;
  final bool dailyReminderEnabled;
  final bool budgetAlertsEnabled;
  final bool monthlySummaryEnabled;
  final bool autoLockOnBackground;

  UserSettingsModel({
    this.themeMode = ThemeMode.system,
    this.currencyCode = 'INR',
    this.currencySymbol = '₹',
    this.appLockEnabled = false,
    this.biometricEnabled = false,
    this.pinCode,
    this.monthlyBudget = 50000.0,
    this.onboardingCompleted = false,
    this.dailyReminderEnabled = true,
    this.budgetAlertsEnabled = true,
    this.monthlySummaryEnabled = true,
    this.autoLockOnBackground = true,
  });

  UserSettingsModel copyWith({
    ThemeMode? themeMode,
    String? currencyCode,
    String? currencySymbol,
    bool? appLockEnabled,
    bool? biometricEnabled,
    String? pinCode,
    double? monthlyBudget,
    bool? onboardingCompleted,
    bool? dailyReminderEnabled,
    bool? budgetAlertsEnabled,
    bool? monthlySummaryEnabled,
    bool? autoLockOnBackground,
  }) {
    return UserSettingsModel(
      themeMode: themeMode ?? this.themeMode,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      pinCode: pinCode ?? this.pinCode,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      monthlySummaryEnabled: monthlySummaryEnabled ?? this.monthlySummaryEnabled,
      autoLockOnBackground: autoLockOnBackground ?? this.autoLockOnBackground,
    );
  }
}
