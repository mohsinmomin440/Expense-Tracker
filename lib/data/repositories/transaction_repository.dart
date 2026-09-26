import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final AppDatabase _db = AppDatabase();
  final Uuid _uuid = const Uuid();

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await _db.database;
    final maps = await db.query(
      'transactions',
      orderBy: 'date DESC, createdAt DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<List<TransactionModel>> getTransactionsForMonth(int year, int month) async {
    final db = await _db.database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final maps = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'date DESC, createdAt DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<List<TransactionModel>> getTransactionsForYear(int year) async {
    final db = await _db.database;
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31, 23, 59, 59);

    final maps = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'date DESC, createdAt DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.insert('transactions', transaction.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);

      // Adjust account balance
      if (transaction.type == TransactionType.expense) {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [transaction.amount, transaction.accountId],
        );
      } else if (transaction.type == TransactionType.income) {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [transaction.amount, transaction.accountId],
        );
      } else if (transaction.type == TransactionType.transfer && transaction.toAccountId != null) {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [transaction.amount, transaction.accountId],
        );
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [transaction.amount, transaction.toAccountId],
        );
      }
    });
  }

  Future<void> updateTransaction(TransactionModel oldTx, TransactionModel newTx) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      // Revert old transaction effect on accounts
      if (oldTx.type == TransactionType.expense) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [oldTx.amount, oldTx.accountId]);
      } else if (oldTx.type == TransactionType.income) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [oldTx.amount, oldTx.accountId]);
      } else if (oldTx.type == TransactionType.transfer && oldTx.toAccountId != null) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [oldTx.amount, oldTx.accountId]);
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [oldTx.amount, oldTx.toAccountId]);
      }

      // Apply new transaction effect on accounts
      if (newTx.type == TransactionType.expense) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [newTx.amount, newTx.accountId]);
      } else if (newTx.type == TransactionType.income) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [newTx.amount, newTx.accountId]);
      } else if (newTx.type == TransactionType.transfer && newTx.toAccountId != null) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [newTx.amount, newTx.accountId]);
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [newTx.amount, newTx.toAccountId]);
      }

      await txn.update(
        'transactions',
        newTx.toMap(),
        where: 'id = ?',
        whereArgs: [newTx.id],
      );
    });
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      // Revert effect on accounts
      if (tx.type == TransactionType.expense) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [tx.amount, tx.accountId]);
      } else if (tx.type == TransactionType.income) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [tx.amount, tx.accountId]);
      } else if (tx.type == TransactionType.transfer && tx.toAccountId != null) {
        await txn.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [tx.amount, tx.accountId]);
        await txn.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [tx.amount, tx.toAccountId]);
      }

      await txn.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [tx.id],
      );
    });
  }

  Future<TransactionModel> duplicateTransaction(TransactionModel original) async {
    final now = DateTime.now();
    final newTx = original.copyWith(
      id: 'tx_${_uuid.v4().substring(0, 8)}',
      date: now,
      createdAt: now,
      updatedAt: now,
      note: '${original.note} (Copy)',
    );
    await insertTransaction(newTx);
    return newTx;
  }
}
