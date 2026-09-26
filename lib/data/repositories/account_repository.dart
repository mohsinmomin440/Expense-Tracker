import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/account_model.dart';

class AccountRepository {
  final AppDatabase _db = AppDatabase();

  Future<List<AccountModel>> getAllAccounts() async {
    final db = await _db.database;
    final maps = await db.query('accounts', orderBy: 'isDefault DESC, name ASC');
    return maps.map((m) => AccountModel.fromMap(m)).toList();
  }

  Future<void> insertAccount(AccountModel account) async {
    final db = await _db.database;
    await db.insert(
      'accounts',
      account.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateAccount(AccountModel account) async {
    final db = await _db.database;
    await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteAccount(String id) async {
    final db = await _db.database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> transferFunds({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
  }) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, fromAccountId],
      );
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE id = ?',
        [amount, toAccountId],
      );
    });
  }
}
