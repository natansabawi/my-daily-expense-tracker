// lib/src/utils/exceptions.dart

/// Base exception for the expense tracker.
class ExpenseTrackerException implements Exception {
  final String message;
  const ExpenseTrackerException(this.message);

  @override
  String toString() => 'ExpenseTrackerException: $message';
}

class ExpenseNotFoundException extends ExpenseTrackerException {
  const ExpenseNotFoundException(String id)
      : super('Expense with id "$id" was not found.');
}

class InvalidInputException extends ExpenseTrackerException {
  const InvalidInputException(String message) : super(message);
}

class StorageException extends ExpenseTrackerException {
  const StorageException(String message) : super(message);
}

class BudgetExceededException extends ExpenseTrackerException {
  final String category;
  final double spent;
  final double limit;
  BudgetExceededException(this.category, this.spent, this.limit)
      : super('$category budget exceeded: spent \$${spent.toStringAsFixed(2)} '
            'of \$${limit.toStringAsFixed(2)}');

  double get overBy => spent - limit;
}