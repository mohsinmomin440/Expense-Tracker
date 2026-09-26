import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';
import 'account_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

class TransactionNotifier extends StateNotifier<List<TransactionModel>> {
  final TransactionRepository _repo;
  final Ref _ref;

  TransactionNotifier(this._repo, this._ref) : super([]) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final list = await _repo.getAllTransactions();
    state = list;
  }

  Future<void> addTransaction(TransactionModel tx) async {
    await _repo.insertTransaction(tx);
    await loadTransactions();
    // Refresh accounts balances
    await _ref.read(accountProvider.notifier).loadAccounts();
  }

  Future<void> updateTransaction(TransactionModel oldTx, TransactionModel newTx) async {
    await _repo.updateTransaction(oldTx, newTx);
    await loadTransactions();
    await _ref.read(accountProvider.notifier).loadAccounts();
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    await _repo.deleteTransaction(tx);
    await loadTransactions();
    await _ref.read(accountProvider.notifier).loadAccounts();
  }

  Future<void> duplicateTransaction(TransactionModel tx) async {
    await _repo.duplicateTransaction(tx);
    await loadTransactions();
    await _ref.read(accountProvider.notifier).loadAccounts();
  }
}

final transactionProvider = StateNotifierProvider<TransactionNotifier, List<TransactionModel>>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionNotifier(repo, ref);
});

/// Filter State
class TransactionFilterState {
  final String searchQuery;
  final TransactionType? type; // null = all
  final String? categoryId;
  final String? accountId;
  final String? paymentMethod;
  final double? minAmount;
  final double? maxAmount;
  final DateTime? startDate;
  final DateTime? endDate;

  const TransactionFilterState({
    this.searchQuery = '',
    this.type,
    this.categoryId,
    this.accountId,
    this.paymentMethod,
    this.minAmount,
    this.maxAmount,
    this.startDate,
    this.endDate,
  });

  TransactionFilterState copyWith({
    String? searchQuery,
    TransactionType? type,
    bool clearType = false,
    String? categoryId,
    bool clearCategory = false,
    String? accountId,
    bool clearAccount = false,
    String? paymentMethod,
    bool clearPaymentMethod = false,
    double? minAmount,
    double? maxAmount,
    bool clearAmount = false,
    DateTime? startDate,
    DateTime? endDate,
    bool clearDates = false,
  }) {
    return TransactionFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      paymentMethod: clearPaymentMethod ? null : (paymentMethod ?? this.paymentMethod),
      minAmount: clearAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearAmount ? null : (maxAmount ?? this.maxAmount),
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
    );
  }

  bool get hasActiveFilters =>
      type != null ||
      categoryId != null ||
      accountId != null ||
      paymentMethod != null ||
      minAmount != null ||
      maxAmount != null ||
      startDate != null ||
      endDate != null;
}

class TransactionFilterNotifier extends StateNotifier<TransactionFilterState> {
  TransactionFilterNotifier() : super(const TransactionFilterState());

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setType(TransactionType? type) {
    if (type == null) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(type: type);
    }
  }

  void setCategory(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(categoryId: categoryId);
    }
  }

  void setAccount(String? accountId) {
    if (accountId == null) {
      state = state.copyWith(clearAccount: true);
    } else {
      state = state.copyWith(accountId: accountId);
    }
  }

  void setPaymentMethod(String? method) {
    if (method == null) {
      state = state.copyWith(clearPaymentMethod: true);
    } else {
      state = state.copyWith(paymentMethod: method);
    }
  }

  void setAmountRange(double? min, double? max) {
    if (min == null && max == null) {
      state = state.copyWith(clearAmount: true);
    } else {
      state = state.copyWith(minAmount: min, maxAmount: max);
    }
  }

  void setDateRange(DateTime? start, DateTime? end) {
    if (start == null && end == null) {
      state = state.copyWith(clearDates: true);
    } else {
      state = state.copyWith(startDate: start, endDate: end);
    }
  }

  void resetFilters() {
    state = const TransactionFilterState();
  }
}

final transactionFilterProvider =
    StateNotifierProvider<TransactionFilterNotifier, TransactionFilterState>((ref) {
  return TransactionFilterNotifier();
});

/// Filtered Transactions Provider
final filteredTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final allTransactions = ref.watch(transactionProvider);
  final filter = ref.watch(transactionFilterProvider);

  return allTransactions.where((tx) {
    // 1. Search Query
    if (filter.searchQuery.isNotEmpty) {
      final q = filter.searchQuery.toLowerCase();
      final matchNote = tx.note.toLowerCase().contains(q);
      final matchCat = tx.categoryName.toLowerCase().contains(q);
      final matchAcc = tx.accountName.toLowerCase().contains(q);
      final matchMethod = tx.paymentMethod.toLowerCase().contains(q);
      final matchAmount = tx.amount.toString().contains(q);
      if (!matchNote && !matchCat && !matchAcc && !matchMethod && !matchAmount) {
        return false;
      }
    }

    // 2. Type Filter
    if (filter.type != null && tx.type != filter.type) {
      return false;
    }

    // 3. Category Filter
    if (filter.categoryId != null && tx.categoryId != filter.categoryId) {
      return false;
    }

    // 4. Account Filter
    if (filter.accountId != null && tx.accountId != filter.accountId && tx.toAccountId != filter.accountId) {
      return false;
    }

    // 5. Payment Method
    if (filter.paymentMethod != null && tx.paymentMethod != filter.paymentMethod) {
      return false;
    }

    // 6. Amount Range
    if (filter.minAmount != null && tx.amount < filter.minAmount!) {
      return false;
    }
    if (filter.maxAmount != null && tx.amount > filter.maxAmount!) {
      return false;
    }

    // 7. Date Range
    if (filter.startDate != null) {
      final start = DateTime(filter.startDate!.year, filter.startDate!.month, filter.startDate!.day);
      if (tx.date.isBefore(start)) return false;
    }
    if (filter.endDate != null) {
      final end = DateTime(filter.endDate!.year, filter.endDate!.month, filter.endDate!.day, 23, 59, 59);
      if (tx.date.isAfter(end)) return false;
    }

    return true;
  }).toList();
});

/// Grouped Transactions Model
class DateGroupedTransactions {
  final DateTime date;
  final String dateHeader;
  final List<TransactionModel> transactions;
  final double dailyTotalExpense;
  final double dailyTotalIncome;

  DateGroupedTransactions({
    required this.date,
    required this.dateHeader,
    required this.transactions,
    required this.dailyTotalExpense,
    required this.dailyTotalIncome,
  });
}

/// Date-Grouped Filtered Transactions
final groupedTransactionsProvider = Provider<List<DateGroupedTransactions>>((ref) {
  final list = ref.watch(filteredTransactionsProvider);
  if (list.isEmpty) return [];

  final Map<String, List<TransactionModel>> groups = {};

  for (final tx in list) {
    final key = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
    groups.putIfAbsent(key, () => []).add(tx);
  }

  final sortedKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

  return sortedKeys.map((key) {
    final txs = groups[key]!;
    final date = txs.first.date;
    double dailyExpense = 0;
    double dailyIncome = 0;

    for (final t in txs) {
      if (t.type == TransactionType.expense) dailyExpense += t.amount;
      if (t.type == TransactionType.income) dailyIncome += t.amount;
    }

    return DateGroupedTransactions(
      date: date,
      dateHeader: key,
      transactions: txs,
      dailyTotalExpense: dailyExpense,
      dailyTotalIncome: dailyIncome,
    );
  }).toList();
});

/// Dashboard Summary Data
class DashboardSummary {
  final double currentBalance;
  final double monthlyIncome;
  final double monthlyExpense;
  final double previousMonthExpense;
  final double expensePercentageChange; // e.g. +12%
  final double monthlyBudget;
  final double budgetUsedPercentage;
  final List<TransactionModel> recentTransactions;

  DashboardSummary({
    required this.currentBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.previousMonthExpense,
    required this.expensePercentageChange,
    required this.monthlyBudget,
    required this.budgetUsedPercentage,
    required this.recentTransactions,
  });
}

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final transactions = ref.watch(transactionProvider);
  final netBalance = ref.watch(totalNetBalanceProvider);
  final now = DateTime.now();

  double curMonthIncome = 0;
  double curMonthExpense = 0;
  double prevMonthExpense = 0;

  final prevMonth = now.month == 1 ? 12 : now.month - 1;
  final prevYear = now.month == 1 ? now.year - 1 : now.year;

  for (final tx in transactions) {
    if (tx.date.year == now.year && tx.date.month == now.month) {
      if (tx.type == TransactionType.income) {
        curMonthIncome += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        curMonthExpense += tx.amount;
      }
    } else if (tx.date.year == prevYear && tx.date.month == prevMonth) {
      if (tx.type == TransactionType.expense) {
        prevMonthExpense += tx.amount;
      }
    }
  }

  double percentageChange = 0.0;
  if (prevMonthExpense > 0) {
    percentageChange = ((curMonthExpense - prevMonthExpense) / prevMonthExpense) * 100;
  }

  const double monthlyBudget = 50000.0;
  final budgetUsed = monthlyBudget > 0 ? (curMonthExpense / monthlyBudget) * 100 : 0.0;

  final recent = transactions.take(5).toList();

  return DashboardSummary(
    currentBalance: netBalance,
    monthlyIncome: curMonthIncome,
    monthlyExpense: curMonthExpense,
    previousMonthExpense: prevMonthExpense,
    expensePercentageChange: percentageChange,
    monthlyBudget: monthlyBudget,
    budgetUsedPercentage: budgetUsed,
    recentTransactions: recent,
  );
});
