// lib/src/cli/console_ui.dart

import 'dart:io';

import 'package:my_daily_expense_tracker/src/models/expense.dart';
import 'package:my_daily_expense_tracker/src/models/budget.dart';
import 'package:my_daily_expense_tracker/src/services/expense_tracker.dart';
import 'package:my_daily_expense_tracker/src/utils/input_utils.dart';
import 'package:my_daily_expense_tracker/src/utils/format_utils.dart';

/// Interactive console user interface.
class ConsoleUI {
  final ExpenseTracker tracker;

  ConsoleUI(this.tracker);

  Future<void> run() async {
    _printBanner();
    if (!tracker.isLoaded) {
      await tracker.load();
    }

    // Budget alerts on startup
    _showBudgetAlerts();

    while (true) {
      _printMenu();
      final choice = readLine(prompt: '  👉 Enter your choice: ');
      if (choice == null) break;

      switch (choice.trim()) {
        case '1':
          await _handleAddExpense();
        case '2':
          _handleViewAll();
        case '3':
          _handleFilterByCategory();
        case '4':
          _handleFilterByDate();
        case '5':
          _handleSearch();
        case '6':
          _handleViewTotal();
        case '7':
          _handleCategoryBreakdown();
        case '8':
          _handleStats();
        case '9':
          await _handleEditExpense();
        case '10':
          await _handleDeleteExpense();
        case '11':
          await _handleBudgets();
        case '12':
          await _handleCategories();
        case '13':
          await _handleExportCsv();
        case '14':
          await _handleClearAll();
        case '0':
          await tracker.save();
          stdout.writeln('\n  👋 Goodbye! Keep tracking those expenses!\n');
          return;
        default:
          stdout.writeln('\n  ⚠️  Invalid choice. Please enter 0-14.\n');
      }
    }
  }

  // ─── Handlers ─────────────────────────────────────────────────

  Future<void> _handleAddExpense() async {
    stdout.writeln('\n  ──── ➕ Add New Expense ────');

    final amount = readPositiveDouble('Amount');
    stdout.writeln('  Available categories: ${tracker.categories.join(', ')}');
    final category = readRequiredString('Category');
    final description = readRequiredString('Description');
    final dateStr = readOptionalString('Date (YYYY-MM-DD, blank = today)');
    DateTime? date;
    if (dateStr != null) {
      date = DateTime.tryParse(dateStr);
      if (date == null) {
        stdout.writeln('  ⚠️  Invalid date format. Using today.');
        date = null;
      }
    }
    final tagsStr = readOptionalString('Tags (comma separated)');
    final tags = tagsStr
            ?.split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList() ??
        <String>[];

    // Ensure category exists
    if (!tracker.categories
        .any((c) => c.toLowerCase() == category.toLowerCase())) {
      tracker.addCategory(category);
    }

    final expense = Expense(
      amount: amount,
      category: category,
      description: description,
      date: date,
      tags: tags,
    );

    try {
      expense.validate();
    } on ArgumentError catch (e) {
      stdout.writeln('  ❌ ${e.message}');
      return;
    }

    tracker.addExpense(expense);
    await tracker.save();
    stdout.writeln('  ✅ Expense added successfully!');
    stdout.writeln('     $expense');

    // Budget check
    _checkBudgetForCategory(expense.category);
  }

  void _handleViewAll() {
    stdout.writeln('\n  ──── 📋 All Expenses (${tracker.count} total) ────');
    final expenses = tracker.getAll();
    if (expenses.isEmpty) {
      stdout.writeln('  📭 No expenses recorded yet.');
      pause();
      return;
    }
    for (var i = 0; i < expenses.length; i++) {
      stdout.writeln(Fmt.expenseRow(expenses[i], i + 1));
    }
    stdout.writeln('\n  💰 Grand Total: ${Fmt.money(tracker.getTotal())}');
    pause();
  }

  void _handleFilterByCategory() {
    stdout.writeln('\n  ──── 🔍 Filter by Category ────');
    stdout.writeln('  Available: ${tracker.categories.join(', ')}');
    final category = readRequiredString('Category');
    final filtered = tracker.getByCategory(category);
    if (filtered.isEmpty) {
      stdout.writeln('  📭 No expenses found for "$category".');
      pause();
      return;
    }
    for (var i = 0; i < filtered.length; i++) {
      stdout.writeln(Fmt.expenseRow(filtered[i], i + 1));
    }
    stdout.writeln(
        '\n  Subtotal: ${Fmt.money(tracker.getTotalByCategory(category))}');
    pause();
  }

  void _handleFilterByDate() {
    stdout.writeln('\n  ──── 📅 Filter by Date ────');
    stdout.writeln('  1. Today');
    stdout.writeln('  2. This week');
    stdout.writeln('  3. This month');
    stdout.writeln('  4. Custom range');
    final choice = readIntInRange('Choice', 1, 4);
    List<Expense> result;
    String label;
    switch (choice) {
      case 1:
        result = tracker.getToday();
        label = 'Today';
      case 2:
        result = tracker.getThisWeek();
        label = 'This week';
      case 3:
        result = tracker.getThisMonth();
        label = 'This month';
      default:
        stdout.write('  👉 Start date (YYYY-MM-DD): ');
        final s = DateTime.tryParse(stdin.readLineSync() ?? '');
        stdout.write('  👉 End date (YYYY-MM-DD): ');
        final e = DateTime.tryParse(stdin.readLineSync() ?? '');
        if (s == null || e == null) {
          stdout.writeln('  ❌ Invalid date(s).');
          pause();
          return;
        }
        result = tracker.getByDateRange(s, e);
        label = '${Fmt.date(s)} → ${Fmt.date(e)}';
    }
    stdout.writeln('\n  Results for $label (${result.length}):');
    if (result.isEmpty) {
      stdout.writeln('  📭 No expenses in this range.');
    } else {
      for (var i = 0; i < result.length; i++) {
        stdout.writeln(Fmt.expenseRow(result[i], i + 1));
      }
      final total = result.fold(0.0, (s, e) => s + e.amount);
      stdout.writeln('\n  Subtotal: ${Fmt.money(total)}');
    }
    pause();
  }

  void _handleSearch() {
    stdout.writeln('\n  ──── 🔎 Search ────');
    final query = readRequiredString('Search term');
    final result = tracker.search(query);
    if (result.isEmpty) {
      stdout.writeln('  📭 No matching expenses.');
    } else {
      for (var i = 0; i < result.length; i++) {
        stdout.writeln(Fmt.expenseRow(result[i], i + 1));
      }
    }
    pause();
  }

  void _handleStats() {
    stdout.writeln('\n  ──── 📈 Statistics ────');
    final stats = tracker.getStats();
    if (stats.count == 0) {
      stdout.writeln('  📭 No data yet.');
      pause();
      return;
    }
    stdout.writeln('  Count        : ${stats.count}');
    stdout.writeln('  Total        : ${Fmt.money(stats.total)}');
    stdout.writeln('  Average      : ${Fmt.money(stats.average)}');
    if (stats.highest != null) {
      stdout.writeln('  Highest      : ${stats.highest}');
    }
    if (stats.lowest != null) {
      stdout.writeln('  Lowest       : ${stats.lowest}');
    }
    final cats = tracker.getCategoryTotals();
    stdout.writeln('  Categories   : ${cats.length}');
    pause();
  }
  void _handleViewTotal() {
    stdout.writeln('\n  ──── 💰 Expense Summary ────');
    final stats = tracker.getStats();
    stdout.writeln('  Total expenses : ${stats.count}');
    stdout.writeln('  Grand total    : ${Fmt.money(stats.total)}');
    stdout.writeln('  Average        : ${Fmt.money(stats.average)}');
    if (stats.highest != null) {
      stdout.writeln('  Highest        : ${stats.highest}');
    }
    if (stats.lowest != null) {
      stdout.writeln('  Lowest         : ${stats.lowest}');
    }
    pause();
  }

  void _handleCategoryBreakdown() {
    stdout.writeln('\n  ──── 📊 Category Breakdown ────');
    final totals = tracker.getCategoryTotals();
    if (totals.isEmpty) {
      stdout.writeln('  📭 No expenses to summarize.');
      pause();
      return;
    }
    final grand = tracker.getTotal();
    for (final t in totals) {
      final bar = Fmt.progressBar(t.percent, width: 20);
      stdout.writeln(
          '  ${t.category.padRight(16)} ${Fmt.money(t.amount).padLeft(10)}  '
          '${t.percent.toStringAsFixed(1).padLeft(5)}%  $bar');
    }
    stdout.writeln('\n  Grand Total: ${Fmt.money(grand)}');
    pause();
  }

  Future<void> _handleEditExpense() async {
    stdout.writeln('\n  ──── ✏️  Edit Expense ────');
    if (tracker.count == 0) {
      stdout.writeln('  📭 No expenses to edit.');
      pause();
      return;
    }
    _handleViewAllNoPause();
    final id = readRequiredString('Expense ID (or number from list)');
    // Allow selecting by list number
    String targetId = id;
    final num = int.tryParse(id);
    if (num != null) {
      final all = tracker.getAll();
      if (num >= 1 && num <= all.length) {
        targetId = all[num - 1].id;
      }
    }
    final existing = tracker.getById(targetId);
    if (existing == null) {
      stdout.writeln('  ❌ Expense not found.');
      pause();
      return;
    }
    stdout.writeln('  Editing: $existing');
    stdout.writeln('  (Press Enter to keep current value)');

    final amountStr = readOptionalString('Amount [${existing.amount}]');
    final categoryStr = readOptionalString('Category [${existing.category}]');
    final descStr = readOptionalString('Description [${existing.description}]');
    final dateStr = readOptionalString('Date [${existing.formattedDate}]');

    double? amount;
    if (amountStr != null) {
      amount = double.tryParse(amountStr);
      if (amount == null || amount <= 0) {
        stdout.writeln('  ❌ Invalid amount. Aborting.');
        pause();
        return;
      }
    }
    DateTime? date;
    if (dateStr != null) {
      date = DateTime.tryParse(dateStr);
      if (date == null) {
        stdout.writeln('  ❌ Invalid date. Aborting.');
        pause();
        return;
      }
    }

    final updated = existing.copyWith(
      amount: amount,
      category: categoryStr ?? existing.category,
      description: descStr ?? existing.description,
      date: date ?? existing.date,
    );
    if (categoryStr != null &&
        !tracker.categories
            .any((c) => c.toLowerCase() == categoryStr.toLowerCase())) {
      tracker.addCategory(categoryStr);
    }

    try {
      tracker.updateExpense(targetId, updated);
      await tracker.save();
      stdout.writeln('  ✅ Expense updated.');
      stdout.writeln('     ${tracker.getById(targetId)}');
    } on ArgumentError catch (e) {
      stdout.writeln('  ❌ ${e.message}');
    }
    pause();
  }

  Future<void> _handleDeleteExpense() async {
    stdout.writeln('\n  ──── 🗑️  Delete Expense ────');
    if (tracker.count == 0) {
      stdout.writeln('  📭 No expenses to delete.');
      pause();
      return;
    }
    _handleViewAllNoPause();
    final id = readRequiredString('Expense ID (or number from list)');
    String targetId = id;
    final num = int.tryParse(id);
    if (num != null) {
      final all = tracker.getAll();
      if (num >= 1 && num <= all.length) {
        targetId = all[num - 1].id;
      }
    }
    final existing = tracker.getById(targetId);
    if (existing == null) {
      stdout.writeln('  ❌ Expense not found.');
      pause();
      return;
    }
    stdout.writeln('  $existing');
    if (!readConfirmation('Delete this expense?')) {
      stdout.writeln('  Cancelled.');
      pause();
      return;
    }
    final ok = tracker.deleteExpense(targetId);
    if (ok) {
      await tracker.save();
      stdout.writeln('  ✅ Deleted.');
    } else {
      stdout.writeln('  ❌ Could not delete.');
    }
    pause();
  }

  Future<void> _handleBudgets() async {
    while (true) {
      stdout.writeln('\n  ──── 🎯 Budgets ────');
      stdout.writeln('  1. View budget status');
      stdout.writeln('  2. Set a budget');
      stdout.writeln('  3. Remove a budget');
      stdout.writeln('  0. Back');
      final choice = readIntInRange('Choice', 0, 3);
      switch (choice) {
        case 1:
          _viewBudgetStatus();
        case 2:
          await _setBudget();
        case 3:
          await _removeBudget();
        case 0:
          return;
      }
    }
  }

  void _viewBudgetStatus() {
    final statuses = tracker.getBudgetStatuses();
    if (statuses.isEmpty) {
      stdout.writeln('  📭 No budgets set.');
      pause();
      return;
    }
    for (final s in statuses) {
      final icon = s.isExceeded
          ? '🔴'
          : (s.isWarning ? '🟡' : '🟢');
      stdout.writeln(
          '  $icon ${s.budget.category.padRight(14)} '
          '${Fmt.money(s.spent).padLeft(10)} / ${Fmt.money(s.budget.limit).padLeft(10)}  '
          '${Fmt.progressBar(s.percentUsed)} ${s.percentUsed.toStringAsFixed(0)}%');
      if (s.isExceeded) {
        stdout.writeln(
            '     ⚠️  Over by ${Fmt.money(s.spent - s.budget.limit)}');
      }
    }
    pause();
  }

  Future<void> _setBudget() async {
    stdout.writeln('  Categories: ${tracker.categories.join(', ')}, or ALL');
    final category = readRequiredString('Category (or ALL)');
    final limit = readPositiveDouble('Limit amount');
    stdout.writeln('  Periods: daily, weekly, monthly, yearly');
    final periodStr = readRequiredString('Period').toLowerCase();
    final period = BudgetPeriod.values.firstWhere(
      (p) => p.name == periodStr,
      orElse: () => BudgetPeriod.monthly,
    );
    tracker.setBudget(Budget(category: category, limit: limit, period: period));
    await tracker.save();
    stdout.writeln('  ✅ Budget set.');
    pause();
  }

  Future<void> _removeBudget() async {
    if (tracker.budgets.isEmpty) {
      stdout.writeln('  📭 No budgets to remove.');
      pause();
      return;
    }
    stdout.writeln('  Budgets: ${tracker.budgets.map((b) => b.category).join(', ')}');
    final category = readRequiredString('Category to remove');
    final ok = tracker.removeBudget(category);
    if (ok) {
      await tracker.save();
      stdout.writeln('  ✅ Removed.');
    } else {
      stdout.writeln('  ❌ Not found.');
    }
    pause();
  }

  Future<void> _handleCategories() async {
    while (true) {
      stdout.writeln('\n  ──── 🏷️  Categories ────');
      stdout.writeln('  Current: ${tracker.categories.join(', ')}');
      stdout.writeln('  1. Add category');
      stdout.writeln('  2. Remove category');
      stdout.writeln('  0. Back');
      final choice = readIntInRange('Choice', 0, 2);
      switch (choice) {
        case 1:
          final name = readRequiredString('New category name');
          tracker.addCategory(name);
          await tracker.save();
          stdout.writeln('  ✅ Added.');
        case 2:
          final name = readRequiredString('Category to remove');
          final ok = tracker.removeCategory(name);
          if (ok) {
            await tracker.save();
            stdout.writeln('  ✅ Removed.');
          } else {
            stdout.writeln('  ❌ Cannot remove (built-in or in use).');
          }
        case 0:
          return;
      }
    }
  }

  Future<void> _handleExportCsv() async {
    final path = await tracker.exportCsv();
    stdout.writeln('  ✅ Exported to $path');
    pause();
  }

  Future<void> _handleClearAll() async {
    if (tracker.count == 0) {
      stdout.writeln('  📭 Nothing to clear.');
      pause();
      return;
    }
    if (!readConfirmation('Delete ALL ${tracker.count} expenses?')) {
      stdout.writeln('  Cancelled.');
      pause();
      return;
    }
    tracker.clearAll();
    await tracker.save();
    stdout.writeln('  ✅ All expenses cleared.');
    pause();
  }

  // ─── Helpers ──────────────────────────────────────────────────

  void _handleViewAllNoPause() {
    final expenses = tracker.getAll();
    for (var i = 0; i < expenses.length; i++) {
      stdout.writeln(Fmt.expenseRow(expenses[i], i + 1));
    }
  }

  void _checkBudgetForCategory(String category) {
    final statuses = tracker.getBudgetStatuses();
    for (final s in statuses) {
      if (s.budget.category.toLowerCase() == category.toLowerCase() ||
          s.budget.isOverall) {
        if (s.isExceeded) {
          stdout.writeln(
              '  🔴 Budget exceeded for ${s.budget.category}: '
              '${Fmt.money(s.spent)} / ${Fmt.money(s.budget.limit)}');
        } else if (s.isWarning) {
          stdout.writeln(
              '  🟡 Budget warning for ${s.budget.category}: '
              '${s.percentUsed.toStringAsFixed(0)}% used');
        }
      }
    }
  }

  void _showBudgetAlerts() {
    final exceeded = tracker.getExceededBudgets();
    if (exceeded.isNotEmpty) {
      stdout.writeln('\n  ⚠️  Budget alerts on load:');
      for (final s in exceeded) {
        stdout.writeln(
            '     🔴 ${s.budget.category}: ${Fmt.money(s.spent)} / '
            '${Fmt.money(s.budget.limit)}');
      }
    }
  }

  void _printBanner() {
    stdout.writeln(Fmt.banner('💸 MY DAILY EXPENSE TRACKER'));
    stdout.writeln('  Track every penny. Save automatically.');
    stdout.writeln('');
  }

  void _printMenu() {
    stdout.writeln('''
  ┌─── MENU ────────────────────────────────────┐
  │  1.  ➕  Add Expense                        │
  │  2.  📋  View All Expenses                  │
  │  3.  🔍  Filter by Category                 │
  │  4.  📅  Filter by Date                     │
  │  5.  🔎  Search Expenses                    │
  │  6.  💰  View Total & Stats                 │
  │  7.  📊  Category Breakdown                 │
  │  8.  📈  Statistics                         │
  │  9.  ✏️   Edit Expense                       │
  │  10. 🗑️   Delete Expense                    │
  │  11. 🎯  Budgets                            │
  │  12. 🏷️   Categories                        │
  │  13. 📤  Export to CSV                      │
  │  14. 🧹  Clear All Expenses                 │
  │  0.  🚪  Exit (auto-save)                   │
  └─────────────────────────────────────────────┘''');
  }
}