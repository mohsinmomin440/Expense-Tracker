import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_settings_model.dart';
import '../data/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class SettingsNotifier extends StateNotifier<UserSettingsModel> {
  final SettingsRepository _repo;

  SettingsNotifier(this._repo) : super(UserSettingsModel()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final loaded = await _repo.loadSettings();
    state = loaded;
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final updated = state.copyWith(themeMode: mode);
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> updateCurrency(String code, String symbol) async {
    final updated = state.copyWith(currencyCode: code, currencySymbol: symbol);
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> updateMonthlyBudget(double budget) async {
    final updated = state.copyWith(monthlyBudget: budget);
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> setAppLock({required bool enabled, String? pinCode, bool biometric = false}) async {
    final updated = state.copyWith(
      appLockEnabled: enabled,
      pinCode: pinCode ?? state.pinCode,
      biometricEnabled: biometric,
    );
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> completeOnboarding() async {
    final updated = state.copyWith(onboardingCompleted: true);
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> updateNotifications({
    bool? dailyReminder,
    bool? budgetAlerts,
    bool? monthlySummary,
  }) async {
    final updated = state.copyWith(
      dailyReminderEnabled: dailyReminder ?? state.dailyReminderEnabled,
      budgetAlertsEnabled: budgetAlerts ?? state.budgetAlertsEnabled,
      monthlySummaryEnabled: monthlySummary ?? state.monthlySummaryEnabled,
    );
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> toggleAutoLock(bool value) async {
    final updated = state.copyWith(autoLockOnBackground: value);
    state = updated;
    await _repo.saveSettings(updated);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, UserSettingsModel>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
