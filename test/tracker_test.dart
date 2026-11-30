// test/tracker_test.dart

import 'dart:io';
import 'package:test/test.dart';
import 'package:my_daily_expense_tracker/src/models/budget.dart';
import 'package:my_daily_expense_tracker/src/models/expense.dart';
import 'package:my_daily_expense_tracker/src/services/expense_tracker.dart';
import 'package:my_daily_expense_tracker/src/services/storage_service.dart';
import 'package:my_daily_expense_tracker/src/utils/exceptions.dart';

void main() {
  late Directory tempDir;
  late ExpenseTracker tracker;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('expense_test_');
    final storage = StorageService(directoryPath: tempDir.path);
    tracker = ExpenseTracker(storage: storage);
    await tracker.load();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Expense mk({double amount = 10, String category = 'Food', String desc = 'd'}) =>
      Expense(amount: amount, category: category, description: desc);

  group('ExpenseTracker CRUD', () {
    test('add and count', () {
      tracker.addExpense(mk());
      expect(tracker.count, 1);
    });

    test('getAll returns unmodifiable', () {
      tracker.addExpense(mk());
      final all = tracker.getAll();
      expect(() => all.add(mk()), throwsUnsupportedError);
    });

    test('getById returns expense', () {
      final e = tracker.addExpense(mk());
      expect(tracker.getById(e.id), isNotNull);
      expect(tracker.getById('nope'), isNull);
    });

    test('updateExpense modifies', () {
      final e = tracker.addExpense(mk(amount: 5));
      final updated = e.copyWith(amount: 9);
      tracker.updateExpense(e.id, updated);
      expect(tracker.getById(e.id)!.amount, 9);
    });

    test('updateExpense throws on missing id', () {
      expect(
        () => tracker.updateExpense('missing', mk()),
        throwsA(isA<ExpenseNotFoundException>()),
      );
    });

    test('deleteExpense removes', () {
      final e = tracker.addExpense(mk());
      expect(tracker.deleteExpense(e.id), isTrue);
      expect(tracker.count, 0);
      expect(tracker.deleteExpense(e.id), isFalse);
    });

    test('clearAll', () {
      tracker.addExpense(mk());
      tracker.addExpense(mk());
      tracker.clearAll();
      expect(tracker.count, 0);
    });
  });

  group('Filtering & totals', () {
    test('getByCategory case-insensitive', () {
      tracker.addExpense(mk(category: 'Food'));
      tracker.addExpense(mk(category: 'Transport'));
      expect(tracker.getByCategory('food').length, 1);
      expect(tracker.getByCategory('FOOD').length, 1);
    });

    test('getTotal', () {
      tracker.addExpense(mk(amount: 10));
      tracker.addExpense(mk(amount: 20));
      expect(tracker.getTotal(), 30);
    });

    test('getTotalByCategory', () {
      tracker.addExpense(mk(amount: 10, category: 'Food'));
      tracker.addExpense(mk(amount: 5, category: 'Food'));
      tracker.addExpense(mk(amount: 7, category: 'Transport'));
      expect(tracker.getTotalByCategory('Food'), 15);
    });

    test('getCategorySummary', () {
      tracker.addExpense(mk(amount: 10, category: 'Food'));
      tracker.addExpense(mk(amount: 5, category: 'Transport'));
      final s = tracker.getCategorySummary();
      expect(s['Food'], 10);
      expect(s['Transport'], 5);
    });

    test('search by description', () {
      tracker.addExpense(mk(desc: 'lunch with friends'));
      tracker.addExpense(mk(desc: 'bus ticket'));
      expect(tracker.search('lunch').length, 1);
      expect(tracker.search('zzz').length, 0);
    });
  });

  group('Stats', () {
    test('empty stats', () {
      final s = tracker.getStats();
      expect(s.count, 0);
      expect(s.total, 0);
      expect(s.highest, isNull);
    });

    test('stats with data', () {
      tracker.addExpense(mk(amount: 5));
      tracker.addExpense(mk(amount: 15));
      final s = tracker.getStats();
      expect(s.count, 2);
      expect(s.total, 20);
      expect(s.average, 10);
      expect(s.highest!.amount, 15);
      expect(s.lowest!.amount, 5);
    });
  });

  group('Budgets', () {
    test('set and status', () {
      tracker.addExpense(mk(amount: 80, category: 'Food'));
      tracker.setBudget(Budget(category: 'Food', limit: 100));
      final statuses = tracker.getBudgetStatuses();
      expect(statuses.length, 1);
      expect(statuses.first.spent, 80);
      expect(statuses.first.isExceeded, isFalse);
    });

    test('exceeded detection', () {
      tracker.addExpense(mk(amount: 120, category: 'Food'));
      tracker.setBudget(Budget(category: 'Food', limit: 100));
      expect(tracker.getExceededBudgets().length, 1);
    });

    test('remove budget', () {
      tracker.setBudget(Budget(category: 'Food', limit: 100));
      expect(tracker.removeBudget('Food'), isTrue);
      expect(tracker.removeBudget('Food'), isFalse);
    });

    test('invalid budget limit throws', () {
      expect(
        () => tracker.setBudget(Budget(category: 'Food', limit: 0)),
        throwsA(isA<InvalidInputException>()),
      );
    });
  });

  group('Categories', () {
    test('add custom category', () {
      tracker.addCategory('Pets');
      expect(tracker.categories, contains('Pets'));
    });

    test('cannot remove built-in', () {
      expect(tracker.removeCategory('Food'), isFalse);
    });

    test('remove unused custom', () {
      tracker.addCategory('Pets');
      expect(tracker.removeCategory('Pets'), isTrue);
    });

    test('cannot remove in-use custom', () {
      tracker.addCategory('Pets');
      tracker.addExpense(mk(category: 'Pets'));
      expect(tracker.removeCategory('Pets'), isFalse);
    });
  });

  group('Persistence', () {
    test('save and reload', () async {
      tracker.addExpense(mk(amount: 42, category: 'Food', desc: 'persist'));
      await tracker.save();
      final storage2 = StorageService(directoryPath: tempDir.path);
      final tracker2 = ExpenseTracker(storage: storage2);
      await tracker2.load();
      expect(tracker2.count, 1);
      expect(tracker2.getAll().first.amount, 42);
    });

    test('csv export creates file', () async {
      tracker.addExpense(mk());
      final path = await tracker.exportCsv();
      final file = File(path);
      expect(await file.exists(), isTrue);
      final content = await file.readAsString();
      expect(content, contains('amount,category'));
    });
  });

  group('Date filtering', () {
    test('getToday returns todays expenses', () {
      tracker.addExpense(Expense(amount: 5, category: 'Food', description: 'today'));
      expect(tracker.getToday().length, 1);
    });

    test('getByDateRange', () {
      final past = DateTime.now().subtract(const Duration(days: 10));
      tracker.addExpense(Expense(amount: 5, category: 'Food', description: 'past', date: past));
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 30));
      final end = now;
      expect(tracker.getByDateRange(start, end).length, 1);
    });
  });
}