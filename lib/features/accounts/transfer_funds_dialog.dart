import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/account_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_snackbars.dart';

class TransferFundsDialog extends ConsumerStatefulWidget {
  const TransferFundsDialog({super.key});

  @override
  ConsumerState<TransferFundsDialog> createState() => _TransferFundsDialogState();
}

class _TransferFundsDialogState extends ConsumerState<TransferFundsDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController(text: 'Account Transfer');

  AccountModel? _fromAccount;
  AccountModel? _toAccount;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _transfer() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fromAccount == null || _toAccount == null) {
      AppSnackbars.showError(context, 'Please select both accounts.');
      return;
    }

    if (_fromAccount!.id == _toAccount!.id) {
      AppSnackbars.showError(context, 'Source and destination accounts must be different.');
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackbars.showError(context, 'Please enter a valid transfer amount.');
      return;
    }

    final now = DateTime.now();
    final uuid = const Uuid();

    final tx = TransactionModel(
      id: 'tx_tr_${uuid.v4().substring(0, 8)}',
      type: TransactionType.transfer,
      amount: amount,
      categoryId: 'cat_transfer',
      categoryName: 'Transfer',
      categoryIcon: Icons.swap_horiz.codePoint,
      categoryColor: 0xFF3B82F6,
      accountId: _fromAccount!.id,
      accountName: _fromAccount!.name,
      toAccountId: _toAccount!.id,
      toAccountName: _toAccount!.name,
      paymentMethod: 'Bank Transfer',
      note: _noteController.text.trim(),
      date: now,
      createdAt: now,
      updatedAt: now,
    );

    await ref.read(transactionProvider.notifier).addTransaction(tx);

    if (mounted) {
      AppSnackbars.showSuccess(context, 'Funds transferred successfully!');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accounts = ref.watch(accountProvider);
    final settings = ref.watch(settingsProvider);

    if (_fromAccount == null && accounts.isNotEmpty) {
      _fromAccount = accounts.first;
    }
    if (_toAccount == null && accounts.length > 1) {
      _toAccount = accounts[1];
    }

    return AlertDialog(
      backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      title: const Text('Transfer Funds', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // From Account
                const Text('From Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountModel>(
                  initialValue: _fromAccount,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: accounts.map((a) {
                    return DropdownMenuItem(
                      value: a,
                      child: Text('${a.name} (${settings.currencySymbol}${a.balance.toInt()})'),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _fromAccount = val),
                ),
                const SizedBox(height: 16),

                // To Account
                const Text('To Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountModel>(
                  initialValue: _toAccount,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: accounts.map((a) {
                    return DropdownMenuItem(
                      value: a,
                      child: Text('${a.name} (${settings.currencySymbol}${a.balance.toInt()})'),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _toAccount = val),
                ),
                const SizedBox(height: 16),

                // Amount
                Text('Transfer Amount (${settings.currencyCode})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    prefixText: '${settings.currencySymbol} ',
                    hintText: 'e.g. 5000',
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Note
                const Text('Note / Reference', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. ATM withdrawal, Card payment',
                  ),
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
          onPressed: _transfer,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Transfer'),
        ),
      ],
    );
  }
}
