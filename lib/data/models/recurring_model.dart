import 'transaction_model.dart';

enum RecurrenceFrequency { daily, weekly, monthly, yearly }

class RecurringTransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String categoryName;
  final int categoryIcon;
  final int categoryColor;
  final String accountId;
  final String accountName;
  final String paymentMethod;
  final RecurrenceFrequency frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime nextDueDate;
  final DateTime? lastCreatedDate;
  final bool isReminderEnabled;
  final bool isActive;

  RecurringTransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.accountId,
    required this.accountName,
    required this.paymentMethod,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.nextDueDate,
    this.lastCreatedDate,
    this.isReminderEnabled = true,
    this.isActive = true,
  });

  DateTime calculateNextDate(DateTime fromDate) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return fromDate.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return fromDate.add(const Duration(days: 7));
      case RecurrenceFrequency.monthly:
        return DateTime(fromDate.year, fromDate.month + 1, fromDate.day);
      case RecurrenceFrequency.yearly:
        return DateTime(fromDate.year + 1, fromDate.month, fromDate.day);
    }
  }

  RecurringTransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? categoryName,
    int? categoryIcon,
    int? categoryColor,
    String? accountId,
    String? accountName,
    String? paymentMethod,
    RecurrenceFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? nextDueDate,
    DateTime? lastCreatedDate,
    bool? isReminderEnabled,
    bool? isActive,
  }) {
    return RecurringTransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      accountId: accountId ?? this.accountId,
      accountName: accountName ?? this.accountName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      lastCreatedDate: lastCreatedDate ?? this.lastCreatedDate,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'categoryIcon': categoryIcon,
      'categoryColor': categoryColor,
      'accountId': accountId,
      'accountName': accountName,
      'paymentMethod': paymentMethod,
      'frequency': frequency.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'nextDueDate': nextDueDate.toIso8601String(),
      'lastCreatedDate': lastCreatedDate?.toIso8601String(),
      'isReminderEnabled': isReminderEnabled ? 1 : 0,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory RecurringTransactionModel.fromMap(Map<String, dynamic> map) {
    return RecurringTransactionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.byName(map['type'] as String),
      categoryId: map['categoryId'] as String,
      categoryName: map['categoryName'] as String,
      categoryIcon: map['categoryIcon'] as int,
      categoryColor: map['categoryColor'] as int,
      accountId: map['accountId'] as String,
      accountName: map['accountName'] as String,
      paymentMethod: map['paymentMethod'] as String,
      frequency: RecurrenceFrequency.values.byName(map['frequency'] as String),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate'] as String) : null,
      nextDueDate: DateTime.parse(map['nextDueDate'] as String),
      lastCreatedDate: map['lastCreatedDate'] != null
          ? DateTime.parse(map['lastCreatedDate'] as String)
          : null,
      isReminderEnabled: (map['isReminderEnabled'] as int) == 1,
      isActive: (map['isActive'] as int) == 1,
    );
  }
}
