import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state_view.dart';
import 'add_recurring_dialog.dart';

class RecurringTransactionsScreen extends ConsumerWidget {
  const RecurringTransactionsScreen({super.key});

  void _showAddDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => const AddRecurringDialog());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recurringList = ref.watch(recurringProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Recurring Schedules', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Check Due Payments',
            onPressed: () async {
              final count = await ref.read(recurringProvider.notifier).checkAndProcessDue();
              if (context.mounted) {
                if (count > 0) {
                  AppSnackbars.showSuccess(context, 'Processed $count due recurring transactions!');
                } else {
                  AppSnackbars.showInfo(context, 'All recurring schedules are up to date.');
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Schedule',
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: recurringList.isEmpty
          ? EmptyStateView(
              icon: Icons.repeat_rounded,
              title: 'No recurring payments',
              message: 'Automate repetitive bills like subscriptions, house rent, EMIs, and monthly salaries.',
              actionLabel: 'Add Schedule',
              onAction: () => _showAddDialog(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: recurringList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = recurringList[index];
                final isIncome = item.type == TransactionType.income;
                final color = isIncome ? AppColors.income : AppColors.expense;
                final sign = isIncome ? '+' : '-';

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
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(item.categoryColor).withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          IconData(item.categoryIcon, fontFamily: 'MaterialIcons'),
                          color: Color(item.categoryColor),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.frequency.name.toUpperCase()} • Next: ${AppDateFormatter.formatShortDate(item.nextDueDate)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                            Text(
                              item.accountName,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$sign${CurrencyFormatter.format(item.amount, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          Switch.adaptive(
                            value: item.isActive,
                            activeTrackColor: AppColors.accent,
                            onChanged: (val) async {
                              await ref.read(recurringProvider.notifier).updateRecurring(
                                    item.copyWith(isActive: val),
                                  );
                            },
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
                              builder: (_) => AddRecurringDialog(existingItem: item),
                            );
                          } else if (action == 'delete') {
                            final confirmed = await ConfirmDialog.show(
                              context,
                              title: 'Delete Schedule',
                              message: 'Delete recurring schedule "${item.title}"?',
                              confirmText: 'Delete',
                              isDestructive: true,
                            );
                            if (confirmed) {
                              await ref.read(recurringProvider.notifier).deleteRecurring(item.id);
                              if (context.mounted) {
                                AppSnackbars.showSuccess(context, 'Schedule removed.');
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
    );
  }
}
