import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/account_model.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/recurring_model.dart';
import '../models/transaction_model.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    // If desktop or test, initialize FFI
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final appDir = await getApplicationSupportDirectory();
      path = p.join(appDir.path, 'expenseflow.db');
    } else {
      final dbPath = await getDatabasesPath();
      path = p.join(dbPath, 'expenseflow.db');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    // 1. Categories Table
    batch.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        iconCodePoint INTEGER NOT NULL,
        colorHex INTEGER NOT NULL,
        isDefault INTEGER NOT NULL
      )
    ''');

    // 2. Accounts Table
    batch.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL,
        initialBalance REAL NOT NULL,
        iconCodePoint INTEGER NOT NULL,
        colorHex INTEGER NOT NULL,
        isDefault INTEGER NOT NULL
      )
    ''');

    // 3. Transactions Table
    batch.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        categoryId TEXT NOT NULL,
        categoryName TEXT NOT NULL,
        categoryIcon INTEGER NOT NULL,
        categoryColor INTEGER NOT NULL,
        accountId TEXT NOT NULL,
        accountName TEXT NOT NULL,
        toAccountId TEXT,
        toAccountName TEXT,
        paymentMethod TEXT NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        receiptPath TEXT,
        recurringTransactionId TEXT
      )
    ''');

    // Indexes for high performance
    batch.execute('CREATE INDEX idx_tx_date ON transactions(date)');
    batch.execute('CREATE INDEX idx_tx_type ON transactions(type)');
    batch.execute('CREATE INDEX idx_tx_category ON transactions(categoryId)');
    batch.execute('CREATE INDEX idx_tx_account ON transactions(accountId)');

    // 4. Budgets Table
    batch.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        categoryId TEXT,
        categoryName TEXT,
        categoryIcon INTEGER,
        categoryColor INTEGER,
        amount REAL NOT NULL,
        period TEXT NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL
      )
    ''');

    // 5. Recurring Transactions Table
    batch.execute('''
      CREATE TABLE recurring_transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        categoryName TEXT NOT NULL,
        categoryIcon INTEGER NOT NULL,
        categoryColor INTEGER NOT NULL,
        accountId TEXT NOT NULL,
        accountName TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        frequency TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT,
        nextDueDate TEXT NOT NULL,
        lastCreatedDate TEXT,
        isReminderEnabled INTEGER NOT NULL,
        isActive INTEGER NOT NULL
      )
    ''');

    await batch.commit(noResult: true);

    // Seed defaults
    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final batch = db.batch();

    // Default Expense & Income Categories
    for (final cat in CategoryModel.defaultExpenseCategories) {
      batch.insert('categories', cat.toMap());
    }
    for (final cat in CategoryModel.defaultIncomeCategories) {
      batch.insert('categories', cat.toMap());
    }

    // Default Accounts
    for (final acc in AccountModel.defaultAccounts) {
      batch.insert('accounts', acc.toMap());
    }

    await batch.commit(noResult: true);

    // Seed Realistic Demo Data (Section 30)
    await seedDemoData(db);
  }

  Future<void> seedDemoData(Database db) async {
    final now = DateTime.now();
    final batch = db.batch();

    // Default Demo Budgets
    final defaultBudgets = [
      BudgetModel(
        id: 'budget_overall',
        name: 'Monthly Total Budget',
        categoryId: null,
        amount: 50000.0,
        period: BudgetPeriod.monthly,
        month: now.month,
        year: now.year,
      ),
      BudgetModel(
        id: 'budget_food',
        name: 'Food & Dining',
        categoryId: 'cat_food',
        categoryName: 'Food',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').colorHex,
        amount: 10000.0,
        period: BudgetPeriod.monthly,
        month: now.month,
        year: now.year,
      ),
      BudgetModel(
        id: 'budget_transport',
        name: 'Transport & Commute',
        categoryId: 'cat_transport',
        categoryName: 'Transport',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_transport').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_transport').colorHex,
        amount: 5000.0,
        period: BudgetPeriod.monthly,
        month: now.month,
        year: now.year,
      ),
      BudgetModel(
        id: 'budget_shopping',
        name: 'Shopping & Gear',
        categoryId: 'cat_shopping',
        categoryName: 'Shopping',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_shopping').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_shopping').colorHex,
        amount: 7000.0,
        period: BudgetPeriod.monthly,
        month: now.month,
        year: now.year,
      ),
    ];

    for (final b in defaultBudgets) {
      batch.insert('budgets', b.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // Default Demo Recurring
    final recurringItems = [
      RecurringTransactionModel(
        id: 'rec_salary',
        title: 'Monthly Company Salary',
        amount: 65000.0,
        type: TransactionType.income,
        categoryId: 'cat_salary',
        categoryName: 'Salary',
        categoryIcon: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_salary').iconCodePoint,
        categoryColor: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_salary').colorHex,
        accountId: 'acc_bank',
        accountName: 'HDFC Bank',
        paymentMethod: 'Bank Transfer',
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(now.year, now.month, 1),
        nextDueDate: DateTime(now.year, now.month + 1, 1),
      ),
      RecurringTransactionModel(
        id: 'rec_rent',
        title: 'Apartment Rent',
        amount: 15000.0,
        type: TransactionType.expense,
        categoryId: 'cat_rent',
        categoryName: 'Rent',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_rent').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_rent').colorHex,
        accountId: 'acc_bank',
        accountName: 'HDFC Bank',
        paymentMethod: 'UPI',
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(now.year, now.month, 5),
        nextDueDate: DateTime(now.year, now.month + 1, 5),
      ),
      RecurringTransactionModel(
        id: 'rec_netflix',
        title: 'Netflix & Spotify',
        amount: 799.0,
        type: TransactionType.expense,
        categoryId: 'cat_subscription',
        categoryName: 'Subscription',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_subscription').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_subscription').colorHex,
        accountId: 'acc_credit_card',
        accountName: 'ICICI Credit Card',
        paymentMethod: 'Credit Card',
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(now.year, now.month, 15),
        nextDueDate: DateTime(now.year, now.month + 1, 15),
      ),
    ];

    for (final r in recurringItems) {
      batch.insert('recurring_transactions', r.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // Realistic Demo Transactions (Section 30)
    final demoTxList = [
      TransactionModel(
        id: 'tx_salary',
        type: TransactionType.income,
        amount: 65000.0,
        categoryId: 'cat_salary',
        categoryName: 'Salary',
        categoryIcon: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_salary').iconCodePoint,
        categoryColor: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_salary').colorHex,
        accountId: 'acc_bank',
        accountName: 'HDFC Bank',
        paymentMethod: 'Bank Transfer',
        note: 'Monthly Primary Salary',
        date: DateTime(now.year, now.month, 1, 10, 0),
        createdAt: DateTime(now.year, now.month, 1, 10, 0),
        updatedAt: DateTime(now.year, now.month, 1, 10, 0),
      ),
      TransactionModel(
        id: 'tx_freelance',
        type: TransactionType.income,
        amount: 25000.0,
        categoryId: 'cat_freelance',
        categoryName: 'Freelance',
        categoryIcon: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_freelance').iconCodePoint,
        categoryColor: CategoryModel.defaultIncomeCategories.firstWhere((c) => c.id == 'cat_freelance').colorHex,
        accountId: 'acc_bank',
        accountName: 'HDFC Bank',
        paymentMethod: 'Bank Transfer',
        note: 'UI Design Client Project',
        date: DateTime(now.year, now.month, 8, 14, 30),
        createdAt: DateTime(now.year, now.month, 8, 14, 30),
        updatedAt: DateTime(now.year, now.month, 8, 14, 30),
      ),
      TransactionModel(
        id: 'tx_rent',
        type: TransactionType.expense,
        amount: 15000.0,
        categoryId: 'cat_rent',
        categoryName: 'Rent',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_rent').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_rent').colorHex,
        accountId: 'acc_bank',
        accountName: 'HDFC Bank',
        paymentMethod: 'UPI',
        note: 'Apartment Monthly Rent',
        date: DateTime(now.year, now.month, 5, 11, 0),
        createdAt: DateTime(now.year, now.month, 5, 11, 0),
        updatedAt: DateTime(now.year, now.month, 5, 11, 0),
      ),
      TransactionModel(
        id: 'tx_groceries',
        type: TransactionType.expense,
        amount: 4250.0,
        categoryId: 'cat_groceries',
        categoryName: 'Groceries',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_groceries').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_groceries').colorHex,
        accountId: 'acc_upi',
        accountName: 'UPI / Paytm Wallet',
        paymentMethod: 'UPI',
        note: 'Weekly provisions at Nature Basket',
        date: DateTime(now.year, now.month, 10, 18, 45),
        createdAt: DateTime(now.year, now.month, 10, 18, 45),
        updatedAt: DateTime(now.year, now.month, 10, 18, 45),
      ),
      TransactionModel(
        id: 'tx_fuel',
        type: TransactionType.expense,
        amount: 2500.0,
        categoryId: 'cat_fuel',
        categoryName: 'Fuel',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_fuel').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_fuel').colorHex,
        accountId: 'acc_credit_card',
        accountName: 'ICICI Credit Card',
        paymentMethod: 'Credit Card',
        note: 'Shell Petrol full tank',
        date: DateTime(now.year, now.month, 12, 9, 15),
        createdAt: DateTime(now.year, now.month, 12, 9, 15),
        updatedAt: DateTime(now.year, now.month, 12, 9, 15),
      ),
      TransactionModel(
        id: 'tx_food',
        type: TransactionType.expense,
        amount: 3800.0,
        categoryId: 'cat_food',
        categoryName: 'Food',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').colorHex,
        accountId: 'acc_upi',
        accountName: 'UPI / Paytm Wallet',
        paymentMethod: 'UPI',
        note: 'Weekend family dinner at BBQ Nation',
        date: DateTime(now.year, now.month, 16, 20, 30),
        createdAt: DateTime(now.year, now.month, 16, 20, 30),
        updatedAt: DateTime(now.year, now.month, 16, 20, 30),
      ),
      TransactionModel(
        id: 'tx_shopping',
        type: TransactionType.expense,
        amount: 5600.0,
        categoryId: 'cat_shopping',
        categoryName: 'Shopping',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_shopping').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_shopping').colorHex,
        accountId: 'acc_credit_card',
        accountName: 'ICICI Credit Card',
        paymentMethod: 'Credit Card',
        note: 'Amazon Festive Sale purchases',
        date: DateTime(now.year, now.month, 18, 15, 20),
        createdAt: DateTime(now.year, now.month, 18, 15, 20),
        updatedAt: DateTime(now.year, now.month, 18, 15, 20),
      ),
      TransactionModel(
        id: 'tx_electricity',
        type: TransactionType.expense,
        amount: 1850.0,
        categoryId: 'cat_bills',
        categoryName: 'Bills',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_bills').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_bills').colorHex,
        accountId: 'acc_upi',
        accountName: 'UPI / Paytm Wallet',
        paymentMethod: 'UPI',
        note: 'Electricity bill payment',
        date: DateTime(now.year, now.month, 20, 11, 10),
        createdAt: DateTime(now.year, now.month, 20, 11, 10),
        updatedAt: DateTime(now.year, now.month, 20, 11, 10),
      ),
      TransactionModel(
        id: 'tx_internet',
        type: TransactionType.expense,
        amount: 799.0,
        categoryId: 'cat_bills',
        categoryName: 'Bills',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_bills').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_bills').colorHex,
        accountId: 'acc_upi',
        accountName: 'UPI / Paytm Wallet',
        paymentMethod: 'UPI',
        note: 'Airtel Fiber Broadband',
        date: DateTime(now.year, now.month, 22, 17, 0),
        createdAt: DateTime(now.year, now.month, 22, 17, 0),
        updatedAt: DateTime(now.year, now.month, 22, 17, 0),
      ),
      TransactionModel(
        id: 'tx_lunch_today',
        type: TransactionType.expense,
        amount: 450.0,
        categoryId: 'cat_food',
        categoryName: 'Food',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_food').colorHex,
        accountId: 'acc_cash',
        accountName: 'Cash',
        paymentMethod: 'Cash',
        note: 'Lunch at Cafe Bistro',
        date: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      TransactionModel(
        id: 'tx_uber_yesterday',
        type: TransactionType.expense,
        amount: 320.0,
        categoryId: 'cat_transport',
        categoryName: 'Transport',
        categoryIcon: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_transport').iconCodePoint,
        categoryColor: CategoryModel.defaultExpenseCategories.firstWhere((c) => c.id == 'cat_transport').colorHex,
        accountId: 'acc_upi',
        accountName: 'UPI / Paytm Wallet',
        paymentMethod: 'UPI',
        note: 'Uber ride to tech park',
        date: now.subtract(const Duration(days: 1, hours: 3)),
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];

    for (final tx in demoTxList) {
      batch.insert('transactions', tx.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  /// Export complete database backup as JSON
  Future<String> exportBackupJson() async {
    final db = await database;
    final categories = await db.query('categories');
    final accounts = await db.query('accounts');
    final transactions = await db.query('transactions');
    final budgets = await db.query('budgets');
    final recurring = await db.query('recurring_transactions');

    final backupData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories,
      'accounts': accounts,
      'transactions': transactions,
      'budgets': budgets,
      'recurring_transactions': recurring,
    };

    return jsonEncode(backupData);
  }

  /// Restore database from JSON
  Future<void> restoreBackupJson(String jsonString) async {
    final Map<String, dynamic> data = jsonDecode(jsonString);
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('budgets');
      await txn.delete('recurring_transactions');
      await txn.delete('accounts');
      await txn.delete('categories');

      final batch = txn.batch();

      if (data['categories'] != null) {
        for (final row in data['categories']) {
          batch.insert('categories', Map<String, dynamic>.from(row));
        }
      }
      if (data['accounts'] != null) {
        for (final row in data['accounts']) {
          batch.insert('accounts', Map<String, dynamic>.from(row));
        }
      }
      if (data['transactions'] != null) {
        for (final row in data['transactions']) {
          batch.insert('transactions', Map<String, dynamic>.from(row));
        }
      }
      if (data['budgets'] != null) {
        for (final row in data['budgets']) {
          batch.insert('budgets', Map<String, dynamic>.from(row));
        }
      }
      if (data['recurring_transactions'] != null) {
        for (final row in data['recurring_transactions']) {
          batch.insert('recurring_transactions', Map<String, dynamic>.from(row));
        }
      }

      await batch.commit(noResult: true);
    });
  }

  /// Clear all transaction data
  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('budgets');
      await txn.delete('recurring_transactions');
    });
  }
}
