// lib/tracker.dart

import 'dart:convert';
import 'dart:io';

import 'expense.dart';

/// Holds all expenses and the operations on them.
class ExpenseTracker {
  final List<Expense> _expenses = [];

  // Where data is saved.
  final String filePath;

  ExpenseTracker({this.filePath = 'data/expenses.json'});

  // ── Read ──────────────────────────────────────────────────────

  List<Expense> get all => List.unmodifiable(_expenses);
  int get count => _expenses.length;

  double get total =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  // ── Create ────────────────────────────────────────────────────

  void add(Expense expense) {
    if (expense.amount <= 0) {
      throw ArgumentError('Amount must be positive.');
    }
    if (expense.category.trim().isEmpty) {
      throw ArgumentError('Category cannot be empty.');
    }
    if (expense.description.trim().isEmpty) {
      throw ArgumentError('Description cannot be empty.');
    }
    _expenses.add(expense);
  }

  // ── Delete ────────────────────────────────────────────────────

  bool delete(String id) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return false;
    _expenses.removeAt(index);
    return true;
  }

  // ── Filter / totals ──────────────────────────────────────────

  List<Expense> byCategory(String category) {
    return _expenses
        .where((e) => e.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  double totalByCategory(String category) {
    return byCategory(category).fold(0.0, (s, e) => s + e.amount);
  }

  // Spending per category, sorted highest first.
  Map<String, double> categorySummary() {
    final summary = <String, double>{};
    for (final e in _expenses) {
      summary[e.category] = (summary[e.category] ?? 0) + e.amount;
    }
    return summary;
  }

  // ── Persistence ──────────────────────────────────────────────

  Future<void> save() async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    final data = _expenses.map((e) => e.toMap()).toList();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(data),
      flush: true,
    );
  }

  Future<void> load() async {
    final file = File(filePath);
    if (!await file.exists()) return; // first run: nothing to load

    final content = await file.readAsString();
    if (content.trim().isEmpty) return;

    final decoded = jsonDecode(content) as List<dynamic>;
    _expenses
      ..clear()
      ..addAll(decoded.map((m) => Expense.fromMap(m as Map<String, dynamic>)));
  }
}