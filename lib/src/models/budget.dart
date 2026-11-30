// lib/src/models/budget.dart

/// A spending limit for a category (or overall).
class Budget {
  final String category; // 'ALL' means overall budget
  final double limit;
  final BudgetPeriod period;

  const Budget({
    required this.category,
    required this.limit,
    this.period = BudgetPeriod.monthly,
  });

  bool get isOverall => category.toUpperCase() == 'ALL';

  Map<String, dynamic> toMap() => {
        'category': category,
        'limit': limit,
        'period': period.name,
      };

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      category: map['category'] as String,
      limit: (map['amount'] as num?)?.toDouble() ??
          (map['limit'] as num).toDouble(),
      period: BudgetPeriod.values.firstWhere(
        (p) => p.name == (map['period'] as String? ?? 'monthly'),
        orElse: () => BudgetPeriod.monthly,
      ),
    );
  }

  @override
  String toString() =>
      '${isOverall ? 'Overall' : category}: \$${limit.toStringAsFixed(2)} / ${period.label}';
}

enum BudgetPeriod {
  daily('day'),
  weekly('week'),
  monthly('month'),
  yearly('year');

  const BudgetPeriod(this.label);
  final String label;
}