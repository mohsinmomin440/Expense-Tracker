import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final AppDatabase _db = AppDatabase();

  Future<List<BudgetModel>> getBudgetsForMonth(int year, int month) async {
    final db = await _db.database;
    final maps = await db.query(
      'budgets',
      where: 'year = ? AND (month = ? OR period = ?)',
      whereArgs: [year, month, BudgetPeriod.yearly.name],
    );
    return maps.map((m) => BudgetModel.fromMap(m)).toList();
  }

  Future<List<BudgetModel>> getAllBudgets() async {
    final db = await _db.database;
    final maps = await db.query('budgets');
    return maps.map((m) => BudgetModel.fromMap(m)).toList();
  }

  Future<void> insertBudget(BudgetModel budget) async {
    final db = await _db.database;
    await db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateBudget(BudgetModel budget) async {
    final db = await _db.database;
    await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<void> deleteBudget(String id) async {
    final db = await _db.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }
}
