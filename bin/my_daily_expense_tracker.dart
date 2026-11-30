// bin/my_daily_expense_tracker.dart

import 'dart:io';

import 'package:my_daily_expense_tracker/my_daily_expense_tracker.dart';

Future<void> main(List<String> args) async {
  final dataDir = args.isNotEmpty ? args.first : 'data';
  final storage = StorageService(directoryPath: dataDir);
  final tracker = ExpenseTracker(storage: storage);

  try {
    await tracker.load();
  } on StorageException catch (e) {
    stderr.writeln('  ⚠️  $e');
  }

  final ui = ConsoleUI(tracker);
  await ui.run();
}