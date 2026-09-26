import 'dart:io';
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
import '../add_transaction/add_edit_transaction_screen.dart';

class TransactionDetailScreen extends ConsumerWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);

    final isIncome = transaction.type == TransactionType.income;
    final isExpense = transaction.type == TransactionType.expense;

    final typeColor = isIncome
        ? AppColors.income
        : (isExpense ? AppColors.expense : const Color(0xFF3B82F6));
    final sign = isIncome ? '+' : (isExpense ? '-' : '');

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Transaction Details', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            tooltip: 'Duplicate',
            onPressed: () async {
              await ref.read(transactionProvider.notifier).duplicateTransaction(transaction);
              if (context.mounted) {
                AppSnackbars.showSuccess(context, 'Transaction duplicated!');
                Navigator.of(context).pop();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Edit',
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => AddEditTransactionScreen(existingTransaction: transaction),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
            tooltip: 'Delete',
            onPressed: () async {
              final confirmed = await ConfirmDialog.show(
                context,
                title: 'Delete Transaction',
                message: 'Are you sure you want to permanently delete this transaction? This will reverse the account balance adjustment.',
                confirmText: 'Delete',
                isDestructive: true,
              );
              if (confirmed) {
                await ref.read(transactionProvider.notifier).deleteTransaction(transaction);
                if (context.mounted) {
                  AppSnackbars.showSuccess(context, 'Transaction deleted.');
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Amount Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Color(transaction.categoryColor).withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      transaction.icon,
                      color: Color(transaction.categoryColor),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$sign${CurrencyFormatter.format(transaction.amount, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: typeColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    transaction.note.isNotEmpty ? transaction.note : transaction.categoryName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: typeColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      transaction.type.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: typeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Metadata Detail Table
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                children: [
                  _buildDetailRow(context, 'Category', transaction.categoryName, isDark),
                  const Divider(height: 1),
                  _buildDetailRow(context, 'Account', transaction.accountName, isDark),
                  if (transaction.toAccountName != null) ...[
                    const Divider(height: 1),
                    _buildDetailRow(context, 'Destination Account', transaction.toAccountName!, isDark),
                  ],
                  const Divider(height: 1),
                  _buildDetailRow(context, 'Payment Method', transaction.paymentMethod, isDark),
                  const Divider(height: 1),
                  _buildDetailRow(context, 'Date & Time', AppDateFormatter.formatDateTime(transaction.date), isDark),
                  if (transaction.note.isNotEmpty) ...[
                    const Divider(height: 1),
                    _buildDetailRow(context, 'Note / Description', transaction.note, isDark),
                  ],
                  if (transaction.recurringTransactionId != null) ...[
                    const Divider(height: 1),
                    _buildDetailRow(context, 'Recurring Status', 'Auto Scheduled', isDark),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Receipt Photo if attached
            if (transaction.receiptPath != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attached Receipt',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(transaction.receiptPath!),
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: Text('Receipt image not found.')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
