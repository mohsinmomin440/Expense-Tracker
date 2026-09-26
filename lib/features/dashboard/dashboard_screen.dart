import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../accounts/transfer_funds_dialog.dart';
import '../add_transaction/add_edit_transaction_screen.dart';
import '../budgets/budgets_screen.dart';
import '../transactions/transaction_detail_screen.dart';
import 'widgets/balance_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/recent_transactions_card.dart';
import 'widgets/spending_overview_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback onNavigateToTransactions;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTransactions,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Check and process due recurring transactions on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recurringProvider.notifier).checkAndProcessDue();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openAddTransaction(TransactionType initialType) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditTransactionScreen(initialType: initialType),
      ),
    );
  }

  void _openTransferDialog() {
    showDialog(
      context: context,
      builder: (_) => const TransferFundsDialog(),
    );
  }

  void _openScanReceipt() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddEditTransactionScreen(
          initialType: TransactionType.expense,
          autoTriggerScanner: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(transactionProvider.notifier).loadTransactions();
            await ref.read(recurringProvider.notifier).checkAndProcessDue();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Greeting, Date, Profile, Notification Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _getGreeting(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text('👋', style: TextStyle(fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppDateFormatter.formatDate(DateTime.now()),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Notification Icon with badge
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('All financial reminders & alerts are up to date.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: Stack(
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 24,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                              Positioned(
                                right: 2,
                                top: 2,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.expense,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        // User Avatar
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF172554), Color(0xFF0F766E)],
                            ),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'EF',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Main Balance Card
                BalanceCard(
                  currentBalance: summary.currentBalance,
                  income: summary.monthlyIncome,
                  expenses: summary.monthlyExpense,
                  percentageChange: summary.expensePercentageChange,
                  currencySymbol: settings.currencySymbol,
                  currencyCode: settings.currencyCode,
                ),
                const SizedBox(height: 20),

                // Quick Action Buttons
                QuickActions(
                  onAddExpense: () => _openAddTransaction(TransactionType.expense),
                  onAddIncome: () => _openAddTransaction(TransactionType.income),
                  onTransfer: _openTransferDialog,
                  onScanReceipt: _openScanReceipt,
                ),
                const SizedBox(height: 20),

                // Spending Overview Card
                SpendingOverviewCard(
                  totalSpent: summary.monthlyExpense,
                  totalBudget: settings.monthlyBudget,
                  percentageUsed: settings.monthlyBudget > 0
                      ? (summary.monthlyExpense / settings.monthlyBudget) * 100
                      : 0.0,
                  currencySymbol: settings.currencySymbol,
                  currencyCode: settings.currencyCode,
                  onManageBudget: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BudgetsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Recent Transactions Card
                RecentTransactionsCard(
                  transactions: summary.recentTransactions,
                  currencySymbol: settings.currencySymbol,
                  currencyCode: settings.currencyCode,
                  onViewAll: widget.onNavigateToTransactions,
                  onTransactionTap: (tx) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TransactionDetailScreen(transaction: tx),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
