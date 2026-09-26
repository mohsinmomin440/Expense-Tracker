import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/transaction_model.dart';
import 'transaction_provider.dart';

/// Monthly Summary State
class MonthlyAnalyticsData {
  final DateTime selectedMonth;
  final double totalIncome;
  final double totalExpense;
  final double savings;
  final double savingsPercentage;
  final double budget;
  final double remainingBudget;
  final String highestSpendingDay;
  final String highestSpendingCategory;
  final double highestCategoryAmount;
  final double averageDailySpending;
  final Map<String, double> categoryExpenses;
  final Map<int, double> dailyExpenses; // day of month -> amount

  MonthlyAnalyticsData({
    required this.selectedMonth,
    required this.totalIncome,
    required this.totalExpense,
    required this.savings,
    required this.savingsPercentage,
    required this.budget,
    required this.remainingBudget,
    required this.highestSpendingDay,
    required this.highestSpendingCategory,
    required this.highestCategoryAmount,
    required this.averageDailySpending,
    required this.categoryExpenses,
    required this.dailyExpenses,
  });
}

class SelectedMonthNotifier extends StateNotifier<DateTime> {
  SelectedMonthNotifier() : super(DateTime(DateTime.now().year, DateTime.now().month, 1));

  void previousMonth() {
    state = DateTime(state.year, state.month - 1, 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1, 1);
  }

  void setMonth(DateTime date) {
    state = DateTime(date.year, date.month, 1);
  }
}

final selectedMonthProvider = StateNotifierProvider<SelectedMonthNotifier, DateTime>((ref) {
  return SelectedMonthNotifier();
});

final monthlyAnalyticsProvider = Provider<MonthlyAnalyticsData>((ref) {
  final selectedMonth = ref.watch(selectedMonthProvider);
  final transactions = ref.watch(transactionProvider);

  double totalIncome = 0;
  double totalExpense = 0;
  final Map<String, double> catExpenses = {};
  final Map<int, double> dayExpenses = {};

  final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
  for (int i = 1; i <= daysInMonth; i++) {
    dayExpenses[i] = 0.0;
  }

  for (final tx in transactions) {
    if (tx.date.year == selectedMonth.year && tx.date.month == selectedMonth.month) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        totalExpense += tx.amount;
        catExpenses[tx.categoryName] = (catExpenses[tx.categoryName] ?? 0) + tx.amount;
        dayExpenses[tx.date.day] = (dayExpenses[tx.date.day] ?? 0) + tx.amount;
      }
    }
  }

  final savings = totalIncome - totalExpense;
  final savingsPercent = totalIncome > 0 ? (savings / totalIncome) * 100 : 0.0;
  const budget = 50000.0; // Standard monthly target
  final remainingBudget = budget - totalExpense;

  // Highest spending day
  int highestDay = 1;
  double highestDayAmount = 0;
  dayExpenses.forEach((day, amount) {
    if (amount > highestDayAmount) {
      highestDayAmount = amount;
      highestDay = day;
    }
  });
  final highestSpendingDayStr = highestDayAmount > 0 ? 'Day $highestDay' : 'None';

  // Highest category
  String topCat = 'None';
  double topCatAmount = 0;
  catExpenses.forEach((cat, amount) {
    if (amount > topCatAmount) {
      topCatAmount = amount;
      topCat = cat;
    }
  });

  final avgDaily = totalExpense / daysInMonth;

  return MonthlyAnalyticsData(
    selectedMonth: selectedMonth,
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    savings: savings,
    savingsPercentage: savingsPercent,
    budget: budget,
    remainingBudget: remainingBudget,
    highestSpendingDay: highestSpendingDayStr,
    highestSpendingCategory: topCat,
    highestCategoryAmount: topCatAmount,
    averageDailySpending: avgDaily,
    categoryExpenses: catExpenses,
    dailyExpenses: dayExpenses,
  );
});

/// Yearly Analytics State
class YearlyAnalyticsData {
  final int selectedYear;
  final double annualIncome;
  final double annualExpenses;
  final double annualSavings;
  final double averageMonthlyExpense;
  final double averageMonthlyIncome;
  final List<double> monthlyExpensesList; // 12 elements
  final List<double> monthlyIncomeList; // 12 elements

  YearlyAnalyticsData({
    required this.selectedYear,
    required this.annualIncome,
    required this.annualExpenses,
    required this.annualSavings,
    required this.averageMonthlyExpense,
    required this.averageMonthlyIncome,
    required this.monthlyExpensesList,
    required this.monthlyIncomeList,
  });
}

class SelectedYearNotifier extends StateNotifier<int> {
  SelectedYearNotifier() : super(DateTime.now().year);

  void setYear(int year) {
    state = year;
  }
}

final selectedYearProvider = StateNotifierProvider<SelectedYearNotifier, int>((ref) {
  return SelectedYearNotifier();
});

final yearlyAnalyticsProvider = Provider<YearlyAnalyticsData>((ref) {
  final selectedYear = ref.watch(selectedYearProvider);
  final transactions = ref.watch(transactionProvider);

  double annualIncome = 0;
  double annualExpenses = 0;
  final List<double> monthlyExp = List.filled(12, 0.0);
  final List<double> monthlyInc = List.filled(12, 0.0);

  for (final tx in transactions) {
    if (tx.date.year == selectedYear) {
      final monthIdx = tx.date.month - 1;
      if (tx.type == TransactionType.income) {
        annualIncome += tx.amount;
        monthlyInc[monthIdx] += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        annualExpenses += tx.amount;
        monthlyExp[monthIdx] += tx.amount;
      }
    }
  }

  final savings = annualIncome - annualExpenses;
  final avgMonthlyExp = annualExpenses / 12;
  final avgMonthlyInc = annualIncome / 12;

  return YearlyAnalyticsData(
    selectedYear: selectedYear,
    annualIncome: annualIncome,
    annualExpenses: annualExpenses,
    annualSavings: savings,
    averageMonthlyExpense: avgMonthlyExp,
    averageMonthlyIncome: avgMonthlyInc,
    monthlyExpensesList: monthlyExp,
    monthlyIncomeList: monthlyInc,
  );
});

/// Top Category Breakdown Item
class TopCategoryItem {
  final String categoryName;
  final double amount;
  final double percentage;
  final int count;

  TopCategoryItem({
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.count,
  });
}

/// Dynamic Financial Insights & Top Categories
class DynamicFinancialInsights {
  final List<TopCategoryItem> topCategories;
  final List<String> insights;

  DynamicFinancialInsights({
    required this.topCategories,
    required this.insights,
  });
}

final dynamicFinancialInsightsProvider = Provider<DynamicFinancialInsights>((ref) {
  final transactions = ref.watch(transactionProvider);
  final now = DateTime.now();

  // Current month vs Previous month
  double currentMonthTotal = 0;
  double previousMonthTotal = 0;
  final Map<String, double> curCategoryTotals = {};
  final Map<String, int> curCategoryCounts = {};
  final Map<String, double> prevCategoryTotals = {};

  final prevMonth = now.month == 1 ? 12 : now.month - 1;
  final prevYear = now.month == 1 ? now.year - 1 : now.year;

  for (final tx in transactions) {
    if (tx.type != TransactionType.expense) continue;

    if (tx.date.year == now.year && tx.date.month == now.month) {
      currentMonthTotal += tx.amount;
      curCategoryTotals[tx.categoryName] = (curCategoryTotals[tx.categoryName] ?? 0) + tx.amount;
      curCategoryCounts[tx.categoryName] = (curCategoryCounts[tx.categoryName] ?? 0) + 1;
    } else if (tx.date.year == prevYear && tx.date.month == prevMonth) {
      previousMonthTotal += tx.amount;
      prevCategoryTotals[tx.categoryName] = (prevCategoryTotals[tx.categoryName] ?? 0) + tx.amount;
    }
  }

  // Top categories list
  final List<TopCategoryItem> topList = [];
  curCategoryTotals.forEach((cat, amount) {
    final pct = currentMonthTotal > 0 ? (amount / currentMonthTotal) * 100 : 0.0;
    topList.add(TopCategoryItem(
      categoryName: cat,
      amount: amount,
      percentage: pct,
      count: curCategoryCounts[cat] ?? 1,
    ));
  });

  topList.sort((a, b) => b.amount.compareTo(a.amount));

  // Dynamic Insights calculation
  final List<String> insights = [];

  if (topList.isNotEmpty) {
    final top = topList.first;
    insights.add('You spent the most on ${top.categoryName} this month (${top.percentage.toStringAsFixed(0)}% of total expenses).');
  }

  // Compare food or top category with previous month
  for (final top in topList.take(2)) {
    final prevAmt = prevCategoryTotals[top.categoryName] ?? 0;
    if (prevAmt > 0) {
      final change = ((top.amount - prevAmt) / prevAmt) * 100;
      if (change > 0) {
        insights.add('Your ${top.categoryName} spending increased by ${change.toStringAsFixed(1)}% compared with last month.');
      } else if (change < 0) {
        insights.add('Great job! Your ${top.categoryName} spending decreased by ${change.abs().toStringAsFixed(1)}% compared with last month.');
      }
    }
  }

  // Budget status insight
  const monthlyBudget = 50000.0;
  if (currentMonthTotal <= monthlyBudget) {
    final rem = monthlyBudget - currentMonthTotal;
    insights.add('You are within your monthly budget with ₹${rem.toStringAsFixed(0)} remaining.');
  } else {
    final over = currentMonthTotal - monthlyBudget;
    insights.add('Warning: You have exceeded your monthly budget by ₹${over.toStringAsFixed(0)}.');
  }

  // Savings rate
  if (currentMonthTotal < previousMonthTotal && previousMonthTotal > 0) {
    insights.add('Your savings rate improved compared with last month.');
  }

  if (insights.isEmpty) {
    insights.add('Track more expenses to generate personalized AI financial insights.');
  }

  return DynamicFinancialInsights(
    topCategories: topList.take(5).toList(),
    insights: insights,
  );
});
