import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class SpendingOverviewCard extends StatelessWidget {
  final double totalSpent;
  final double totalBudget;
  final double percentageUsed;
  final String currencySymbol;
  final String currencyCode;
  final VoidCallback onManageBudget;

  const SpendingOverviewCard({
    super.key,
    required this.totalSpent,
    required this.totalBudget,
    required this.percentageUsed,
    required this.currencySymbol,
    required this.currencyCode,
    required this.onManageBudget,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final remainingBudget = totalBudget - totalSpent;
    final normalizedProgress = (percentageUsed / 100).clamp(0.0, 1.0);

    Color progressColor = AppColors.accent;
    if (percentageUsed >= 100) {
      progressColor = AppColors.expense;
    } else if (percentageUsed >= 75) {
      progressColor = AppColors.warning;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Spending Overview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'This Month\'s Budget',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: onManageBudget,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Manage',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.secondaryLight : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Circular Progress Indicator
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: CircularProgressIndicator(
                      value: normalizedProgress,
                      strokeWidth: 8,
                      backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    '${percentageUsed.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: progressColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              // Spent & Budget values
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${CurrencyFormatter.format(totalSpent, symbol: currencySymbol, currencyCode: currencyCode)} / ${CurrencyFormatter.format(totalBudget, symbol: currencySymbol, currencyCode: currencyCode)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      remainingBudget >= 0
                          ? '${CurrencyFormatter.format(remainingBudget, symbol: currencySymbol, currencyCode: currencyCode)} remaining'
                          : '${CurrencyFormatter.format(remainingBudget.abs(), symbol: currencySymbol, currencyCode: currencyCode)} exceeded limit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: remainingBudget >= 0
                            ? (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)
                            : AppColors.expense,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${percentageUsed.toStringAsFixed(1)}% used of overall budget',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
