import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/recurring_model.dart';
import '../models/transaction_model.dart';
import 'transaction_repository.dart';

class RecurringRepository {
  final AppDatabase _db = AppDatabase();
  final TransactionRepository _txRepo = TransactionRepository();
  final Uuid _uuid = const Uuid();

  Future<List<RecurringTransactionModel>> getAllRecurring() async {
    final db = await _db.database;
    final maps = await db.query('recurring_transactions', orderBy: 'nextDueDate ASC');
    return maps.map((m) => RecurringTransactionModel.fromMap(m)).toList();
  }

  Future<void> insertRecurring(RecurringTransactionModel model) async {
    final db = await _db.database;
    await db.insert(
      'recurring_transactions',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateRecurring(RecurringTransactionModel model) async {
    final db = await _db.database;
    await db.update(
      'recurring_transactions',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<void> deleteRecurring(String id) async {
    final db = await _db.database;
    await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Automatically generates transactions for recurring schedules that have come due
  Future<int> processDueRecurring() async {
    final now = DateTime.now();
    final recurringList = await getAllRecurring();
    int generatedCount = 0;

    for (final item in recurringList) {
      if (!item.isActive) continue;
      if (item.endDate != null && now.isAfter(item.endDate!)) continue;

      if (item.nextDueDate.isBefore(now) || item.nextDueDate.isAtSameMomentAs(now)) {
        // Create the actual transaction
        final newTx = TransactionModel(
          id: 'tx_rec_${_uuid.v4().substring(0, 8)}',
          type: item.type,
          amount: item.amount,
          categoryId: item.categoryId,
          categoryName: item.categoryName,
          categoryIcon: item.categoryIcon,
          categoryColor: item.categoryColor,
          accountId: item.accountId,
          accountName: item.accountName,
          paymentMethod: item.paymentMethod,
          note: '${item.title} (Recurring)',
          date: item.nextDueDate,
          createdAt: now,
          updatedAt: now,
          recurringTransactionId: item.id,
        );

        await _txRepo.insertTransaction(newTx);
        generatedCount++;

        // Compute next due date
        final nextDate = item.calculateNextDate(item.nextDueDate);
        final updatedItem = item.copyWith(
          lastCreatedDate: now,
          nextDueDate: nextDate,
        );
        await updateRecurring(updatedItem);
      }
    }

    return generatedCount;
  }
}
