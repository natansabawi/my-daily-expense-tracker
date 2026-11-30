// bin/main.dart

import 'dart:io';

import 'package:my_daily_expense_tracker/tracker.dart';
import 'package:my_daily_expense_tracker/expense.dart';

final tracker = ExpenseTracker();

Future<void> main() async {
  // Load any previously saved expenses.
  try {
    await tracker.load();
    print('📂 Loaded ${tracker.count} saved expense(s).');
  } catch (e) {
    print('⚠️  Could not load saved data: $e');
  }

  printBanner();

  while (true) {
    printMenu();
    stdout.write('  👉 Enter your choice: ');
    final choice = stdin.readLineSync()?.trim();

    switch (choice) {
      case '1':
        await handleAdd();
      case '2':
        handleViewAll();
      case '3':
        handleFilterByCategory();
      case '4':
        handleTotal();
      case '5':
        handleCategorySummary();
      case '6':
        await handleDelete();
      case '7':
        print('\n👋 Goodbye! Keep tracking those expenses!\n');
        await tracker.save();
        exit(0);
      default:
        print('\n⚠️  Invalid choice. Please enter 1–7.\n');
    }
  }
}

// ─── Handlers ────────────────────────────────────────────────────

Future<void> handleAdd() async {
  print('\n──── ➕ Add New Expense ────');

  stdout.write('  👉 Amount (e.g. 12.50): ');
  final amountStr = stdin.readLineSync();
  final amount = double.tryParse(amountStr ?? '');
  if (amount == null || amount <= 0) {
    print('  ❌ Invalid amount.');
    return;
  }

  stdout.write('  👉 Category (Food/Transport/Other): ');
  final category = stdin.readLineSync()?.trim() ?? '';
  if (category.isEmpty) {
    print('  ❌ Category cannot be empty.');
    return;
  }

  stdout.write('  👉 Description: ');
  final description = stdin.readLineSync()?.trim() ?? '';
  if (description.isEmpty) {
    print('  ❌ Description cannot be empty.');
    return;
  }

  final expense = Expense(
    amount: amount,
    category: category,
    description: description,
  );

  try {
    tracker.add(expense);
    await tracker.save();
    print('  ✅ Added: $expense');
  } on ArgumentError catch (e) {
    print('  ❌ ${e.message}');
  }
}

void handleViewAll() {
  print('\n──── 📋 All Expenses (${tracker.count}) ────');
  final expenses = tracker.all;

  if (expenses.isEmpty) {
    print('  📭 No expenses recorded yet.');
    return;
  }

  for (var i = 0; i < expenses.length; i++) {
    print('  ${i + 1}. ${expenses[i]}');
  }
  print('\n  💰 Grand Total: \$${tracker.total.toStringAsFixed(2)}');
}

void handleFilterByCategory() {
  print('\n──── 🔍 Filter by Category ────');
  stdout.write('  👉 Category: ');
  final category = stdin.readLineSync()?.trim() ?? '';
  if (category.isEmpty) {
    print('  ❌ Category cannot be empty.');
    return;
  }

  final filtered = tracker.byCategory(category);
  if (filtered.isEmpty) {
    print('  📭 No expenses for "$category".');
    return;
  }

  for (var i = 0; i < filtered.length; i++) {
    print('  ${i + 1}. ${filtered[i]}');
  }
  print('\n  Subtotal: \$${tracker.totalByCategory(category).toStringAsFixed(2)}');
}

void handleTotal() {
  print('\n──── 💰 Total ────');
  print('  Number of expenses : ${tracker.count}');
  print('  Grand total        : \$${tracker.total.toStringAsFixed(2)}');
}

void handleCategorySummary() {
  print('\n──── 📊 Category Breakdown ────');
  final summary = tracker.categorySummary();

  if (summary.isEmpty) {
    print('  📭 No expenses to summarize.');
    return;
  }

  // Sort by amount, highest first.
  final sorted = summary.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  for (final entry in sorted) {
    final bar = '█' * (entry.value ~/ 5).clamp(1, 30);
    print('  ${entry.key.padRight(15)} '
        '\$${entry.value.toStringAsFixed(2).padLeft(8)}  $bar');
  }
  print('\n  Grand Total: \$${tracker.total.toStringAsFixed(2)}');
}

Future<void> handleDelete() async {
  print('\n──── 🗑️  Delete Expense ────');
  if (tracker.count == 0) {
    print('  📭 No expenses to delete.');
    return;
  }

  handleViewAll();
  stdout.write('  👉 Enter expense number to delete: ');
  final input = stdin.readLineSync();
  final index = int.tryParse(input ?? '');

  if (index == null || index < 1 || index > tracker.count) {
    print('  ❌ Invalid number.');
    return;
  }

  final expense = tracker.all[index - 1];
  stdout.write('  Delete "$expense"? (y/n): ');
  final confirm = stdin.readLineSync()?.trim().toLowerCase();
  if (confirm != 'y') {
    print('  Cancelled.');
    return;
  }

  final ok = tracker.delete(expense.id);
  if (ok) {
    await tracker.save();
    print('  ✅ Deleted.');
  } else {
    print('  ❌ Could not delete.');
  }
}

// ─── UI helpers ──────────────────────────────────────────────────

void printBanner() {
  print('''
╔══════════════════════════════════╗
║   💸 MY DAILY EXPENSE TRACKER   ║
║      Track every penny!         ║
╚══════════════════════════════════╝
''');
}

void printMenu() {
  print('''
┌─── MENU ──────────────────────┐
│  1. ➕  Add Expense           │
│  2. 📋  View All Expenses     │
│  3. 🔍  Filter by Category    │
│  4. 💰  View Total            │
│  5. 📊  Category Breakdown    │
│  6. 🗑️   Delete Expense       │
│  7. 🚪  Exit (auto-save)      │
└───────────────────────────────┘''');
}