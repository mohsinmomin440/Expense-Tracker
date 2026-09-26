import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/recurring_model.dart';
import '../data/repositories/recurring_repository.dart';
import 'transaction_provider.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository();
});

class RecurringNotifier extends StateNotifier<List<RecurringTransactionModel>> {
  final RecurringRepository _repo;
  final Ref _ref;

  RecurringNotifier(this._repo, this._ref) : super([]) {
    loadRecurring();
  }

  Future<void> loadRecurring() async {
    final list = await _repo.getAllRecurring();
    state = list;
  }

  Future<void> addRecurring(RecurringTransactionModel model) async {
    await _repo.insertRecurring(model);
    await loadRecurring();
  }

  Future<void> updateRecurring(RecurringTransactionModel model) async {
    await _repo.updateRecurring(model);
    await loadRecurring();
  }

  Future<void> deleteRecurring(String id) async {
    await _repo.deleteRecurring(id);
    await loadRecurring();
  }

  Future<int> checkAndProcessDue() async {
    final count = await _repo.processDueRecurring();
    if (count > 0) {
      await loadRecurring();
      await _ref.read(transactionProvider.notifier).loadTransactions();
    }
    return count;
  }
}

final recurringProvider =
    StateNotifierProvider<RecurringNotifier, List<RecurringTransactionModel>>((ref) {
  final repo = ref.watch(recurringRepositoryProvider);
  return RecurringNotifier(repo, ref);
});
