import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final AppDatabase _db = AppDatabase();

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await _db.database;
    final maps = await db.query('categories', orderBy: 'isDefault DESC, name ASC');
    return maps.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<List<CategoryModel>> getCategoriesByType(CategoryType type) async {
    final db = await _db.database;
    final maps = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'isDefault DESC, name ASC',
    );
    return maps.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<void> insertCategory(CategoryModel category) async {
    final db = await _db.database;
    await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await _db.database;
    await db.delete('categories', where: 'id = ? AND isDefault = 0', whereArgs: [id]);
  }
}
