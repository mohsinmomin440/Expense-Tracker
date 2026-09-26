import 'package:flutter/material.dart';

enum AccountType {
  cash,
  bankAccount,
  creditCard,
  upiWallet,
  savingsAccount,
  other,
}

extension AccountTypeExtension on AccountType {
  String get displayName {
    switch (this) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bankAccount:
        return 'Bank Account';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.upiWallet:
        return 'UPI Wallet';
      case AccountType.savingsAccount:
        return 'Savings Account';
      case AccountType.other:
        return 'Other';
    }
  }

  IconData get defaultIcon {
    switch (this) {
      case AccountType.cash:
        return Icons.payments;
      case AccountType.bankAccount:
        return Icons.account_balance;
      case AccountType.creditCard:
        return Icons.credit_card;
      case AccountType.upiWallet:
        return Icons.qr_code_2;
      case AccountType.savingsAccount:
        return Icons.savings;
      case AccountType.other:
        return Icons.account_balance_wallet;
    }
  }
}

class AccountModel {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final double initialBalance;
  final int iconCodePoint;
  final int colorHex;
  final bool isDefault;

  AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.initialBalance,
    required this.iconCodePoint,
    required this.colorHex,
    this.isDefault = false,
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get color => Color(colorHex);

  AccountModel copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    double? initialBalance,
    int? iconCodePoint,
    int? colorHex,
    bool? isDefault,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'balance': balance,
      'initialBalance': initialBalance,
      'iconCodePoint': iconCodePoint,
      'colorHex': colorHex,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.values.byName(map['type'] as String),
      balance: (map['balance'] as num).toDouble(),
      initialBalance: (map['initialBalance'] as num).toDouble(),
      iconCodePoint: map['iconCodePoint'] as int,
      colorHex: map['colorHex'] as int,
      isDefault: (map['isDefault'] as int) == 1,
    );
  }

  static List<AccountModel> get defaultAccounts => [
    AccountModel(
      id: 'acc_cash',
      name: 'Cash',
      type: AccountType.cash,
      balance: 4500.0,
      initialBalance: 4500.0,
      iconCodePoint: Icons.payments.codePoint,
      colorHex: 0xFF10B981,
      isDefault: true,
    ),
    AccountModel(
      id: 'acc_bank',
      name: 'HDFC Bank',
      type: AccountType.bankAccount,
      balance: 75000.0,
      initialBalance: 75000.0,
      iconCodePoint: Icons.account_balance.codePoint,
      colorHex: 0xFF172554,
      isDefault: false,
    ),
    AccountModel(
      id: 'acc_credit_card',
      name: 'ICICI Credit Card',
      type: AccountType.creditCard,
      balance: -12500.0,
      initialBalance: -12500.0,
      iconCodePoint: Icons.credit_card.codePoint,
      colorHex: 0xFFEF4444,
      isDefault: false,
    ),
    AccountModel(
      id: 'acc_upi',
      name: 'UPI / Paytm Wallet',
      type: AccountType.upiWallet,
      balance: 3200.0,
      initialBalance: 3200.0,
      iconCodePoint: Icons.qr_code_2.codePoint,
      colorHex: 0xFF0F766E,
      isDefault: false,
    ),
    AccountModel(
      id: 'acc_savings',
      name: 'Emergency Savings',
      type: AccountType.savingsAccount,
      balance: 50000.0,
      initialBalance: 50000.0,
      iconCodePoint: Icons.savings.codePoint,
      colorHex: 0xFF8B5CF6,
      isDefault: false,
    ),
  ];
}
