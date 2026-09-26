import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/account_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';
import '../../widgets/confirm_dialog.dart';
import 'add_account_dialog.dart';
import 'transfer_funds_dialog.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accounts = ref.watch(accountProvider);
    final netBalance = ref.watch(totalNetBalanceProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Accounts & Wallets', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: 'Transfer Funds',
            onPressed: () {
              showDialog(context: context, builder: (_) => const TransferFundsDialog());
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Account',
            onPressed: () {
              showDialog(context: context, builder: (_) => const AddAccountDialog());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Net Worth Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF134E4A), Color(0xFF0F172A)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Net Worth',
                    style: TextStyle(
                      color: Color(0xFFCCFBF1),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(
                      netBalance,
                      symbol: settings.currencySymbol,
                      currencyCode: settings.currencyCode,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Across ${accounts.length} linked accounts & liabilities',
                    style: const TextStyle(color: Color(0xFF99F6E4), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Accounts',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                TextButton.icon(
                  onPressed: () {
                    showDialog(context: context, builder: (_) => const TransferFundsDialog());
                  },
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text('Transfer'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Accounts List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: accounts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final acc = accounts[index];
                final isNegative = acc.balance < 0;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Color(acc.colorHex).withAlpha(25),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(acc.icon, color: Color(acc.colorHex), size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              acc.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              acc.type.displayName,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.format(
                              acc.balance,
                              symbol: settings.currencySymbol,
                              currencyCode: settings.currencyCode,
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isNegative ? AppColors.expense : (isDark ? Colors.white : AppColors.textPrimaryLight),
                            ),
                          ),
                          if (isNegative)
                            const Text(
                              'Liability / Due',
                              style: TextStyle(fontSize: 10, color: AppColors.expense, fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert_rounded,
                          size: 18,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                        onSelected: (action) async {
                          if (action == 'edit') {
                            showDialog(
                              context: context,
                              builder: (_) => AddAccountDialog(existingAccount: acc),
                            );
                          } else if (action == 'delete') {
                            final confirmed = await ConfirmDialog.show(
                              context,
                              title: 'Delete Account',
                              message: 'Delete "${acc.name}"? Transactions linked to this account will remain in logs.',
                              confirmText: 'Delete',
                              isDestructive: true,
                            );
                            if (confirmed) {
                              await ref.read(accountProvider.notifier).deleteAccount(acc.id);
                              if (context.mounted) {
                                AppSnackbars.showSuccess(context, 'Account deleted.');
                              }
                            }
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete', style: TextStyle(color: AppColors.expense)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
