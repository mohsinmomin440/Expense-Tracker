import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/analytics_provider.dart';

class TopCategoriesList extends StatelessWidget {
  final List<TopCategoryItem> topCategories;
  final String currencySymbol;
  final String currencyCode;

  const TopCategoriesList({
    super.key,
    required this.topCategories,
    required this.currencySymbol,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (topCategories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No expense data recorded yet',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: topCategories.length,
      separatorBuilder: (context, index) => Divider(
        color: isDark ? AppColors.borderDark : AppColors.borderLight,
        height: 16,
      ),
      itemBuilder: (context, index) {
        final item = topCategories[index];

        return Row(
          children: [
            // Ranking Badge (1, 2, 3...)
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: index == 0
                    ? AppColors.primary
                    : (isDark ? AppColors.cardDark : const Color(0xFFF1F5F9)),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: index == 0
                        ? Colors.white
                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Category Name & Transactions Count
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.categoryName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.count} ${item.count == 1 ? 'transaction' : 'transactions'} • ${item.percentage.toStringAsFixed(1)}% of total',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            // Amount
            Text(
              CurrencyFormatter.format(
                item.amount,
                symbol: currencySymbol,
                currencyCode: currencyCode,
              ),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }
}
