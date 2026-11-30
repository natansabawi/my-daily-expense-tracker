// lib/src/services/storage_service.dart

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:my_daily_expense_tracker/src/models/expense.dart';
import 'package:my_daily_expense_tracker/src/models/budget.dart';
import 'package:my_daily_expense_tracker/src/utils/exceptions.dart';

/// Handles reading/writing tracker data to disk (JSON).
class StorageService {
  final String directoryPath;
  final String expensesFileName;
  final String budgetsFileName;

  StorageService({
    this.directoryPath = 'data',
    this.expensesFileName = 'expenses.json',
    this.budgetsFileName = 'budgets.json',
  });

  String get expensesPath => p.join(directoryPath, expensesFileName);
  String get budgetsPath => p.join(directoryPath, budgetsFileName);

  Future<void> ensureDirectory() async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  // ─── Expenses ─────────────────────────────────────────────────

  Future<List<Expense>> loadExpenses() async {
    await ensureDirectory();
    final file = File(expensesPath);
    if (!await file.exists()) return <Expense>[];

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) return <Expense>[];
      final decoded = jsonDecode(content);
      if (decoded is! List) {
        throw const StorageException('Expenses file is not a JSON array.');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Expense.fromMap)
          .toList();
    } on FormatException catch (e) {
      throw StorageException('Failed to parse expenses file: ${e.message}');
    } on IOException catch (e) {
      throw StorageException('Failed to read expenses file: $e');
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    await ensureDirectory();
    final file = File(expensesPath);
    final data = expenses.map((e) => e.toMap()).toList();
    try {
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
        flush: true,
      );
    } on IOException catch (e) {
      throw StorageException('Failed to save expenses file: $e');
    }
  }

  // ─── Budgets ──────────────────────────────────────────────────

  Future<List<Budget>> loadBudgets() async {
    await ensureDirectory();
    final file = File(budgetsPath);
    if (!await file.exists()) return <Budget>[];

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) return <Budget>[];
      final decoded = jsonDecode(content);
      if (decoded is! List) {
        throw const StorageException('Budgets file is not a JSON array.');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Budget.fromMap)
          .toList();
    } on FormatException catch (e) {
      throw StorageException('Failed to parse budgets file: ${e.message}');
    }
  }

  Future<void> saveBudgets(List<Budget> budgets) async {
    await ensureDirectory();
    final file = File(budgetsPath);
    final data = budgets.map((b) => b.toMap()).toList();
    try {
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
        flush: true,
      );
    } on IOException catch (e) {
      throw StorageException('Failed to save budgets file: $e');
    }
  }

  // ─── CSV export ───────────────────────────────────────────────

  Future<String> exportCsv(List<Expense> expenses, {String? filePath}) async {
    await ensureDirectory();
    final path = filePath ?? p.join(directoryPath, 'expenses.csv');
    final file = File(path);
    final buffer = StringBuffer()
      ..writeln('id,amount,category,description,date,tags');
    for (final e in expenses) {
      buffer.writeln(
        '${_csv(e.id)},${e.amount.toStringAsFixed(2)},'
        '${_csv(e.category)},${_csv(e.description)},'
        '${_csv(e.date.toIso8601String())},${_csv(e.tags.join(';'))}',
      );
    }
    await file.writeAsString(buffer.toString(), flush: true);
    return path;
  }

  String _csv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}