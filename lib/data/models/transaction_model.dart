import 'package:flutter/material.dart';

enum TransactionType { expense, income, transfer }

class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final String categoryName;
  final int categoryIcon;
  final int categoryColor;
  final String accountId;
  final String accountName;
  final String? toAccountId;
  final String? toAccountName;
  final String paymentMethod;
  final String note;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? receiptPath;
  final String? recurringTransactionId;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.accountId,
    required this.accountName,
    this.toAccountId,
    this.toAccountName,
    required this.paymentMethod,
    required this.note,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.receiptPath,
    this.recurringTransactionId,
  });

  IconData get icon => IconData(categoryIcon, fontFamily: 'MaterialIcons');
  Color get color => Color(categoryColor);

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? categoryId,
    String? categoryName,
    int? categoryIcon,
    int? categoryColor,
    String? accountId,
    String? accountName,
    String? toAccountId,
    String? toAccountName,
    String? paymentMethod,
    String? note,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? receiptPath,
    String? recurringTransactionId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      accountId: accountId ?? this.accountId,
      accountName: accountName ?? this.accountName,
      toAccountId: toAccountId ?? this.toAccountId,
      toAccountName: toAccountName ?? this.toAccountName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      receiptPath: receiptPath ?? this.receiptPath,
      recurringTransactionId: recurringTransactionId ?? this.recurringTransactionId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'categoryIcon': categoryIcon,
      'categoryColor': categoryColor,
      'accountId': accountId,
      'accountName': accountName,
      'toAccountId': toAccountId,
      'toAccountName': toAccountName,
      'paymentMethod': paymentMethod,
      'note': note,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'receiptPath': receiptPath,
      'recurringTransactionId': recurringTransactionId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      type: TransactionType.values.byName(map['type'] as String),
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['categoryId'] as String,
      categoryName: map['categoryName'] as String,
      categoryIcon: map['categoryIcon'] as int,
      categoryColor: map['categoryColor'] as int,
      accountId: map['accountId'] as String,
      accountName: map['accountName'] as String,
      toAccountId: map['toAccountId'] as String?,
      toAccountName: map['toAccountName'] as String?,
      paymentMethod: map['paymentMethod'] as String,
      note: map['note'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      receiptPath: map['receiptPath'] as String?,
      recurringTransactionId: map['recurringTransactionId'] as String?,
    );
  }
}
