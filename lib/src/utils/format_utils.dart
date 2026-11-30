// lib/src/utils/format_utils.dart

import 'package:my_daily_expense_tracker/src/models/expense.dart';

/// Formatting helpers for console output.
class Fmt {
  Fmt._();

  static const String currencySymbol = '\$';

  static String money(double value) =>
      '$currencySymbol${value.toStringAsFixed(2)}';

  static String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  static String progressBar(double percent, {int width = 20}) {
    final clamped = percent.clamp(0, 100);
    final filled = (clamped / 100 * width).round();
    final empty = width - filled;
    return '[${'█' * filled}${'░' * empty}]';
  }

  static String tableHeader(List<String> columns, List<int> widths) {
    final sb = StringBuffer();
    for (var i = 0; i < columns.length; i++) {
      sb.write(columns[i].padRight(widths[i]));
      if (i < columns.length - 1) sb.write('  ');
    }
    sb.writeln();
    sb.write(widths.map((w) => '─' * w).join('  '));
    return sb.toString();
  }

  static String expenseRow(Expense e, int index) {
    return '  ${index.toString().padLeft(3)}. ${e.toString()}';
  }

  static String center(String text, int width) {
    if (text.length >= width) return text;
    final pad = width - text.length;
    final left = pad ~/ 2;
    final right = pad - left;
    return ' ' * left + text + ' ' * right;
  }

  static String banner(String title) {
    final line = '═' * (title.length + 4);
    return '╔$line╗\n║  $title  ║\n╚$line╝';
  }
}