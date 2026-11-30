// lib/src/utils/input_utils.dart

import 'dart:io';

/// Reads a line from stdin, returning null on EOF.
String? readLine({String? prompt}) {
  if (prompt != null) stdout.write(prompt);
  return stdin.readLineSync();
}

/// Reads a non-empty string, re-prompting until valid.
String readRequiredString(String prompt, {String? defaultValue}) {
  while (true) {
    stdout.write('  👉 $prompt${defaultValue != null ? ' [$defaultValue]' : ''}: ');
    final input = stdin.readLineSync();
    if (input == null) {
      throw StateError('Unexpected end of input.');
    }
    final trimmed = input.trim();
    if (trimmed.isNotEmpty) return trimmed;
    if (defaultValue != null && defaultValue.isNotEmpty) return defaultValue;
    stdout.writeln('   ⚠️  Value cannot be empty. Please try again.');
  }
}

/// Reads an optional string (empty allowed).
String? readOptionalString(String prompt) {
  stdout.write('  👉 $prompt (optional): ');
  final input = stdin.readLineSync();
  if (input == null) return null;
  final trimmed = input.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Reads a positive double, re-prompting until valid.
double readPositiveDouble(String prompt) {
  while (true) {
    stdout.write('  👉 $prompt: ');
    final input = stdin.readLineSync();
    if (input == null) throw StateError('Unexpected end of input.');
    final value = double.tryParse(input.trim());
    if (value != null && value > 0 && value.isFinite) return value;
    stdout.writeln('   ⚠️  Please enter a positive number (e.g. 12.50).');
  }
}

/// Reads an integer in [min, max], re-prompting until valid.
int readIntInRange(String prompt, int min, int max) {
  while (true) {
    stdout.write('  👉 $prompt ($min-$max): ');
    final input = stdin.readLineSync();
    if (input == null) throw StateError('Unexpected end of input.');
    final value = int.tryParse(input.trim());
    if (value != null && value >= min && value <= max) return value;
    stdout.writeln('   ⚠️  Please enter an integer between $min and $max.');
  }
}

/// Reads a yes/no confirmation.
bool readConfirmation(String prompt) {
  while (true) {
    stdout.write('  👉 $prompt (y/n): ');
    final input = stdin.readLineSync();
    if (input == null) return false;
    final v = input.trim().toLowerCase();
    if (v == 'y' || v == 'yes') return true;
    if (v == 'n' || v == 'no') return false;
    stdout.writeln('   ⚠️  Please answer y or n.');
  }
}

/// Pauses until the user presses Enter.
void pause() {
  stdout.write('\n  Press Enter to continue...');
  stdin.readLineSync();
}