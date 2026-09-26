import 'package:flutter/material.dart';

enum CategoryType { expense, income }

class CategoryModel {
  final String id;
  final String name;
  final CategoryType type;
  final int iconCodePoint;
  final int colorHex;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconCodePoint,
    required this.colorHex,
    this.isDefault = false,
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get color => Color(colorHex);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'iconCodePoint': iconCodePoint,
      'colorHex': colorHex,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: CategoryType.values.byName(map['type'] as String),
      iconCodePoint: map['iconCodePoint'] as int,
      colorHex: map['colorHex'] as int,
      isDefault: (map['isDefault'] as int) == 1,
    );
  }

  static List<CategoryModel> get defaultExpenseCategories => [
    CategoryModel(
      id: 'cat_food',
      name: 'Food',
      type: CategoryType.expense,
      iconCodePoint: Icons.restaurant.codePoint,
      colorHex: 0xFFF97316, // Orange
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_groceries',
      name: 'Groceries',
      type: CategoryType.expense,
      iconCodePoint: Icons.shopping_basket.codePoint,
      colorHex: 0xFF10B981, // Emerald
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_shopping',
      name: 'Shopping',
      type: CategoryType.expense,
      iconCodePoint: Icons.shopping_bag.codePoint,
      colorHex: 0xFFEC4899, // Pink
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_transport',
      name: 'Transport',
      type: CategoryType.expense,
      iconCodePoint: Icons.directions_bus.codePoint,
      colorHex: 0xFF3B82F6, // Blue
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_fuel',
      name: 'Fuel',
      type: CategoryType.expense,
      iconCodePoint: Icons.local_gas_station.codePoint,
      colorHex: 0xFFEAB308, // Yellow
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_bills',
      name: 'Bills',
      type: CategoryType.expense,
      iconCodePoint: Icons.receipt_long.codePoint,
      colorHex: 0xFF8B5CF6, // Purple
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_rent',
      name: 'Rent',
      type: CategoryType.expense,
      iconCodePoint: Icons.home.codePoint,
      colorHex: 0xFF0F766E, // Teal
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_entertainment',
      name: 'Entertainment',
      type: CategoryType.expense,
      iconCodePoint: Icons.movie.codePoint,
      colorHex: 0xFFD946EF, // Magenta
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_health',
      name: 'Health',
      type: CategoryType.expense,
      iconCodePoint: Icons.favorite.codePoint,
      colorHex: 0xFFEF4444, // Red
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_education',
      name: 'Education',
      type: CategoryType.expense,
      iconCodePoint: Icons.school.codePoint,
      colorHex: 0xFF0284C7, // Sky
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_travel',
      name: 'Travel',
      type: CategoryType.expense,
      iconCodePoint: Icons.flight.codePoint,
      colorHex: 0xFF14B8A6, // Cyan
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_subscription',
      name: 'Subscription',
      type: CategoryType.expense,
      iconCodePoint: Icons.subscriptions.codePoint,
      colorHex: 0xFF6366F1, // Indigo
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_personal_care',
      name: 'Personal Care',
      type: CategoryType.expense,
      iconCodePoint: Icons.spa.codePoint,
      colorHex: 0xFFF43F5E, // Rose
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_emi',
      name: 'EMI',
      type: CategoryType.expense,
      iconCodePoint: Icons.account_balance.codePoint,
      colorHex: 0xFF475569, // Slate
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_other_expense',
      name: 'Other',
      type: CategoryType.expense,
      iconCodePoint: Icons.category.codePoint,
      colorHex: 0xFF64748B, // Grey
      isDefault: true,
    ),
  ];

  static List<CategoryModel> get defaultIncomeCategories => [
    CategoryModel(
      id: 'cat_salary',
      name: 'Salary',
      type: CategoryType.income,
      iconCodePoint: Icons.payments.codePoint,
      colorHex: 0xFF10B981, // Emerald
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_freelance',
      name: 'Freelance',
      type: CategoryType.income,
      iconCodePoint: Icons.laptop_mac.codePoint,
      colorHex: 0xFF0F766E, // Teal
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_business',
      name: 'Business',
      type: CategoryType.income,
      iconCodePoint: Icons.storefront.codePoint,
      colorHex: 0xFF3B82F6, // Blue
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_investment',
      name: 'Investment',
      type: CategoryType.income,
      iconCodePoint: Icons.trending_up.codePoint,
      colorHex: 0xFF8B5CF6, // Purple
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_bonus',
      name: 'Bonus',
      type: CategoryType.income,
      iconCodePoint: Icons.military_tech.codePoint,
      colorHex: 0xFFF59E0B, // Amber
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_interest',
      name: 'Interest',
      type: CategoryType.income,
      iconCodePoint: Icons.savings.codePoint,
      colorHex: 0xFF06B6D4, // Cyan
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_gift',
      name: 'Gift',
      type: CategoryType.income,
      iconCodePoint: Icons.card_giftcard.codePoint,
      colorHex: 0xFFEC4899, // Pink
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_other_income',
      name: 'Other',
      type: CategoryType.income,
      iconCodePoint: Icons.account_balance_wallet.codePoint,
      colorHex: 0xFF64748B, // Slate
      isDefault: true,
    ),
  ];
}
