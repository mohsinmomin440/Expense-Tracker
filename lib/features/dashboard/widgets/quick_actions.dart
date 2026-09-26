import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onTransfer;
  final VoidCallback onScanReceipt;

  const QuickActions({
    super.key,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onTransfer,
    required this.onScanReceipt,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final actions = [
      {
        'label': 'Add Expense',
        'icon': Icons.arrow_outward_rounded,
        'color': AppColors.expense,
        'onTap': onAddExpense,
      },
      {
        'label': 'Add Income',
        'icon': Icons.arrow_downward_rounded,
        'color': AppColors.income,
        'onTap': onAddIncome,
      },
      {
        'label': 'Transfer',
        'icon': Icons.swap_horiz_rounded,
        'color': const Color(0xFF3B82F6),
        'onTap': onTransfer,
      },
      {
        'label': 'Scan Receipt',
        'icon': Icons.document_scanner_rounded,
        'color': AppColors.secondary,
        'onTap': onScanReceipt,
      },
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: actions.map((act) {
        final color = act['color'] as Color;
        final icon = act['icon'] as IconData;
        final label = act['label'] as String;
        final onTap = act['onTap'] as VoidCallback;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
