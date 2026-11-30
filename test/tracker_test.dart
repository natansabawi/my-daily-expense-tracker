// test/tracker_test.dart

import 'dart:io';

import 'package:test/test.dart';
import 'package:my_daily_expense_tracker/expense.dart';
import 'package:my_daily_expense_tracker/tracker.dart';

void main() {
  late Directory tempDir;
  late ExpenseTracker tracker;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('exp_');
    tracker = ExpenseTracker(filePath: '${tempDir.path}/expenses.json');
    await tracker.load();
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('add and count', () {
    tracker.add(Expense(amount: 5, category: 'Food', description: 'lunch'));
    expect(tracker.count, 1);
  });

  test('total', () {
    tracker.add(Expense(amount: 5, category: 'Food', description: 'a'));
    tracker.add(Expense(amount: 10, category: 'Transport', description: 'b'));
    expect(tracker.total, 15);
  });

  test('filter by category', () {
    tracker.add(Expense(amount: 5, category: 'Food', description: 'a'));
    tracker.add(Expense(amount: 10, category: 'Transport', description: 'b'));
    expect(tracker.byCategory('food').length, 1);
  });

  test('delete', () {
    final e = Expense(amount: 5, category: 'Food', description: 'a');
    tracker.add(e);
    expect(tracker.delete(e.id), isTrue);
    expect(tracker.count, 0);
    expect(tracker.delete('nope'), isFalse);
  });

  test('persistence round-trip', () async {
    tracker.add(Expense(amount: 42, category: 'Food', description: 'persist'));
    await tracker.save();
    final t2 = ExpenseTracker(filePath: tracker.filePath);
    await t2.load();
    expect(t2.count, 1);
    expect(t2.all.first.amount, 42);
  });

  test('invalid amount throws', () {
    expect(
      () => tracker.add(Expense(amount: 0, category: 'Food', description: 'x')),
      throwsArgumentError,
    );
  });
}