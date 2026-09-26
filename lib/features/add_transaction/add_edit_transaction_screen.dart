import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/account_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/recurring_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_snackbars.dart';
import 'widgets/account_selector.dart';
import 'widgets/category_selector.dart';
import 'widgets/receipt_scanner_sheet.dart';

class AddEditTransactionScreen extends ConsumerStatefulWidget {
  final TransactionModel? existingTransaction;
  final TransactionType initialType;
  final bool autoTriggerScanner;

  const AddEditTransactionScreen({
    super.key,
    this.existingTransaction,
    this.initialType = TransactionType.expense,
    this.autoTriggerScanner = false,
  });

  @override
  ConsumerState<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends ConsumerState<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late TransactionType _selectedType;
  CategoryModel? _selectedCategory;
  AccountModel? _selectedAccount;
  AccountModel? _selectedToAccount; // For transfers
  String _selectedPaymentMethod = 'UPI';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  bool _isRecurring = false;
  RecurrenceFrequency _recurringFrequency = RecurrenceFrequency.monthly;
  String? _receiptImagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.existingTransaction?.type ?? widget.initialType;

    if (widget.existingTransaction != null) {
      final tx = widget.existingTransaction!;
      _amountController.text = tx.amount % 1 == 0
          ? tx.amount.toInt().toString()
          : tx.amount.toStringAsFixed(2);
      _noteController.text = tx.note;
      _selectedPaymentMethod = tx.paymentMethod;
      _selectedDate = tx.date;
      _selectedTime = TimeOfDay.fromDateTime(tx.date);
      _receiptImagePath = tx.receiptPath;
    }

    if (widget.autoTriggerScanner) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openReceiptScanner());
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _openReceiptScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReceiptScannerSheet(
        onReceiptParsed: (parsed) {
          setState(() {
            _receiptImagePath = parsed.imagePath;
            if (parsed.detectedAmount != null) {
              _amountController.text = parsed.detectedAmount!.toInt().toString();
            }
            if (parsed.detectedMerchant != null) {
              _noteController.text = parsed.detectedMerchant!;
            }
            if (parsed.detectedDate != null) {
              _selectedDate = parsed.detectedDate!;
            }
          });
          AppSnackbars.showSuccess(context, 'Receipt analyzed! Review fields before saving.');
        },
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackbars.showError(context, 'Please enter a valid amount.');
      return;
    }

    if (_selectedType != TransactionType.transfer && _selectedCategory == null) {
      AppSnackbars.showError(context, 'Please select a category.');
      return;
    }

    if (_selectedAccount == null) {
      AppSnackbars.showError(context, 'Please select an account.');
      return;
    }

    if (_selectedType == TransactionType.transfer) {
      if (_selectedToAccount == null) {
        AppSnackbars.showError(context, 'Please select the destination account.');
        return;
      }
      if (_selectedAccount!.id == _selectedToAccount!.id) {
        AppSnackbars.showError(context, 'From and To accounts cannot be identical.');
        return;
      }
    }

    setState(() => _isSaving = true);
    HapticFeedback.lightImpact();

    try {
      final combinedDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final now = DateTime.now();
      final uuid = const Uuid();

      final category = _selectedType == TransactionType.transfer
          ? CategoryModel(
              id: 'cat_transfer',
              name: 'Transfer',
              type: CategoryType.expense,
              iconCodePoint: Icons.swap_horiz.codePoint,
              colorHex: 0xFF3B82F6,
            )
          : _selectedCategory!;

      final transaction = TransactionModel(
        id: widget.existingTransaction?.id ?? 'tx_${uuid.v4().substring(0, 8)}',
        type: _selectedType,
        amount: amount,
        categoryId: category.id,
        categoryName: category.name,
        categoryIcon: category.iconCodePoint,
        categoryColor: category.colorHex,
        accountId: _selectedAccount!.id,
        accountName: _selectedAccount!.name,
        toAccountId: _selectedType == TransactionType.transfer ? _selectedToAccount?.id : null,
        toAccountName: _selectedType == TransactionType.transfer ? _selectedToAccount?.name : null,
        paymentMethod: _selectedPaymentMethod,
        note: _noteController.text.trim(),
        date: combinedDateTime,
        createdAt: widget.existingTransaction?.createdAt ?? now,
        updatedAt: now,
        receiptPath: _receiptImagePath,
        recurringTransactionId: widget.existingTransaction?.recurringTransactionId,
      );

      final txNotifier = ref.read(transactionProvider.notifier);

      if (widget.existingTransaction != null) {
        await txNotifier.updateTransaction(widget.existingTransaction!, transaction);
        if (mounted) {
          AppSnackbars.showSuccess(context, 'Transaction updated successfully!');
        }
      } else {
        await txNotifier.addTransaction(transaction);

        // If recurring is enabled, also create recurring schedule
        if (_isRecurring) {
          final recurringModel = RecurringTransactionModel(
            id: 'rec_${uuid.v4().substring(0, 8)}',
            title: transaction.note.isNotEmpty ? transaction.note : transaction.categoryName,
            amount: transaction.amount,
            type: transaction.type,
            categoryId: transaction.categoryId,
            categoryName: transaction.categoryName,
            categoryIcon: transaction.categoryIcon,
            categoryColor: transaction.categoryColor,
            accountId: transaction.accountId,
            accountName: transaction.accountName,
            paymentMethod: transaction.paymentMethod,
            frequency: _recurringFrequency,
            startDate: combinedDateTime,
            nextDueDate: combinedDateTime.add(const Duration(days: 30)),
            lastCreatedDate: combinedDateTime,
          );
          await ref.read(recurringProvider.notifier).addRecurring(recurringModel);
        }

        if (mounted) {
          AppSnackbars.showSuccess(context, 'Transaction recorded successfully!');
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        AppSnackbars.showError(context, 'Error saving transaction: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final expenseCategories = ref.watch(expenseCategoriesProvider);
    final incomeCategories = ref.watch(incomeCategoriesProvider);
    final accounts = ref.watch(accountProvider);

    // Initial account selection fallback
    if (_selectedAccount == null && accounts.isNotEmpty) {
      if (widget.existingTransaction != null) {
        _selectedAccount = accounts.firstWhere(
          (a) => a.id == widget.existingTransaction!.accountId,
          orElse: () => accounts.first,
        );
      } else {
        _selectedAccount = accounts.first;
      }
    }

    if (_selectedToAccount == null && accounts.length > 1) {
      if (widget.existingTransaction?.toAccountId != null) {
        _selectedToAccount = accounts.firstWhere(
          (a) => a.id == widget.existingTransaction!.toAccountId,
          orElse: () => accounts[1],
        );
      } else {
        _selectedToAccount = accounts.length > 1 ? accounts[1] : accounts.first;
      }
    }

    final activeCategories = _selectedType == TransactionType.income
        ? incomeCategories
        : expenseCategories;

    if (_selectedCategory == null && activeCategories.isNotEmpty) {
      if (widget.existingTransaction != null) {
        _selectedCategory = activeCategories.firstWhere(
          (c) => c.id == widget.existingTransaction!.categoryId,
          orElse: () => activeCategories.first,
        );
      } else {
        _selectedCategory = activeCategories.first;
      }
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          widget.existingTransaction != null ? 'Edit Transaction' : 'Add Transaction',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner_rounded),
            tooltip: 'Scan Receipt',
            onPressed: _openReceiptScanner,
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Transaction Type Segmented Toggle
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      _buildTypeSegment(TransactionType.expense, 'Expense', AppColors.expense, isDark),
                      _buildTypeSegment(TransactionType.income, 'Income', AppColors.income, isDark),
                      _buildTypeSegment(TransactionType.transfer, 'Transfer', const Color(0xFF3B82F6), isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Large Numeric Amount Input
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Amount (${settings.currencyCode})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            settings.currencySymbol,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: _getTypeColor(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IntrinsicWidth(
                            child: TextFormField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              autofocus: widget.existingTransaction == null,
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: _getTypeColor(),
                                letterSpacing: -0.5,
                              ),
                              decoration: const InputDecoration(
                                hintText: '0',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Required';
                                }
                                if (double.tryParse(val.trim()) == null) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Category Selection (Hidden during Transfer)
                if (_selectedType != TransactionType.transfer) ...[
                  const Text(
                    'Select Category',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  CategorySelector(
                    categories: activeCategories,
                    selectedCategoryId: _selectedCategory?.id,
                    onSelect: (cat) => setState(() => _selectedCategory = cat),
                  ),
                  const SizedBox(height: 20),
                ],

                // Account Selection
                Text(
                  _selectedType == TransactionType.transfer ? 'From Account' : 'Account',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                AccountSelector(
                  accounts: accounts,
                  selectedAccountId: _selectedAccount?.id,
                  currencySymbol: settings.currencySymbol,
                  currencyCode: settings.currencyCode,
                  onSelect: (acc) => setState(() => _selectedAccount = acc),
                ),
                const SizedBox(height: 20),

                // Destination Account Selection (For Transfer)
                if (_selectedType == TransactionType.transfer) ...[
                  const Text(
                    'To Account (Destination)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  AccountSelector(
                    accounts: accounts,
                    selectedAccountId: _selectedToAccount?.id,
                    currencySymbol: settings.currencySymbol,
                    currencyCode: settings.currencyCode,
                    onSelect: (acc) => setState(() => _selectedToAccount = acc),
                  ),
                  const SizedBox(height: 20),
                ],

                // Payment Method & Date/Time Row
                Row(
                  children: [
                    // Payment Method Dropdown
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Payment Method',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedPaymentMethod,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: AppConstants.paymentMethods.map((m) {
                              return DropdownMenuItem<String>(
                                value: m,
                                child: Text(m, style: const TextStyle(fontSize: 13)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedPaymentMethod = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Date & Time Selectors
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date & Time',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: _selectDate,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isDark ? AppColors.cardDark : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded, size: 14),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            AppDateFormatter.formatShortDate(_selectedDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: _selectTime,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.cardDark : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.access_time_rounded, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        _selectedTime.format(context),
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Note / Merchant Input
                const Text(
                  'Merchant / Note',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Starbucks Coffee, Monthly Salary, Rent',
                    prefixIcon: Icon(Icons.edit_note_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 20),

                // Receipt Attachment Preview
                if (_receiptImagePath != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Attached Receipt',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _receiptImagePath = null),
                        icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.expense),
                        label: const Text('Remove', style: TextStyle(fontSize: 12, color: AppColors.expense)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : const Color(0xFFF1F5F9),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                      ),
                      child: Image.file(
                        File(_receiptImagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(Icons.broken_image, size: 40),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Recurring Transaction Switch (For new entries)
                if (widget.existingTransaction == null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Recurring Transaction', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            'Automatically logs this on schedule',
                            style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                          value: _isRecurring,
                          activeTrackColor: AppColors.accent,
                          onChanged: (val) => setState(() => _isRecurring = val),
                        ),
                        if (_isRecurring) ...[
                          const Divider(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Frequency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                              DropdownButton<RecurrenceFrequency>(
                                value: _recurringFrequency,
                                underline: const SizedBox(),
                                items: RecurrenceFrequency.values.map((f) {
                                  return DropdownMenuItem(
                                    value: f,
                                    child: Text(f.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _recurringFrequency = val);
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Large Save Transaction Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getTypeColor(),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            widget.existingTransaction != null ? 'Update Transaction' : 'Save Transaction',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor() {
    switch (_selectedType) {
      case TransactionType.expense:
        return AppColors.expense;
      case TransactionType.income:
        return AppColors.income;
      case TransactionType.transfer:
        return const Color(0xFF3B82F6);
    }
  }

  Widget _buildTypeSegment(TransactionType type, String label, Color color, bool isDark) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedType = type;
            _selectedCategory = null; // Re-evaluates based on active list
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? (isDark ? AppColors.cardDark : Colors.white) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 50 : 15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? Colors.white : AppColors.textPrimaryLight)
                      : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
