import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/budget_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state_view.dart';
import 'add_budget_dialog.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const AddBudgetDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final progressList = ref.watch(budgetProgressListProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Budgets & Targets', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Budget',
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: progressList.isEmpty
          ? EmptyStateView(
              icon: Icons.savings_rounded,
              title: 'No budgets created',
              message: 'Set monthly or category budgets to maintain disciplined spending.',
              actionLabel: 'Create Budget',
              onAction: () => _showAddDialog(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: progressList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = progressList[index];
                final budget = item.budget;
                final percentage = item.percentage;
                final normalizedVal = (percentage / 100).clamp(0.0, 1.0);

                Color statusColor;
                String statusLabel;
                switch (item.status) {
                  case BudgetStatus.exceeded:
                    statusColor = AppColors.expense;
                    statusLabel = 'Exceeded';
                    break;
                  case BudgetStatus.nearLimit:
                    statusColor = AppColors.warning;
                    statusLabel = 'Near Limit';
                    break;
                  case BudgetStatus.normal:
                    statusColor = AppColors.accent;
                    statusLabel = 'On Track';
                    break;
                }

                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: item.status == BudgetStatus.exceeded
                          ? AppColors.expense.withAlpha(80)
                          : (isDark ? AppColors.borderDark : AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: budget.categoryColor != null
                                      ? Color(budget.categoryColor!).withAlpha(25)
                                      : AppColors.primary.withAlpha(25),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  budget.categoryIcon != null
                                      ? IconData(budget.categoryIcon!, fontFamily: 'MaterialIcons')
                                      : Icons.account_balance_wallet_rounded,
                                  color: budget.categoryColor != null
                                      ? Color(budget.categoryColor!)
                                      : (isDark ? AppColors.secondaryLight : AppColors.primary),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    budget.name,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${budget.period.name.toUpperCase()} TARGET',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          // Status Badge
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withAlpha(25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  size: 20,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AddBudgetDialog(existingBudget: budget),
                                    );
                                  } else if (action == 'delete') {
                                    final confirm = await ConfirmDialog.show(
                                      context,
                                      title: 'Delete Budget',
                                      message: 'Are you sure you want to remove the budget for ${budget.name}?',
                                      confirmText: 'Delete',
                                      isDestructive: true,
                                    );
                                    if (confirm) {
                                      await ref.read(budgetProvider.notifier).deleteBudget(budget.id);
                                      if (context.mounted) {
                                        AppSnackbars.showSuccess(context, 'Budget target removed.');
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
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Spent / Budget Values
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${CurrencyFormatter.format(item.spent, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)} / ${CurrencyFormatter.format(budget.amount, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(0)}% used',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Linear Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: normalizedVal,
                          minHeight: 8,
                          backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                          valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Remaining Text
                      Text(
                        item.remaining >= 0
                            ? '${CurrencyFormatter.format(item.remaining, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)} remaining'
                            : '${CurrencyFormatter.format(item.remaining.abs(), symbol: settings.currencySymbol, currencyCode: settings.currencyCode)} exceeded limit',
                        style: TextStyle(
                          fontSize: 12,
                          color: item.remaining >= 0
                              ? (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)
                              : AppColors.expense,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
