enum BudgetPeriod { monthly, yearly }

class BudgetModel {
  final String id;
  final String name;
  final String? categoryId; // null = overall budget
  final String? categoryName;
  final int? categoryIcon;
  final int? categoryColor;
  final double amount;
  final BudgetPeriod period;
  final int month; // 1-12
  final int year;

  BudgetModel({
    required this.id,
    required this.name,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.amount,
    required this.period,
    required this.month,
    required this.year,
  });

  bool get isOverall => categoryId == null;

  BudgetModel copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    int? categoryIcon,
    int? categoryColor,
    double? amount,
    BudgetPeriod? period,
    int? month,
    int? year,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'categoryIcon': categoryIcon,
      'categoryColor': categoryColor,
      'amount': amount,
      'period': period.name,
      'month': month,
      'year': year,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      name: map['name'] as String,
      categoryId: map['categoryId'] as String?,
      categoryName: map['categoryName'] as String?,
      categoryIcon: map['categoryIcon'] as int?,
      categoryColor: map['categoryColor'] as int?,
      amount: (map['amount'] as num).toDouble(),
      period: BudgetPeriod.values.byName(map['period'] as String),
      month: map['month'] as int,
      year: map['year'] as int,
    );
  }
}
