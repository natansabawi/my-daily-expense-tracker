# My Daily Expense Tracker

A console (CLI) application written in pure Dart that helps you record, view,
filter, and summarize your daily expenses. Data is persisted to a JSON file so
nothing is lost between runs.

## Features

- ➕ Add an expense (amount, category, description, date)
- 📋 View all expenses
- 🔍 Filter by category
- 📅 Filter by date range (today / this week / this month / custom)
- 💰 Totals (all, by category, by date range)
- 📊 Category breakdown with text bar chart
- ✏️ Edit an expense
- 🗑️ Delete an expense
- 🔎 Search expenses by description
- 📈 Statistics (count, average, highest, lowest)
- 💾 JSON persistence (auto-save)
- 📤 Export to CSV
- 🎯 Budget limits per category with alerts
- 🏷️ Custom categories

## Concepts demonstrated

Variables & data types, functions (named/optional/arrow/higher-order), classes &
constructors (default, named, factory), inheritance, mixins, extensions, enhanced
enums, generics, collections (`List`, `Set`, `Map`), `fold`/`where`/`map`,
control flow, null safety, exception handling, async/await, `Future`, file I/O,
JSON encode/decode, `DateTime`, string interpolation & formatting, `stdin`/`stdout`.

## Getting started

```bash
dart pub get
dart run
```

Or run a specific entry point:

```bash
dart run bin/main.dart
```

## Tests

```bash
dart test
```

## Project structure

```
my_daily_expense_tracker/
├── bin/            # Entry points
├── lib/            # Library code
├── test/           # Unit tests
└── data/           # Runtime data (created automatically, gitignored)
```