// lib/src/models/category.dart

/// A spending category. Enhanced enum with a default set of categories and
/// support for custom (user-defined) categories via [Category.custom].
enum Category {
  food('Food', '🍔'),
  transport('Transport', '🚗'),
  entertainment('Entertainment', '🎬'),
  shopping('Shopping', '🛍️'),
  bills('Bills', '💡'),
  health('Health', '⚕️'),
  education('Education', '📚'),
  other('Other', '📦'),
  custom('Custom', '🏷️');

  const Category(this.label, this.emoji);

  /// Human-readable label.
  final String label;

  /// Emoji used in the UI.
  final String emoji;

  /// Whether this is a built-in category.
  bool get isBuiltIn => this != Category.custom;

  /// Parse a category from its label (case-insensitive). Returns [custom] with
  /// the original text stored when no built-in matches; the caller is expected
  /// to keep the original string on the [Expense].
  static Category parse(String input) {
    final normalized = input.trim().toLowerCase();
    for (final c in Category.values) {
      if (c.label.toLowerCase() == normalized) return c;
    }
    return Category.custom;
  }

  /// All built-in category labels.
  static List<String> get builtInLabels =>
      Category.values.where((c) => c != Category.custom).map((c) => c.label).toList();

  @override
  String toString() => '$emoji $label';
}