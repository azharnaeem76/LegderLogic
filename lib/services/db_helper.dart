import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/transaction.dart' as model;
import '../models/budget.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'ledger_logic.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            type TEXT NOT NULL,
            note TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE budgets(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            budgetLimit REAL NOT NULL,
            month INTEGER NOT NULL,
            year INTEGER NOT NULL,
            UNIQUE(category, month, year)
          )
        ''');
      },
    );
  }

  // --- Transactions ---

  Future<int> insertTransaction(model.Transaction txn) async {
    final db = await database;
    return db.insert('transactions', txn.toMap());
  }

  Future<List<model.Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) async {
    final db = await database;
    String where = '';
    List<dynamic> args = [];

    if (startDate != null) {
      where += 'date >= ?';
      args.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'date <= ?';
      args.add(endDate.toIso8601String());
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'title LIKE ?';
      args.add('%$searchQuery%');
    }

    final maps = await db.query(
      'transactions',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC',
    );

    return maps.map((m) => model.Transaction.fromMap(m)).toList();
  }

  Future<Map<String, double>> getMonthlyTotals(int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final incomeResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = ? AND date >= ? AND date <= ?',
      ['income', start.toIso8601String(), end.toIso8601String()],
    );
    final expenseResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = ? AND date >= ? AND date <= ?',
      ['expense', start.toIso8601String(), end.toIso8601String()],
    );

    return {
      'income': (incomeResult.first['total'] as num).toDouble(),
      'expenses': (expenseResult.first['total'] as num).toDouble(),
    };
  }

  Future<Map<String, double>> getCategoryTotals(int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final results = await db.rawQuery(
      'SELECT category, SUM(amount) as total FROM transactions WHERE type = ? AND date >= ? AND date <= ? GROUP BY category',
      ['expense', start.toIso8601String(), end.toIso8601String()],
    );

    Map<String, double> totals = {};
    for (final row in results) {
      totals[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return totals;
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTransaction(model.Transaction txn) async {
    final db = await database;
    return db.update(
      'transactions',
      txn.toMap(),
      where: 'id = ?',
      whereArgs: [txn.id],
    );
  }

  // --- Budgets ---

  Future<void> setBudget(Budget budget) async {
    final db = await database;
    await db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<double> getTotalBudget(int year, int month) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(budgetLimit), 0) as total FROM budgets WHERE month = ? AND year = ?',
      [month, year],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<List<Budget>> getBudgets(int year, int month) async {
    final db = await database;
    final maps = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return maps.map((m) => Budget.fromMap(m)).toList();
  }

  // For month-over-month comparisons
  Future<Map<String, double>> getMonthlyTotalsForRange(int year, int startMonth, int endMonth) async {
    Map<String, double> result = {};
    for (var m = startMonth; m <= endMonth; m++) {
      final totals = await getMonthlyTotals(year, m);
      result['income_$m'] = totals['income']!;
      result['expenses_$m'] = totals['expenses']!;
    }
    return result;
  }

  // Seed data
  Future<void> insertAll(List<model.Transaction> transactions) async {
    final db = await database;
    final batch = db.batch();
    for (final txn in transactions) {
      batch.insert('transactions', txn.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<int> countTransactions() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM transactions');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
