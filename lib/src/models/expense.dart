// lib/src/models/expense.dart

import 'dart:convert';

import 'package:my_daily_expense_tracker/src/models/category.dart';

/// A single spending record.
class Expense {
  /// Unique identifier (timestamp-based, no external package needed).
  final String id;

  /// Amount spent (must be > 0).
  final double amount;

  /// Category label (built-in or custom).
  final String category;

  /// Short human-readable note.
  final String description;

  /// When the expense occurred.
  final DateTime date;

  /// Optional free-form tags.
  final List<String> tags;

  Expense({
    String? id,
    required this.amount,
    required this.category,
    required this.description,
    DateTime? date,
    List<String>? tags,
  })  : id = id ?? _generateId(),
        date = date ?? DateTime.now(),
        tags = List.unmodifiable(tags ?? const []);

  /// Convenience constructor for an expense happening "today".
  Expense.today({
    required this.amount,
    required this.category,
    required this.description,
    List<String>? tags,
  })  : id = _generateId(),
        date = DateTime.now(),
        tags = List.unmodifiable(tags ?? const []);

  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  // ─── Validation ───────────────────────────────────────────────

  /// Throws [ArgumentError] if the expense data is invalid.
  void validate() {
    if (amount <= 0 || amount.isNaN || amount.isInfinite) {
      throw ArgumentError('Amount must be a positive finite number.');
    }
    if (category.trim().isEmpty) {
      throw ArgumentError('Category cannot be empty.');
    }
    if (description.trim().isEmpty) {
      throw ArgumentError('Description cannot be empty.');
    }
  }

  // ─── Serialization ────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'category': category,
        'description': description,
        'date': date.toIso8601String(),
        'tags': tags,
      };

  factory Expense.fromMap(Map<String, dynamic> map) {
    final parsedDate = DateTime.tryParse(map['date'] as String? ?? '');
    return Expense(
      id: map['id'] as String?,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      description: map['description'] as String,
      date: parsedDate ?? DateTime.now(),
      tags: (map['tags'] as List<dynamic>?)?.cast<String>(),
    );
  }

  String toJson() => jsonEncode(toMap());

  static Expense fromJson(String source) =>
      Expense.fromMap(jsonDecode(source) as Map<String, dynamic>);

  // ─── Copying ──────────────────────────────────────────────────

  Expense copyWith({
    String? id,
    double? amount,
    String? category,
    String? description,
    DateTime? date,
    List<String>? tags,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      tags: tags ?? this.tags,
    );
  }

  // ─── Equality & hashing ───────────────────────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == id &&
          other.amount == amount &&
          other.category == category &&
          other.description == description &&
          other.date == date);

  @override
  int get hashCode => Object.hash(id, amount, category, description, date);

  // ─── Display ──────────────────────────────────────────────────

  String get formattedDate =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  String get formattedAmount => '\$${amount.toStringAsFixed(2)}';

  @override
  String toString() {
    final cat = Category.parse(category);
    final emoji = cat == Category.custom ? '🏷️' : cat.emoji;
    final tagStr = tags.isEmpty ? '' : '  [${tags.join(', ')}]';
    return '[$formattedDate] $emoji ${category.toUpperCase()} | '
        '$formattedAmount — $description$tagStr';
  }
}