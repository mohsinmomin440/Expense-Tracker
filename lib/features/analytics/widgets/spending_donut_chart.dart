import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class SpendingDonutChart extends StatefulWidget {
  final Map<String, double> categoryExpenses;
  final String currencySymbol;
  final String currencyCode;

  const SpendingDonutChart({
    super.key,
    required this.categoryExpenses,
    required this.currencySymbol,
    required this.currencyCode,
  });

  @override
  State<SpendingDonutChart> createState() => _SpendingDonutChartState();
}

class _SpendingDonutChartState extends State<SpendingDonutChart> {
  int _touchedIndex = -1;

  final List<Color> _palette = const [
    Color(0xFFF97316),
    Color(0xFF10B981),
    Color(0xFFEC4899),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF0F766E),
    Color(0xFFEAB308),
    Color(0xFFD946EF),
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
    Color(0xFF6366F1),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = widget.categoryExpenses.values.fold(0.0, (s, a) => s + a);

    if (total == 0) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        child: Text(
          'No expense data to analyze for this period',
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            fontSize: 13,
          ),
        ),
      );
    }

    final entries = widget.categoryExpenses.entries.toList();

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          _touchedIndex = -1;
                          return;
                        }
                        _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 52,
                  sections: List.generate(entries.length, (i) {
                    final isTouched = i == _touchedIndex;
                    final fontSize = isTouched ? 14.0 : 11.0;
                    final radius = isTouched ? 48.0 : 42.0;
                    final color = _palette[i % _palette.length];
                    final pct = (entries[i].value / total) * 100;

                    return PieChartSectionData(
                      color: color,
                      value: entries[i].value,
                      title: pct >= 5 ? '${pct.toStringAsFixed(0)}%' : '',
                      radius: radius,
                      titleStyle: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatCompact(
                      total,
                      symbol: widget.currencySymbol,
                      currencyCode: widget.currencyCode,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Legend Grid
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: List.generate(entries.length, (i) {
            final color = _palette[i % _palette.length];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  entries[i].key,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
