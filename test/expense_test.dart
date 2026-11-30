// test/expense_test.dart

import 'package:test/test.dart';
import 'package:my_daily_expense_tracker/src/models/expense.dart';

void main() {
  group('Expense', () {
    test('creates with required fields', () {
      final e = Expense(
        amount: 12.50,
        category: 'Food',
        description: 'Lunch',
      );
      expect(e.amount, 12.50);
      expect(e.category, 'Food');
      expect(e.description, 'Lunch');
      expect(e.id, isNotEmpty);
    });

    test('validate throws on invalid amount', () {
      final e = Expense(amount: 0, category: 'Food', description: 'x');
      expect(() => e.validate(), throwsArgumentError);
      final e2 = Expense(amount: -5, category: 'Food', description: 'x');
      expect(() => e2.validate(), throwsArgumentError);
    });

    test('validate throws on empty category/description', () {
      final e = Expense(amount: 1, category: '', description: 'x');
      expect(() => e.validate(), throwsArgumentError);
      final e2 = Expense(amount: 1, category: 'Food', description: '');
      expect(() => e2.validate(), throwsArgumentError);
    });

    test('copyWith preserves unchanged fields', () {
      final e = Expense(amount: 5, category: 'Food', description: 'a');
      final c = e.copyWith(amount: 10);
      expect(c.amount, 10);
      expect(c.category, 'Food');
      expect(c.description, 'a');
      expect(c.id, e.id);
    });

    test('serialization round-trip', () {
      final e = Expense(
        amount: 9.99,
        category: 'Transport',
        description: 'Bus fare',
        tags: ['work', 'commute'],
      );
      final restored = Expense.fromMap(e.toMap());
      expect(restored.amount, e.amount);
      expect(restored.category, e.category);
      expect(restored.description, e.description);
      expect(restored.tags, e.tags);
      expect(restored.id, e.id);
    });

    test('toString contains category and amount', () {
      final e = Expense(amount: 5, category: 'Food', description: 'snack');
      expect(e.toString(), contains('FOOD'));
      expect(e.toString(), contains('5.00'));
    });

    test('equality by id and fields', () {
      final d = DateTime(2024, 1, 1);
      final a = Expense(id: '1', amount: 1, category: 'Food', description: 'x', date: d);
      final c = Expense(id: '1', amount: 1, category: 'Food', description: 'x', date: d);
      expect(a == c, isTrue);
      final b = Expense(id: '1', amount: 2, category: 'Food', description: 'x', date: d);
      expect(a == b, isFalse);
    });
  });
}