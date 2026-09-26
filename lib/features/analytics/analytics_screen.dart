import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/settings_provider.dart';
import '../monthly/monthly_summary_screen.dart';
import '../yearly/yearly_summary_screen.dart';
import 'widgets/financial_insights_card.dart';
import 'widgets/income_expense_bar_chart.dart';
import 'widgets/monthly_trend_chart.dart';
import 'widgets/spending_donut_chart.dart';
import 'widgets/top_categories_list.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final monthlyData = ref.watch(monthlyAnalyticsProvider);
    final yearlyData = ref.watch(yearlyAnalyticsProvider);
    final dynamicInsights = ref.watch(dynamicFinancialInsightsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Analytics & Insights', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Monthly View',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MonthlySummaryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_graph_rounded),
            tooltip: 'Yearly View',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const YearlySummaryScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Navigation Banner
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MonthlySummaryScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.calendar_month_rounded, size: 20, color: AppColors.secondary),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Monthly View', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              SizedBox(height: 2),
                              Text('Detailed recap', style: TextStyle(fontSize: 11, color: AppColors.textSecondaryLight)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const YearlySummaryScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.bar_chart_rounded, size: 20, color: AppColors.primaryLight),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Yearly View', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              SizedBox(height: 2),
                              Text('Annual trends', style: TextStyle(fontSize: 11, color: AppColors.textSecondaryLight)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Dynamic Financial Insights
            FinancialInsightsCard(insights: dynamicInsights.insights),
            const SizedBox(height: 24),

            // Spending Distribution Card
            _buildChartCard(
              context,
              title: 'Spending Distribution',
              subtitle: 'Expenses by category this month',
              isDark: isDark,
              child: SpendingDonutChart(
                categoryExpenses: monthlyData.categoryExpenses,
                currencySymbol: settings.currencySymbol,
                currencyCode: settings.currencyCode,
              ),
            ),
            const SizedBox(height: 24),

            // Top Categories Card
            _buildChartCard(
              context,
              title: 'Top Categories',
              subtitle: 'Ranked spending habits from real data',
              isDark: isDark,
              child: TopCategoriesList(
                topCategories: dynamicInsights.topCategories,
                currencySymbol: settings.currencySymbol,
                currencyCode: settings.currencyCode,
              ),
            ),
            const SizedBox(height: 24),

            // Monthly Spending Trend
            _buildChartCard(
              context,
              title: 'Monthly Spending Trend',
              subtitle: 'Spending performance across the year',
              isDark: isDark,
              child: MonthlyTrendChart(
                monthlyExpenses: yearlyData.monthlyExpensesList,
                currencySymbol: settings.currencySymbol,
                currencyCode: settings.currencyCode,
              ),
            ),
            const SizedBox(height: 24),

            // Income vs Expense Bar Chart
            _buildChartCard(
              context,
              title: 'Income vs Expense',
              subtitle: '12-Month cash flow comparison',
              isDark: isDark,
              child: IncomeExpenseBarChart(
                incomeList: yearlyData.monthlyIncomeList,
                expenseList: yearlyData.monthlyExpensesList,
                currencySymbol: settings.currencySymbol,
                currencyCode: settings.currencyCode,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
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
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}
