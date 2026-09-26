import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats amount in Indian numbering system if currency is INR, or standard international format.
  /// Example INR: 125000 -> ₹1,25,000
  /// Example USD: 125000 -> $125,000
  static String format(double amount, {String symbol = '₹', String currencyCode = 'INR', bool showSign = false}) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();

    String formattedNumber;

    if (currencyCode.toUpperCase() == 'INR') {
      formattedNumber = _formatIndianNumber(absAmount);
    } else {
      final formatter = NumberFormat('#,##0.00', 'en_US');
      // If amount has no decimals, omit .00
      if (absAmount % 1 == 0) {
        formattedNumber = NumberFormat('#,##0', 'en_US').format(absAmount);
      } else {
        formattedNumber = formatter.format(absAmount);
      }
    }

    final sign = isNegative ? '-' : (showSign ? '+' : '');
    return '$sign$symbol$formattedNumber';
  }

  /// Indian Numbering format:
  /// Last 3 digits grouped, then grouped by 2 digits.
  /// E.g. 1000 -> 1,000
  /// 10000 -> 10,000
  /// 100000 -> 1,00,000
  /// 10000000 -> 1,00,00,000
  static String _formatIndianNumber(double value) {
    final isDecimal = value % 1 != 0;
    final intPart = value.toInt().toString();
    final decimalPart = isDecimal ? '.${(value - value.toInt()).toStringAsFixed(2).substring(2)}' : '';

    if (intPart.length <= 3) {
      return '$intPart$decimalPart';
    }

    final lastThree = intPart.substring(intPart.length - 3);
    final rest = intPart.substring(0, intPart.length - 3);

    // Group rest in 2 digits from right to left
    final buffer = StringBuffer();
    var count = 0;
    for (var i = rest.length - 1; i >= 0; i--) {
      buffer.write(rest[i]);
      count++;
      if (count == 2 && i != 0) {
        buffer.write(',');
        count = 0;
      }
    }

    final formattedRest = buffer.toString().split('').reversed.join('');
    return '$formattedRest,$lastThree$decimalPart';
  }

  /// Compact formatting for charts and badges (e.g., ₹25K, ₹1.2L, ₹1.5Cr)
  static String formatCompact(double amount, {String symbol = '₹', String currencyCode = 'INR'}) {
    final absAmount = amount.abs();
    final sign = amount < 0 ? '-' : '';

    if (currencyCode.toUpperCase() == 'INR') {
      if (absAmount >= 10000000) {
        return '$sign$symbol${(absAmount / 10000000).toStringAsFixed(1)}Cr';
      } else if (absAmount >= 100000) {
        return '$sign$symbol${(absAmount / 100000).toStringAsFixed(1)}L';
      } else if (absAmount >= 1000) {
        return '$sign$symbol${(absAmount / 1000).toStringAsFixed(1)}K';
      }
      return '$sign$symbol${absAmount.toInt()}';
    } else {
      if (absAmount >= 1000000) {
        return '$sign$symbol${(absAmount / 1000000).toStringAsFixed(1)}M';
      } else if (absAmount >= 1000) {
        return '$sign$symbol${(absAmount / 1000).toStringAsFixed(1)}K';
      }
      return '$sign$symbol${absAmount.toInt()}';
    }
  }
}
