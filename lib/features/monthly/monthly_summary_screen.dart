import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/settings_provider.dart';
import '../analytics/widgets/spending_donut_chart.dart';

class MonthlySummaryScreen extends ConsumerWidget {
  const MonthlySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final data = ref.watch(monthlyAnalyticsProvider);
    final monthNotifier = ref.read(selectedMonthProvider.notifier);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Monthly Summary', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // Month Selector Header: < Previous Month | Selected Month | Next Month >
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => monthNotifier.previousMonth(),
                  ),
                  Text(
                    AppDateFormatter.formatMonthYear(data.selectedMonth),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => monthNotifier.nextMonth(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary Metric Cards Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    'Income',
                    CurrencyFormatter.format(data.totalIncome, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    AppColors.income,
                    isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    'Expenses',
                    CurrencyFormatter.format(data.totalExpense, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    AppColors.expense,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 0, height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    'Net Savings',
                    CurrencyFormatter.format(data.savings, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    data.savings >= 0 ? AppColors.accent : AppColors.expense,
                    isDark,
                    subtitle: '${data.savingsPercentage.toStringAsFixed(1)}% savings rate',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    'Budget Left',
                    CurrencyFormatter.format(data.remainingBudget, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    data.remainingBudget >= 0 ? AppColors.secondary : AppColors.expense,
                    isDark,
                    subtitle: 'of ${CurrencyFormatter.format(data.budget, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Highlights Row (Highest spending day, Highest category, Average daily)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                children: [
                  _buildHighlightRow(
                    'Highest Spending Day',
                    data.highestSpendingDay,
                    Icons.calendar_today_rounded,
                    isDark,
                  ),
                  const Divider(height: 20),
                  _buildHighlightRow(
                    'Top Category',
                    '${data.highestSpendingCategory} (${CurrencyFormatter.format(data.highestCategoryAmount, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)})',
                    Icons.category_rounded,
                    isDark,
                  ),
                  const Divider(height: 20),
                  _buildHighlightRow(
                    'Average Daily Spending',
                    CurrencyFormatter.format(data.averageDailySpending, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    Icons.timeline_rounded,
                    isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Expense by Category Donut
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Expense by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  SpendingDonutChart(
                    categoryExpenses: data.categoryExpenses,
                    currencySymbol: settings.currencySymbol,
                    currencyCode: settings.currencyCode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Daily Spending Chart
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Spending Pattern', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Spending fluctuations day-by-day',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  const SizedBox(height: 16),
                  _buildDailyBarChart(data.dailyExpenses, settings.currencySymbol, settings.currencyCode, isDark),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String title, String value, Color color, bool isDark, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHighlightRow(String label, String value, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 18, color: isDark ? AppColors.secondaryLight : AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildDailyBarChart(Map<int, double> dailyExpenses, String symbol, String code, bool isDark) {
    double maxDay = 0;
    for (final v in dailyExpenses.values) {
      if (v > maxDay) maxDay = v;
    }
    if (maxDay == 0) maxDay = 5000;

    final days = dailyExpenses.keys.toList()..sort();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => isDark ? AppColors.cardDark : AppColors.cardLight,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                interval: 5,
                getTitlesWidget: (val, _) {
                  final day = val.toInt();
                  if (day > 0 && day <= 31) {
                    return Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          barGroups: days.map((day) {
            final amt = dailyExpenses[day] ?? 0.0;
            return BarChartGroupData(
              x: day,
              barRods: [
                BarChartRodData(
                  toY: amt,
                  color: AppColors.secondary,
                  width: 5,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
