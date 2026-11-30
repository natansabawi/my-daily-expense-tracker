// lib/src/services/expense_tracker.dart

import 'dart:async';

import 'package:my_daily_expense_tracker/src/models/expense.dart';
import 'package:my_daily_expense_tracker/src/models/budget.dart';
import 'package:my_daily_expense_tracker/src/models/category.dart';
import 'package:my_daily_expense_tracker/src/services/storage_service.dart';
import 'package:my_daily_expense_tracker/src/utils/exceptions.dart';

/// Core business logic for tracking expenses.
class ExpenseTracker {
  final StorageService storage;

  final List<Expense> _expenses = [];
  final List<Budget> _budgets = [];
  final Set<String> _categories = {...Category.builtInLabels};

  bool _loaded = false;

  ExpenseTracker({StorageService? storage})
      : storage = storage ?? StorageService();

  // ─── State access ─────────────────────────────────────────────

  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Budget> get budgets => List.unmodifiable(_budgets);
  List<String> get categories => _categories.toList()..sort();
  int get count => _expenses.length;
  bool get isLoaded => _loaded;

  // ─── Loading / saving ─────────────────────────────────────────

  Future<void> load() async {
    final loadedExpenses = await storage.loadExpenses();
    final loadedBudgets = await storage.loadBudgets();

    _expenses
      ..clear()
      ..addAll(loadedExpenses);
    _budgets
      ..clear()
      ..addAll(loadedBudgets);

    for (final e in _expenses) {
      _categories.add(e.category);
    }
    _loaded = true;
  }

  Future<void> save() async {
    await storage.saveExpenses(_expenses);
    await storage.saveBudgets(_budgets);
  }

  // ─── Categories ───────────────────────────────────────────────

  void addCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const InvalidInputException('Category name cannot be empty.');
    }
    _categories.add(trimmed);
  }

  bool removeCategory(String name) {
    final trimmed = name.trim();
    if (Category.builtInLabels
        .any((l) => l.toLowerCase() == trimmed.toLowerCase())) {
      return false; // cannot remove built-in
    }
    // Only remove if no expense uses it.
    final inUse = _expenses.any(
        (e) => e.category.toLowerCase() == trimmed.toLowerCase());
    if (inUse) return false;
    final exists = _categories.any((c) => c.toLowerCase() == trimmed.toLowerCase());
    if (!exists) return false;
    _categories.removeWhere((c) => c.toLowerCase() == trimmed.toLowerCase());
    return true;
  }

  // ─── CRUD ─────────────────────────────────────────────────────

  /// Adds an expense and returns it. Throws [BudgetExceededException] if a
  /// budget limit is exceeded (expense is still added).
  Expense addExpense(Expense expense) {
    expense.validate();
    _expenses.add(expense);
    _categories.add(expense.category);
    return expense;
  }

  Expense? getById(String id) {
    try {
      return _expenses.firstWhere((e) => e.id == id);
    } on StateError {
      return null;
    }
  }

  Expense updateExpense(String id, Expense updated) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) throw ExpenseNotFoundException(id);
    updated.validate();
    // keep original id & date unless overridden
    final merged = updated.copyWith(id: id);
    _expenses[index] = merged;
    _categories.add(merged.category);
    return merged;
  }

  bool deleteExpense(String id) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return false;
    _expenses.removeAt(index);
    return true;
  }

  void clearAll() => _expenses.clear();

  // ─── Filtering ───────────────────────────────────────────────

  List<Expense> getAll() => List.unmodifiable(_expenses);

  List<Expense> getByCategory(String category) {
    final normalized = category.trim().toLowerCase();
    return _expenses
        .where((e) => e.category.toLowerCase() == normalized)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> getByDateRange(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return _expenses.where((x) => !x.date.isBefore(s) && !x.date.isAfter(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> getToday() {
    final now = DateTime.now();
    return getByDateRange(now, now);
  }

  List<Expense> getThisWeek() {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    return getByDateRange(start, now);
  }

  List<Expense> getThisMonth() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    return getByDateRange(start, end);
  }

  List<Expense> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAll();
    return _expenses
        .where((e) =>
            e.description.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            e.tags.any((t) => t.toLowerCase().contains(q)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ─── Totals ───────────────────────────────────────────────────

  double getTotal() => _expenses.fold(0.0, (s, e) => s + e.amount);

  double getTotalByCategory(String category) =>
      getByCategory(category).fold(0.0, (s, e) => s + e.amount);

  double getTotalByDateRange(DateTime start, DateTime end) =>
      getByDateRange(start, end).fold(0.0, (s, e) => s + e.amount);

  // ─── Summary / stats ──────────────────────────────────────────

  Map<String, double> getCategorySummary() {
    final summary = <String, double>{};
    for (final e in _expenses) {
      summary[e.category] = (summary[e.category] ?? 0) + e.amount;
    }
    return summary;
  }

  /// Returns a sorted list of (category, amount, percent) triples.
  List<CategoryTotal> getCategoryTotals() {
    final summary = getCategorySummary();
    final total = getTotal();
    final list = summary.entries
        .map((e) => CategoryTotal(
              category: e.key,
              amount: e.value,
              percent: total == 0 ? 0 : (e.value / total * 100),
            ))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  ExpenseStats getStats() {
    if (_expenses.isEmpty) {
      return const ExpenseStats(
        count: 0,
        total: 0,
        average: 0,
        highest: null,
        lowest: null,
      );
    }
    final amounts = _expenses.map((e) => e.amount).toList();
    final total = amounts.fold(0.0, (s, a) => s + a);
    final highest = _expenses.reduce(
        (a, b) => a.amount >= b.amount ? a : b);
    final lowest = _expenses.reduce(
        (a, b) => a.amount <= b.amount ? a : b);
    return ExpenseStats(
      count: _expenses.length,
      total: total,
      average: total / _expenses.length,
      highest: highest,
      lowest: lowest,
    );
  }

  // ─── Budgets ──────────────────────────────────────────────────

  void setBudget(Budget budget) {
    if (budget.limit <= 0) {
      throw const InvalidInputException('Budget limit must be positive.');
    }
    final idx = _budgets.indexWhere(
        (b) => b.category.toLowerCase() == budget.category.toLowerCase());
    if (idx == -1) {
      _budgets.add(budget);
    } else {
      _budgets[idx] = budget;
    }
  }

  bool removeBudget(String category) {
    final idx = _budgets.indexWhere(
        (b) => b.category.toLowerCase() == category.toLowerCase());
    if (idx == -1) return false;
    _budgets.removeAt(idx);
    return true;
  }

  /// Returns list of budget statuses with spent amounts.
  List<BudgetStatus> getBudgetStatuses() {
    return _budgets.map((b) {
      final spent = b.isOverall
          ? getTotal()
          : getTotalByCategory(b.category);
      return BudgetStatus(budget: b, spent: spent);
    }).toList();
  }

  /// Returns budgets that are currently exceeded.
  List<BudgetStatus> getExceededBudgets() {
    return getBudgetStatuses().where((s) => s.isExceeded).toList();
  }

  // ─── Export ───────────────────────────────────────────────────

  Future<String> exportCsv({String? filePath}) =>
      storage.exportCsv(_expenses, filePath: filePath);
}

// ─── Helper value classes ────────────────────────────────────────

class CategoryTotal {
  final String category;
  final double amount;
  final double percent;
  const CategoryTotal({
    required this.category,
    required this.amount,
    required this.percent,
  });
}

class ExpenseStats {
  final int count;
  final double total;
  final double average;
  final Expense? highest;
  final Expense? lowest;
  const ExpenseStats({
    required this.count,
    required this.total,
    required this.average,
    required this.highest,
    required this.lowest,
  });
}

class BudgetStatus {
  final Budget budget;
  final double spent;
  BudgetStatus({required this.budget, required this.spent});

  double get remaining => budget.limit - spent;
  double get percentUsed =>
      budget.limit == 0 ? 0 : (spent / budget.limit * 100);
  bool get isExceeded => spent > budget.limit;
  bool get isWarning => !isExceeded && percentUsed >= 80;
}