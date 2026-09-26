import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_snackbars.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../add_transaction/add_edit_transaction_screen.dart';
import 'transaction_detail_screen.dart';
import 'widgets/transaction_filter_sheet.dart';
import 'widgets/transaction_item_tile.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFiltersSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TransactionFilterSheet(),
    );
  }

  void _deleteTx(TransactionModel tx) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Transaction',
      message: 'Are you sure you want to delete "${tx.note.isNotEmpty ? tx.note : tx.categoryName}"? This will reverse the account balance adjustment.',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (confirmed) {
      await ref.read(transactionProvider.notifier).deleteTransaction(tx);
      if (mounted) {
        AppSnackbars.showSuccess(context, 'Transaction removed.');
      }
    }
  }

  void _duplicateTx(TransactionModel tx) async {
    await ref.read(transactionProvider.notifier).duplicateTransaction(tx);
    if (mounted) {
      AppSnackbars.showSuccess(context, 'Transaction duplicated.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final filter = ref.watch(transactionFilterProvider);
    final groupedList = ref.watch(groupedTransactionsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search merchant, note, amount...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (val) {
                  ref.read(transactionFilterProvider.notifier).setSearchQuery(val);
                },
              )
            : const Text(
                'Transactions',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  ref.read(transactionFilterProvider.notifier).setSearchQuery('');
                  _isSearching = false;
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.tune_rounded),
                if (filter.hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'Filter',
            onPressed: _openFiltersSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Pills Bar (All, Expenses, Income, Transfers)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTypePill(null, 'All', isDark, filter.type == null),
                  const SizedBox(width: 8),
                  _buildTypePill(TransactionType.expense, 'Expenses', isDark, filter.type == TransactionType.expense),
                  const SizedBox(width: 8),
                  _buildTypePill(TransactionType.income, 'Income', isDark, filter.type == TransactionType.income),
                  const SizedBox(width: 8),
                  _buildTypePill(TransactionType.transfer, 'Transfers', isDark, filter.type == TransactionType.transfer),
                ],
              ),
            ),
          ),

          // Main Transaction List or Empty State
          Expanded(
            child: groupedList.isEmpty
                ? EmptyStateView(
                    icon: Icons.receipt_long_rounded,
                    title: 'No transactions yet',
                    message: filter.hasActiveFilters
                        ? 'No transactions matched your search or filters.'
                        : 'Start tracking your spending by adding your first expense.',
                    actionLabel: filter.hasActiveFilters ? null : 'Add Expense',
                    onAction: filter.hasActiveFilters
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AddEditTransactionScreen(
                                  initialType: TransactionType.expense,
                                ),
                              ),
                            );
                          },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: groupedList.length,
                    itemBuilder: (context, index) {
                      final group = groupedList[index];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date Group Header
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppDateFormatter.getRelativeDateString(group.date),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                // Daily Summary
                                if (group.dailyTotalExpense > 0)
                                  Text(
                                    '-${CurrencyFormatter.format(group.dailyTotalExpense, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.expense,
                                    ),
                                  )
                                else if (group.dailyTotalIncome > 0)
                                  Text(
                                    '+${CurrencyFormatter.format(group.dailyTotalIncome, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.income,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Transaction Tiles in Group
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.cardDark : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: group.transactions.length,
                                separatorBuilder: (context, index) => Divider(
                                  height: 1,
                                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                ),
                                itemBuilder: (context, txIdx) {
                                  final tx = group.transactions[txIdx];
                                  return TransactionItemTile(
                                    transaction: tx,
                                    currencySymbol: settings.currencySymbol,
                                    currencyCode: settings.currencyCode,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => TransactionDetailScreen(transaction: tx),
                                        ),
                                      );
                                    },
                                    onEdit: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AddEditTransactionScreen(existingTransaction: tx),
                                        ),
                                      );
                                    },
                                    onDuplicate: () => _duplicateTx(tx),
                                    onDelete: () => _deleteTx(tx),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypePill(TransactionType? type, String label, bool isDark, bool isSelected) {
    return GestureDetector(
      onTap: () {
        ref.read(transactionFilterProvider.notifier).setType(type);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.secondaryLight : AppColors.primary)
              : (isDark ? AppColors.cardDark : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          ),
        ),
      ),
    );
  }
}
