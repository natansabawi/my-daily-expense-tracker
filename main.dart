// main.dart
// BeXpert Week One Project: My Daily Expense Tracker
// Modern Dart Fundamentals - Functions and Parameters Assignment
// Cohort: Flutter Cohort 2

// ---------- Helper: format numbers nicely (e.g. 1000 -> "1,000") ----------
String formatMoney(num value) {
  final isWhole = value == value.toInt();
  final str = isWhole ? value.toInt().toString() : value.toStringAsFixed(2);
  // add thousands separators
  final parts = str.split('.');
  final intPart = parts[0];
  final withCommas = intPart.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  if (parts.length == 2) return '$withCommas.${parts[1]}';
  return withCommas;
}

// ---------- 1. Variables and Null Safety ----------
void main() {
  // Student information
  String studentName = 'Abel';
  String? middleName; // optional value -> null safety demonstration
  double initialBudget = 1000.0; // ETB

  // Store at least five daily expenses (each is a Map: name, amount, optional note)
  // Extra challenge: at least two more expenses added (7 total)
  List<Map<String, dynamic>> expenses = [
    {'name': 'Food', 'amount': 120.0, 'note': 'Lunch and dinner'},
    {'name': 'Transport', 'amount': 50.0, 'note': null}, // optional note (null)
    {'name': 'Coffee', 'amount': 80.0, 'note': 'Morning coffee'},
    {'name': 'Mobile Data', 'amount': 100.0, 'note': null},
    {'name': 'Entertainment', 'amount': 150.0, 'note': 'Movie night'},
    {'name': 'Snacks', 'amount': 60.0, 'note': 'Afternoon snack'}, // extra
    {'name': 'Stationery', 'amount': 40.0, 'note': null}, // extra
  ];

  // ---------- Calculations using functions with parameters ----------
  double totalSpent = calculateTotal(expenses);
  double remainingBudget = calculateRemaining(initialBudget, totalSpent);
  double averageExpense = calculateAverage(expenses);
  Map<String, dynamic> mostExpensive = findMostExpensive(expenses);
  Map<String, dynamic> cheapest = findCheapest(expenses); // extra challenge
  int above100 = countAbove(expenses, 100.0); // extra challenge
  Set<String> uniqueCategories = getUniqueCategories(expenses); // extra challenge
  double additionalNeeded = totalSpent > initialBudget
      ? totalSpent - initialBudget
      : 0.0; // extra challenge

  // ---------- Display final report ----------
  displayReport(
    studentName: studentName,
    middleName: middleName,
    initialBudget: initialBudget,
    expenses: expenses,
    totalSpent: totalSpent,
    remainingBudget: remainingBudget,
    averageExpense: averageExpense,
    mostExpensive: mostExpensive,
    cheapest: cheapest,
    above100: above100,
    uniqueCategories: uniqueCategories,
    additionalNeeded: additionalNeeded,
  );
}

// ---------- 2. Operators: total expenses (addition) ----------
double calculateTotal(List<Map<String, dynamic>> expenses) {
  double total = 0.0;
  for (var expense in expenses) {
    total = total + (expense['amount'] as double); // addition
  }
  return total;
}

// ---------- remaining budget (subtraction) ----------
double calculateRemaining(double budget, double totalSpent) {
  return budget - totalSpent; // subtraction
}

// ---------- average expense (division) ----------
double calculateAverage(List<Map<String, dynamic>> expenses) {
  if (expenses.isEmpty) return 0.0;
  double total = calculateTotal(expenses);
  return total / expenses.length; // division
}

// ---------- most expensive expense (conditions) ----------
Map<String, dynamic> findMostExpensive(List<Map<String, dynamic>> expenses) {
  Map<String, dynamic> most = expenses[0];
  for (var expense in expenses) {
    if ((expense['amount'] as double) > (most['amount'] as double)) {
      most = expense; // condition
    }
  }
  return most;
}

// ---------- cheapest expense (extra challenge) ----------
Map<String, dynamic> findCheapest(List<Map<String, dynamic>> expenses) {
  Map<String, dynamic> cheapest = expenses[0];
  for (var expense in expenses) {
    if ((expense['amount'] as double) < (cheapest['amount'] as double)) {
      cheapest = expense;
    }
  }
  return cheapest;
}

// ---------- count expenses above a threshold ----------
int countAbove(List<Map<String, dynamic>> expenses, double threshold) {
  int count = 0;
  for (var expense in expenses) {
    if ((expense['amount'] as double) > threshold) {
      count++;
    }
  }
  return count;
}

// ---------- unique categories using a Set ----------
Set<String> getUniqueCategories(List<Map<String, dynamic>> expenses) {
  Set<String> categories = {};
  for (var expense in expenses) {
    categories.add(expense['name'] as String); // Set removes duplicates
  }
  return categories;
}

// ---------- 6. Display final report (separate function) ----------
void displayReport({
  required String studentName,
  String? middleName, // null safety: optional
  required double initialBudget,
  required List<Map<String, dynamic>> expenses,
  required double totalSpent,
  required double remainingBudget,
  required double averageExpense,
  required Map<String, dynamic> mostExpensive,
  required Map<String, dynamic> cheapest,
  required int above100,
  required Set<String> uniqueCategories,
  required double additionalNeeded,
}) {
  // Null safety demonstration: handle optional middle name
  String fullName = middleName != null && middleName.isNotEmpty
      ? '$studentName $middleName'
      : studentName;

  // Budget status using conditions
  String budgetStatus;
  if (totalSpent <= initialBudget) {
    budgetStatus = 'Within Budget';
  } else {
    budgetStatus = 'Over Budget';
  }

  print('BeXpert Week One Project: My Daily Expense Tracker');
  print('');
  print('====================================');
  print('        DAILY EXPENSE TRACKER');
  print('====================================');
  print('');
  print('Student: $fullName');
  print('Initial Budget: ${formatMoney(initialBudget)} ETB');
  print('');
  print('MY EXPENSES');
  print('------------------------------------');

  // Loop through and display every expense
  for (var expense in expenses) {
    final name = expense['name'] as String;
    final amount = expense['amount'] as double;
    final note = expense['note'] as String?; // nullable -> null safety
    final noteText = note != null && note.isNotEmpty ? '  ($note)' : '';
    print('${name.padRight(20)} ${formatMoney(amount).padLeft(6)} ETB$noteText');
  }

  print('------------------------------------');
  print('Total Expenses:       ${formatMoney(totalSpent)} ETB');
  print('Remaining Budget:     ${formatMoney(remainingBudget)} ETB');
  print('Average Expense:      ${formatMoney(averageExpense)} ETB');
  print('');
  print('Most Expensive:');
  print('${mostExpensive['name']} - ${formatMoney(mostExpensive['amount'] as double)} ETB');
  print('');
  print('Cheapest Expense:'); // extra challenge
  print('${cheapest['name']} - ${formatMoney(cheapest['amount'] as double)} ETB');
  print('');
  print('Expenses above 100 ETB: $above100'); // extra challenge
  print('');
  print('Unique Categories:'); // extra challenge
  print(uniqueCategories.join(', '));
  print('');
  print('Budget Status: $budgetStatus');

  // Extra challenge: additional money needed if over budget
  if (totalSpent > initialBudget) {
    print('Additional Money Needed: ${formatMoney(additionalNeeded)} ETB');
  }

  print('');
  print('====================================');
  print('           END OF REPORT');
  print('====================================');
}
