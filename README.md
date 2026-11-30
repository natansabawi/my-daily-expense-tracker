# My Daily Expense Tracker

A simple console (CLI) expense tracker written in Dart. Built for Week 1 Dart fundamentals practice.

## Features
- ➕ Add an expense (amount, category, description)
- 📋 View all expenses
- 🔍 Filter expenses by category
- 💰 View total spending
- 📊 Category breakdown
- 🗑️ Delete an expense
- 💾 Auto-save to a JSON file (`data/expenses.json`)

## Concepts demonstrated
Variables & data types, functions, classes & constructors, lists & maps, `fold`/`where`, control flow, null safety, async/await, file I/O, JSON, `DateTime`, string interpolation.

## Getting started
```bash
dart pub get
dart run
```

## Project structure
```
my_daily_expense_tracker/
├── bin/main.dart        # entry point + menu
├── lib/expense.dart     # Expense model
├── lib/tracker.dart     # ExpenseTracker logic
└── test/                # (add your own tests)
```