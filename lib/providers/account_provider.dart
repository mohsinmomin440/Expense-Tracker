import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/account_model.dart';
import '../data/repositories/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository();
});

class AccountNotifier extends StateNotifier<List<AccountModel>> {
  final AccountRepository _repo;

  AccountNotifier(this._repo) : super([]) {
    loadAccounts();
  }

  Future<void> loadAccounts() async {
    final accounts = await _repo.getAllAccounts();
    state = accounts;
  }

  Future<void> addAccount(AccountModel account) async {
    await _repo.insertAccount(account);
    await loadAccounts();
  }

  Future<void> updateAccount(AccountModel account) async {
    await _repo.updateAccount(account);
    await loadAccounts();
  }

  Future<void> deleteAccount(String id) async {
    await _repo.deleteAccount(id);
    await loadAccounts();
  }

  Future<void> transferFunds({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
  }) async {
    await _repo.transferFunds(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
    );
    await loadAccounts();
  }
}

final accountProvider = StateNotifierProvider<AccountNotifier, List<AccountModel>>((ref) {
  final repo = ref.watch(accountRepositoryProvider);
  return AccountNotifier(repo);
});

/// Net balance across all accounts (Credit card can be negative liability)
final totalNetBalanceProvider = Provider<double>((ref) {
  final accounts = ref.watch(accountProvider);
  if (accounts.isEmpty) return 0.0;
  return accounts.fold(0.0, (sum, acc) => sum + acc.balance);
});
