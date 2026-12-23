import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _vndFormat = NumberFormat('#,##0', 'vi_VN');

  /// Formats an integer VND amount as `1.500.000 ₫` (or `-1.500.000 ₫`).
  static String formatVnd(int amount, {bool showSymbol = true, bool showPlus = false}) {
    final absFormatted = _vndFormat.format(amount.abs()).replaceAll(',', '.');
    final prefix = amount < 0
        ? '-'
        : (showPlus && amount > 0 ? '+' : '');
    return showSymbol ? '$prefix$absFormatted ₫' : '$prefix$absFormatted';
  }

  /// Compact VND representation for calendar cells & chart axes (e.g. `1,5M`, `250k`).
  static String formatCompactVnd(int amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      final b = abs / 1000000000;
      return '$sign${_trimDecimal(b)}B';
    }
    if (abs >= 1000000) {
      final m = abs / 1000000;
      return '$sign${_trimDecimal(m)}M';
    }
    if (abs >= 1000) {
      final k = abs / 1000;
      return '$sign${_trimDecimal(k)}k';
    }
    return '$sign$abs';
  }

  static String _trimDecimal(double value) {
    final fixed = value >= 100 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }
}
