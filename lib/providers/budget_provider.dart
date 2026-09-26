import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/budget_model.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/budget_repository.dart';
import 'transaction_provider.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

class BudgetNotifier extends StateNotifier<List<BudgetModel>> {
  final BudgetRepository _repo;

  BudgetNotifier(this._repo) : super([]) {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    final list = await _repo.getAllBudgets();
    state = list;
  }

  Future<void> addBudget(BudgetModel budget) async {
    await _repo.insertBudget(budget);
    await loadBudgets();
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _repo.updateBudget(budget);
    await loadBudgets();
  }

  Future<void> deleteBudget(String id) async {
    await _repo.deleteBudget(id);
    await loadBudgets();
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, List<BudgetModel>>((ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repo);
});

enum BudgetStatus { normal, nearLimit, exceeded }

class BudgetProgress {
  final BudgetModel budget;
  final double spent;
  final double remaining;
  final double percentage;
  final BudgetStatus status;

  BudgetProgress({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentage,
    required this.status,
  });
}

final budgetProgressListProvider = Provider<List<BudgetProgress>>((ref) {
  final budgets = ref.watch(budgetProvider);
  final transactions = ref.watch(transactionProvider);

  return budgets.map((budget) {
    double spent = 0;

    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;

      bool matchesTime = false;
      if (budget.period == BudgetPeriod.monthly) {
        matchesTime = tx.date.year == budget.year && tx.date.month == budget.month;
      } else {
        matchesTime = tx.date.year == budget.year;
      }

      if (!matchesTime) continue;

      if (budget.isOverall) {
        spent += tx.amount;
      } else if (tx.categoryId == budget.categoryId) {
        spent += tx.amount;
      }
    }

    final percentage = budget.amount > 0 ? (spent / budget.amount) * 100 : 0.0;
    final remaining = budget.amount - spent;

    BudgetStatus status;
    if (percentage >= 100) {
      status = BudgetStatus.exceeded;
    } else if (percentage >= 75) {
      status = BudgetStatus.nearLimit;
    } else {
      status = BudgetStatus.normal;
    }

    return BudgetProgress(
      budget: budget,
      spent: spent,
      remaining: remaining,
      percentage: percentage,
      status: status,
    );
  }).toList();
});
