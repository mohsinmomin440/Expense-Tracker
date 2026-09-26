import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/account_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/recurring_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';

class AddRecurringDialog extends ConsumerStatefulWidget {
  final RecurringTransactionModel? existingItem;

  const AddRecurringDialog({super.key, this.existingItem});

  @override
  ConsumerState<AddRecurringDialog> createState() => _AddRecurringDialogState();
}

class _AddRecurringDialogState extends ConsumerState<AddRecurringDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  RecurrenceFrequency _frequency = RecurrenceFrequency.monthly;
  CategoryModel? _selectedCategory;
  AccountModel? _selectedAccount;
  String _paymentMethod = 'UPI';
  DateTime _startDate = DateTime.now();
  bool _reminder = true;

  @override
  void initState() {
    super.initState();
    if (widget.existingItem != null) {
      final item = widget.existingItem!;
      _titleController.text = item.title;
      _amountController.text = item.amount.toInt().toString();
      _type = item.type;
      _frequency = item.frequency;
      _paymentMethod = item.paymentMethod;
      _startDate = item.startDate;
      _reminder = item.isReminderEnabled;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackbars.showError(context, 'Please enter a valid amount.');
      return;
    }

    if (_selectedCategory == null || _selectedAccount == null) {
      AppSnackbars.showError(context, 'Please select both category and account.');
      return;
    }

    final uuid = const Uuid();
    final model = RecurringTransactionModel(
      id: widget.existingItem?.id ?? 'rec_${uuid.v4().substring(0, 8)}',
      title: _titleController.text.trim(),
      amount: amount,
      type: _type,
      categoryId: _selectedCategory!.id,
      categoryName: _selectedCategory!.name,
      categoryIcon: _selectedCategory!.iconCodePoint,
      categoryColor: _selectedCategory!.colorHex,
      accountId: _selectedAccount!.id,
      accountName: _selectedAccount!.name,
      paymentMethod: _paymentMethod,
      frequency: _frequency,
      startDate: _startDate,
      nextDueDate: widget.existingItem?.nextDueDate ?? _startDate,
      isReminderEnabled: _reminder,
    );

    if (widget.existingItem != null) {
      await ref.read(recurringProvider.notifier).updateRecurring(model);
      if (mounted) AppSnackbars.showSuccess(context, 'Recurring schedule updated!');
    } else {
      await ref.read(recurringProvider.notifier).addRecurring(model);
      if (mounted) AppSnackbars.showSuccess(context, 'New recurring schedule active!');
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseCategories = ref.watch(expenseCategoriesProvider);
    final incomeCategories = ref.watch(incomeCategoriesProvider);
    final accounts = ref.watch(accountProvider);
    final settings = ref.watch(settingsProvider);

    final activeCategories = _type == TransactionType.income ? incomeCategories : expenseCategories;

    if (_selectedCategory == null && activeCategories.isNotEmpty) {
      if (widget.existingItem != null) {
        _selectedCategory = activeCategories.firstWhere(
          (c) => c.id == widget.existingItem!.categoryId,
          orElse: () => activeCategories.first,
        );
      } else {
        _selectedCategory = activeCategories.first;
      }
    }

    if (_selectedAccount == null && accounts.isNotEmpty) {
      if (widget.existingItem != null) {
        _selectedAccount = accounts.firstWhere(
          (a) => a.id == widget.existingItem!.accountId,
          orElse: () => accounts.first,
        );
      } else {
        _selectedAccount = accounts.first;
      }
    }

    return AlertDialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      title: Text(
        widget.existingItem != null ? 'Edit Recurring Schedule' : 'New Recurring Schedule',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const Text('Schedule Title', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(hintText: 'e.g. Netflix, Apartment Rent, Salary'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Amount
                Text('Amount (${settings.currencyCode})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(prefixText: '${settings.currencySymbol} ', hintText: 'e.g. 15000'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Frequency & Type Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<TransactionType>(
                            initialValue: _type,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: const [
                              DropdownMenuItem(value: TransactionType.expense, child: Text('Expense')),
                              DropdownMenuItem(value: TransactionType.income, child: Text('Income')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _type = val;
                                  _selectedCategory = null;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Frequency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<RecurrenceFrequency>(
                            initialValue: _frequency,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: RecurrenceFrequency.values.map((f) {
                              return DropdownMenuItem(value: f, child: Text(f.name.toUpperCase(), style: const TextStyle(fontSize: 12)));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _frequency = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category Dropdown
                const Text('Category', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<CategoryModel>(
                  initialValue: _selectedCategory,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: activeCategories.map((c) {
                    return DropdownMenuItem(value: c, child: Text(c.name));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                ),
                const SizedBox(height: 16),

                // Account Dropdown
                const Text('Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountModel>(
                  initialValue: _selectedAccount,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: accounts.map((a) {
                    return DropdownMenuItem(value: a, child: Text(a.name));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedAccount = val),
                ),
                const SizedBox(height: 16),

                // Start Date Picker
                InkWell(
                  onTap: _pickStartDate,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Next Execution Date:'),
                        Text(AppDateFormatter.formatDate(_startDate), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Reminder switch
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notification Reminder', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _reminder,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) => setState(() => _reminder = val),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.secondaryLight : AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(widget.existingItem != null ? 'Update' : 'Activate Schedule'),
        ),
      ],
    );
  }
}
