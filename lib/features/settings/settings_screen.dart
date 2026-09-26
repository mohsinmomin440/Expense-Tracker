import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/biometric_service.dart';
import '../../core/services/notification_service.dart';
import '../../data/database/app_database.dart';
import '../../providers/account_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_snackbars.dart';
import '../../widgets/confirm_dialog.dart';
import '../reports/reports_screen.dart';
import 'set_pin_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showCurrencyPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Currency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: AppConstants.supportedCurrencies.length,
                  separatorBuilder: (ctx, index) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final c = AppConstants.supportedCurrencies[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(c['symbol']!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      title: Text('${c['code']} - ${c['name']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () {
                        ref.read(settingsProvider.notifier).updateCurrency(c['code']!, c['symbol']!);
                        Navigator.of(context).pop();
                        AppSnackbars.showSuccess(context, 'Currency changed to ${c['code']}');
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _backupData(BuildContext context) async {
    try {
      final jsonStr = await AppDatabase().exportBackupJson();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/ExpenseFlow_Backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonStr);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'ExpenseFlow Data Backup',
        ),
      );
      if (context.mounted) AppSnackbars.showSuccess(context, 'Backup generated.');
    } catch (e) {
      if (context.mounted) AppSnackbars.showError(context, 'Backup failed: $e');
    }
  }

  void _loadDemoData(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Load Realistic Demo Data',
      message: 'This will seed sample transactions (Salary, Rent, Groceries, Shopping, Fuel), budgets, and recurring schedules for testing.',
      confirmText: 'Load Demo Data',
    );

    if (confirmed) {
      final db = await AppDatabase().database;
      await AppDatabase().seedDemoData(db);

      await ref.read(transactionProvider.notifier).loadTransactions();
      await ref.read(accountProvider.notifier).loadAccounts();
      await ref.read(budgetProvider.notifier).loadBudgets();
      await ref.read(recurringProvider.notifier).loadRecurring();

      if (context.mounted) AppSnackbars.showSuccess(context, 'Realistic demo data loaded successfully!');
    }
  }

  void _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Clear All Financial Data',
      message: 'Are you sure you want to permanently erase all transactions, budgets, and recurring schedules? This cannot be undone.',
      confirmText: 'Clear All Data',
      isDestructive: true,
    );

    if (confirmed) {
      await AppDatabase().clearAllUserData();
      await ref.read(transactionProvider.notifier).loadTransactions();
      await ref.read(budgetProvider.notifier).loadBudgets();
      await ref.read(recurringProvider.notifier).loadRecurring();

      if (context.mounted) AppSnackbars.showSuccess(context, 'All user data cleared.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // Section: Appearance
          _buildSectionHeader('Appearance', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              _buildListTile(
                icon: Icons.palette_outlined,
                title: 'Theme Mode',
                subtitle: settings.themeMode == ThemeMode.system
                    ? 'System Default'
                    : (settings.themeMode == ThemeMode.dark ? 'Dark Mode' : 'Light Mode'),
                trailing: DropdownButton<ThemeMode>(
                  value: settings.themeMode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                  ],
                  onChanged: (val) {
                    if (val != null) settingsNotifier.updateThemeMode(val);
                  },
                ),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.currency_exchange_rounded,
                title: 'Currency',
                subtitle: '${settings.currencySymbol} - ${settings.currencyCode}',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showCurrencyPicker(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Notifications
          _buildSectionHeader('Notifications & Reminders', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                secondary: const Icon(Icons.alarm_rounded, color: AppColors.secondary),
                title: const Text('Daily Expense Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Daily reminder to log spending', style: TextStyle(fontSize: 12)),
                value: settings.dailyReminderEnabled,
                activeTrackColor: AppColors.accent,
                onChanged: (val) {
                  settingsNotifier.updateNotifications(dailyReminder: val);
                  if (val) NotificationService().showNotification(id: 1, title: 'ExpenseFlow Reminder', body: 'Don\'t forget to record your daily spending!');
                },
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                secondary: const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                title: const Text('Budget Threshold Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Alert when spending reaches 75% or 100%', style: TextStyle(fontSize: 12)),
                value: settings.budgetAlertsEnabled,
                activeTrackColor: AppColors.accent,
                onChanged: (val) => settingsNotifier.updateNotifications(budgetAlerts: val),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                secondary: const Icon(Icons.pie_chart_outline_rounded, color: AppColors.primaryLight),
                title: const Text('Monthly Summary Recap', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Receive month-end financial highlights', style: TextStyle(fontSize: 12)),
                value: settings.monthlySummaryEnabled,
                activeTrackColor: AppColors.accent,
                onChanged: (val) => settingsNotifier.updateNotifications(monthlySummary: val),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Security & Privacy
          _buildSectionHeader('Security & App Lock', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                secondary: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                title: const Text('App Lock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Require PIN to open ExpenseFlow', style: TextStyle(fontSize: 12)),
                value: settings.appLockEnabled,
                activeTrackColor: AppColors.accent,
                onChanged: (val) {
                  if (val && settings.pinCode == null) {
                    showDialog(
                      context: context,
                      builder: (_) => SetPinDialog(
                        onPinSet: (pin) {
                          settingsNotifier.setAppLock(enabled: true, pinCode: pin);
                          AppSnackbars.showSuccess(context, 'App Lock activated with PIN!');
                        },
                      ),
                    );
                  } else {
                    settingsNotifier.setAppLock(enabled: val);
                  }
                },
              ),
              if (settings.appLockEnabled) ...[
                const Divider(height: 1),
                _buildListTile(
                  icon: Icons.pin_rounded,
                  title: 'Change PIN',
                  subtitle: 'Update your 4-digit security code',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => SetPinDialog(
                        onPinSet: (pin) {
                          settingsNotifier.setAppLock(enabled: true, pinCode: pin);
                          AppSnackbars.showSuccess(context, 'Security PIN changed!');
                        },
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  secondary: const Icon(Icons.fingerprint_rounded, color: AppColors.accent),
                  title: const Text('Biometric Authentication', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Unlock using fingerprint or Face ID', style: TextStyle(fontSize: 12)),
                  value: settings.biometricEnabled,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) async {
                    if (val) {
                      final available = await BiometricService().isBiometricsAvailable();
                      if (!available) {
                        if (context.mounted) AppSnackbars.showError(context, 'Biometrics not supported or enrolled on this device.');
                        return;
                      }
                    }
                    settingsNotifier.setAppLock(enabled: true, biometric: val);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  secondary: const Icon(Icons.sync_lock_rounded, color: AppColors.secondary),
                  title: const Text('Auto-Lock on Background', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Lock immediately when switching apps', style: TextStyle(fontSize: 12)),
                  value: settings.autoLockOnBackground,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) => settingsNotifier.toggleAutoLock(val),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),

          // Section: Data & Backup
          _buildSectionHeader('Data Management', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              _buildListTile(
                icon: Icons.ios_share_rounded,
                title: 'Export Reports (PDF / CSV)',
                subtitle: 'Generate statements and tax spreadsheets',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen()));
                },
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.cloud_upload_outlined,
                title: 'Backup Data (JSON)',
                subtitle: 'Export complete encrypted offline database',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _backupData(context),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.dataset_rounded,
                title: 'Load Realistic Demo Data',
                subtitle: 'Populate sample transactions, budgets & recurring',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _loadDemoData(context, ref),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.delete_forever_rounded,
                title: 'Clear All Data',
                subtitle: 'Erase all transactions and start fresh',
                titleColor: AppColors.expense,
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.expense),
                onTap: () => _clearAllData(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: About
          _buildSectionHeader('About ExpenseFlow', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              _buildListTile(
                icon: Icons.info_outline_rounded,
                title: 'App Version',
                subtitle: 'Version ${AppConstants.appVersion} • Production Build',
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: '100% offline-first. Your data never leaves your device.',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'ExpenseFlow',
                    applicationVersion: '1.0.0',
                    applicationIcon: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 48,
                        height: 48,
                      ),
                    ),
                    applicationLegalese: '© 2026 ExpenseFlow Fintech. Offline-first privacy.',
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required bool isDark, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? AppColors.primary, size: 22),
      title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
