import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/account_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_snackbars.dart';

class AddAccountDialog extends ConsumerStatefulWidget {
  final AccountModel? existingAccount;

  const AddAccountDialog({super.key, this.existingAccount});

  @override
  ConsumerState<AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends ConsumerState<AddAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();

  AccountType _selectedType = AccountType.bankAccount;

  @override
  void initState() {
    super.initState();
    if (widget.existingAccount != null) {
      final a = widget.existingAccount!;
      _nameController.text = a.name;
      _balanceController.text = a.balance.toInt().toString();
      _selectedType = a.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final balance = double.tryParse(_balanceController.text.trim()) ?? 0.0;
    final uuid = const Uuid();

    final account = AccountModel(
      id: widget.existingAccount?.id ?? 'acc_${uuid.v4().substring(0, 8)}',
      name: _nameController.text.trim(),
      type: _selectedType,
      balance: balance,
      initialBalance: balance,
      iconCodePoint: _selectedType.defaultIcon.codePoint,
      colorHex: _selectedType == AccountType.creditCard ? 0xFFEF4444 : 0xFF172554,
    );

    if (widget.existingAccount != null) {
      await ref.read(accountProvider.notifier).updateAccount(account);
      if (mounted) AppSnackbars.showSuccess(context, 'Account updated!');
    } else {
      await ref.read(accountProvider.notifier).addAccount(account);
      if (mounted) AppSnackbars.showSuccess(context, 'Account added!');
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);

    return AlertDialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      title: Text(
        widget.existingAccount != null ? 'Edit Account' : 'Add New Account',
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
                const Text('Account Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountType>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: AccountType.values.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Row(
                        children: [
                          Icon(t.defaultIcon, size: 18),
                          const SizedBox(width: 10),
                          Text(t.displayName, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                ),
                const SizedBox(height: 16),
                const Text('Account Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. HDFC Salary, ICICI Amazon Pay, Cash',
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Text(
                  'Current Balance (${settings.currencyCode})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _balanceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(
                    prefixText: '${settings.currencySymbol} ',
                    hintText: 'e.g. 50000 or -12500 for credit',
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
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
          child: Text(widget.existingAccount != null ? 'Update' : 'Add Account'),
        ),
      ],
    );
  }
}
