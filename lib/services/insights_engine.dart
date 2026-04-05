import '../services/db_helper.dart';

class InsightsEngine {
  final DBHelper _db = DBHelper();

  Future<InsightSnapshot> generate(int year, int month) async {
    final totals = await _db.getMonthlyTotals(year, month);
    final categoryTotals = await _db.getCategoryTotals(year, month);
    final totalBudget = await _db.getTotalBudget(year, month);

    double income = totals['income'] ?? 0;
    double expenses = totals['expenses'] ?? 0;

    // Savings rate
    double savingsRate = 0;
    if (income > 0) {
      savingsRate = ((income - expenses) / income) * 100;
    }

    // Top spending category
    String topCategory = 'None';
    double topAmount = 0;
    categoryTotals.forEach((cat, amt) {
      if (amt > topAmount) {
        topAmount = amt;
        topCategory = cat;
      }
    });

    // Safe to spend: budget remaining, minus projected daily burn
    final now = DateTime.now();
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final daysPassed = (now.year == year && now.month == month)
        ? now.day
        : daysInMonth;
    final daysLeft = daysInMonth - daysPassed;

    double dailyAvg = daysPassed > 0 ? expenses / daysPassed : 0;
    double projectedRemaining = dailyAvg * daysLeft;

    double budgetForCalc = totalBudget > 0 ? totalBudget : income;
    double safeToSpend = budgetForCalc - expenses - projectedRemaining;
    if (safeToSpend < 0) safeToSpend = 0;

    double dailyBudget = daysLeft > 0 ? (budgetForCalc - expenses) / daysLeft : 0;
    if (dailyBudget < 0) dailyBudget = 0;

    // Trend vs last month
    SpendingTrend trend = SpendingTrend.stable;
    if (month > 1) {
      final lastMonth = await _db.getMonthlyTotals(year, month - 1);
      double lastExpenses = lastMonth['expenses'] ?? 0;
      if (lastExpenses > 0) {
        double change = ((expenses - lastExpenses) / lastExpenses) * 100;
        if (change > 5) {
          trend = SpendingTrend.up;
        } else if (change < -5) {
          trend = SpendingTrend.down;
        }
      }
    }

    return InsightSnapshot(
      totalIncome: income,
      totalExpenses: expenses,
      savingsRate: savingsRate,
      safeToSpend: safeToSpend,
      dailyBudget: dailyBudget,
      topCategory: topCategory,
      topCategoryAmount: topAmount,
      spendingTrend: trend,
      categoryBreakdown: categoryTotals,
      budgetUsed: totalBudget > 0 ? (expenses / totalBudget).clamp(0.0, 1.0) : 0.0,
      daysLeft: daysLeft,
    );
  }
}

enum SpendingTrend { up, down, stable }

class InsightSnapshot {
  final double totalIncome;
  final double totalExpenses;
  final double savingsRate;
  final double safeToSpend;
  final double dailyBudget;
  final String topCategory;
  final double topCategoryAmount;
  final SpendingTrend spendingTrend;
  final Map<String, double> categoryBreakdown;
  final double budgetUsed;
  final int daysLeft;

  InsightSnapshot({
    required this.totalIncome,
    required this.totalExpenses,
    required this.savingsRate,
    required this.safeToSpend,
    required this.dailyBudget,
    required this.topCategory,
    required this.topCategoryAmount,
    required this.spendingTrend,
    required this.categoryBreakdown,
    required this.budgetUsed,
    required this.daysLeft,
  });
}
