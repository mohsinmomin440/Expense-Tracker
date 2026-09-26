import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/settings_provider.dart';
import '../monthly/monthly_summary_screen.dart';

class YearlySummaryScreen extends ConsumerWidget {
  const YearlySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final data = ref.watch(yearlyAnalyticsProvider);
    final yearNotifier = ref.read(selectedYearProvider.notifier);

    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Yearly Dashboard', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // Year Selector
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
                    onPressed: () => yearNotifier.setYear(data.selectedYear - 1),
                  ),
                  Text(
                    '${data.selectedYear}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => yearNotifier.setYear(data.selectedYear + 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Annual Highlights
            Row(
              children: [
                Expanded(
                  child: _buildYearMetric(
                    'Annual Income',
                    CurrencyFormatter.format(data.annualIncome, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    AppColors.income,
                    isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildYearMetric(
                    'Annual Expenses',
                    CurrencyFormatter.format(data.annualExpenses, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    AppColors.expense,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildYearMetric(
                    'Annual Savings',
                    CurrencyFormatter.format(data.annualSavings, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    data.annualSavings >= 0 ? AppColors.accent : AppColors.expense,
                    isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildYearMetric(
                    'Monthly Avg Expense',
                    CurrencyFormatter.format(data.averageMonthlyExpense, symbol: settings.currencySymbol, currencyCode: settings.currencyCode),
                    AppColors.secondary,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 12-Month Bar Chart with Tap interaction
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
                  const Text('12-Month Spending Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Tap any month below to inspect its detailed statement',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  const SizedBox(height: 20),
                  _buildYearlyBarChart(context, ref, data, settings.currencySymbol, settings.currencyCode, isDark),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 12-Month Table Breakdown
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
                itemBuilder: (context, idx) {
                  final exp = data.monthlyExpensesList[idx];
                  final inc = data.monthlyIncomeList[idx];

                  return InkWell(
                    onTap: () {
                      ref.read(selectedMonthProvider.notifier).setMonth(DateTime(data.selectedYear, idx + 1, 1));
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MonthlySummaryScreen()),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 50,
                            child: Text(
                              months[idx],
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '+${CurrencyFormatter.formatCompact(inc, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.income, fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '-${CurrencyFormatter.format(exp, symbol: settings.currencySymbol, currencyCode: settings.currencyCode)}',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildYearMetric(String title, String value, Color color, bool isDark) {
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
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildYearlyBarChart(
    BuildContext context,
    WidgetRef ref,
    YearlyAnalyticsData data,
    String symbol,
    String code,
    bool isDark,
  ) {
    double maxExp = 0;
    for (final v in data.monthlyExpensesList) {
      if (v > maxExp) maxExp = v;
    }
    if (maxExp == 0) maxExp = 50000;

    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(
            touchCallback: (event, response) {
              if (event is FlTapUpEvent && response != null && response.spot != null) {
                final monthIdx = response.spot!.touchedBarGroupIndex;
                ref.read(selectedMonthProvider.notifier).setMonth(DateTime(data.selectedYear, monthIdx + 1, 1));
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MonthlySummaryScreen()),
                );
              }
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx >= 0 && idx < months.length) {
                    return Text(
                      months[idx],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                interval: (maxExp / 3).clamp(1.0, double.infinity),
                getTitlesWidget: (val, _) {
                  return Text(
                    CurrencyFormatter.formatCompact(val, symbol: symbol, currencyCode: code),
                    style: TextStyle(fontSize: 9.5, color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: (maxExp / 3).clamp(1.0, double.infinity),
            getDrawingHorizontalLine: (_) => FlLine(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              strokeWidth: 0.8,
            ),
          ),
          barGroups: List.generate(12, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data.monthlyExpensesList[i],
                  color: AppColors.primary,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
