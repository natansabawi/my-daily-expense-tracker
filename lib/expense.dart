// lib/expense.dart

/// A single spending record.
class Expense {
  final String id; // unique id (timestamp-based)
  final double amount; // how much was spent
  final String category; // e.g. Food, Transport
  final String description; // short note
  final DateTime date; // when it was added

  Expense({
    String? id,
    required this.amount,
    required this.category,
    required this.description,
    DateTime? date,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        date = date ?? DateTime.now();

  // Convert to a Map so we can save as JSON.
  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'category': category,
        'description': description,
        'date': date.toIso8601String(),
      };

  // Build an Expense back from a Map (loaded from JSON).
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String?,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      description: map['description'] as String,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
    );
  }

  // Pretty print for the console.
  @override
  String toString() {
    final d = '${date.day}/${date.month}/${date.year}';
    return '[$d] ${category.toUpperCase()} | '
        '\$${amount.toStringAsFixed(2)} — $description';
  }
}