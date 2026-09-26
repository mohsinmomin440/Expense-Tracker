import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/category_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';

class AddBudgetDialog extends ConsumerStatefulWidget {
  final BudgetModel? existingBudget;

  const AddBudgetDialog({super.key, this.existingBudget});

  @override
  ConsumerState<AddBudgetDialog> createState() => _AddBudgetDialogState();
}

class _AddBudgetDialogState extends ConsumerState<AddBudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  CategoryModel? _selectedCategory;
  BudgetPeriod _period = BudgetPeriod.monthly;
  bool _isOverall = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingBudget != null) {
      final b = widget.existingBudget!;
      _nameController.text = b.name;
      _amountController.text = b.amount.toInt().toString();
      _period = b.period;
      _isOverall = b.isOverall;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackbars.showError(context, 'Please enter a valid target amount.');
      return;
    }

    final now = DateTime.now();
    final uuid = const Uuid();

    final budget = BudgetModel(
      id: widget.existingBudget?.id ?? 'budget_${uuid.v4().substring(0, 8)}',
      name: _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : (_isOverall ? 'Total Budget' : '${_selectedCategory?.name} Budget'),
      categoryId: _isOverall ? null : _selectedCategory?.id,
      categoryName: _isOverall ? null : _selectedCategory?.name,
      categoryIcon: _isOverall ? null : _selectedCategory?.iconCodePoint,
      categoryColor: _isOverall ? null : _selectedCategory?.colorHex,
      amount: amount,
      period: _period,
      month: now.month,
      year: now.year,
    );

    if (widget.existingBudget != null) {
      await ref.read(budgetProvider.notifier).updateBudget(budget);
      if (mounted) AppSnackbars.showSuccess(context, 'Budget target updated!');
    } else {
      await ref.read(budgetProvider.notifier).addBudget(budget);
      if (mounted) AppSnackbars.showSuccess(context, 'New budget target set!');
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = ref.watch(expenseCategoriesProvider);
    final settings = ref.watch(settingsProvider);

    if (_selectedCategory == null && categories.isNotEmpty && !_isOverall) {
      if (widget.existingBudget?.categoryId != null) {
        _selectedCategory = categories.firstWhere(
          (c) => c.id == widget.existingBudget!.categoryId,
          orElse: () => categories.first,
        );
      } else {
        _selectedCategory = categories.first;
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
        widget.existingBudget != null ? 'Edit Budget Target' : 'Create Budget Target',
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
                // Budget Scope Segment (Overall vs Category)
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Category Target'),
                        selected: !_isOverall,
                        onSelected: (val) => setState(() => _isOverall = !val),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Overall Total'),
                        selected: _isOverall,
                        onSelected: (val) => setState(() => _isOverall = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category selector if category target
                if (!_isOverall) ...[
                  const Text('Category', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<CategoryModel>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 18, color: Color(cat.colorHex)),
                            const SizedBox(width: 10),
                            Text(cat.name, style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Budget Title / Name
                const Text('Budget Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Food & Dining, Monthly Cap',
                  ),
                ),
                const SizedBox(height: 16),

                // Amount
                Text('Limit Amount (${settings.currencyCode})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    prefixText: '${settings.currencySymbol} ',
                    hintText: 'e.g. 10000',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Period (Monthly / Yearly)
                const Text('Budget Period', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<BudgetPeriod>(
                  initialValue: _period,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: BudgetPeriod.values.map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Text(p.name.toUpperCase(), style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _period = val);
                  },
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
          child: Text(widget.existingBudget != null ? 'Update' : 'Set Budget'),
        ),
      ],
    );
  }
}
