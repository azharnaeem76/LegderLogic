import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import '../services/insights_engine.dart';
import '../models/category.dart';
import '../widgets/monthly_bar_chart.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final _db = DBHelper();
  final _engine = InsightsEngine();

  InsightSnapshot? _snapshot;
  Map<String, double> _barData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final snapshot = await _engine.generate(now.year, now.month);

    // Get last 6 months of data for the bar chart
    // Simplified: just load current year months up to now
    final barData = await _db.getMonthlyTotalsForRange(
      now.year,
      (now.month - 5).clamp(1, 12),
      now.month,
    );

    if (mounted) {
      setState(() {
        _snapshot = snapshot;
        _barData = barData;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final snap = _snapshot!;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Savings rate card
            _buildSavingsCard(snap),
            const SizedBox(height: 20),

            // Trend indicator
            _buildTrendCard(snap),
            const SizedBox(height: 24),

            // Monthly comparison bar chart
            const Text('Income vs Expenses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              'Last few months',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 12),
            MonthlyBarChart(
              data: _barData,
              startMonth: (now.month - 5).clamp(1, 12),
              endMonth: now.month,
            ),
            const SizedBox(height: 8),
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendDot(const Color(0xFF66BB6A), 'Income'),
                const SizedBox(width: 20),
                _legendDot(const Color(0xFFEF5350), 'Expenses'),
              ],
            ),
            const SizedBox(height: 28),

            // Category breakdown
            const Text('Spending by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ..._buildCategoryBars(snap),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsCard(InsightSnapshot snap) {
    final rate = snap.savingsRate;
    Color rateColor;
    String emoji;
    if (rate >= 20) {
      rateColor = Colors.green.shade600;
      emoji = 'Great job!';
    } else if (rate >= 0) {
      rateColor = Colors.orange.shade600;
      emoji = 'Room to improve';
    } else {
      rateColor = Colors.red.shade600;
      emoji = 'Spending exceeds income';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: rateColor.withValues(alpha:0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: rateColor.withValues(alpha:0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Savings Rate', style: TextStyle(color: rateColor, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${rate.toStringAsFixed(1)}%',
                style: TextStyle(color: rateColor, fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(emoji, style: TextStyle(color: rateColor.withValues(alpha:0.7), fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Income: \$${snap.totalIncome.toStringAsFixed(2)} | Expenses: \$${snap.totalExpenses.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCard(InsightSnapshot snap) {
    IconData icon;
    String text;
    Color color;

    switch (snap.spendingTrend) {
      case SpendingTrend.up:
        icon = Icons.trending_up;
        text = 'Spending is up vs last month';
        color = Colors.red.shade500;
      case SpendingTrend.down:
        icon = Icons.trending_down;
        text = 'Spending is down vs last month';
        color = Colors.green.shade500;
      case SpendingTrend.stable:
        icon = Icons.trending_flat;
        text = 'Spending is stable vs last month';
        color = Colors.grey.shade600;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: TextStyle(fontWeight: FontWeight.w500, color: color)),
              if (snap.topCategory != 'None')
                Text(
                  'Top: ${snap.topCategory} (\$${snap.topCategoryAmount.toStringAsFixed(0)})',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCategoryBars(InsightSnapshot snap) {
    final entries = snap.categoryBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No spending data'),
        ),
      ];
    }

    final maxAmount = entries.first.value;

    return entries.map((entry) {
      final cat = getCategoryByName(entry.key);
      final fraction = maxAmount > 0 ? entry.value / maxAmount : 0.0;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(cat.icon, size: 16, color: cat.color),
                    const SizedBox(width: 6),
                    Text(entry.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
                Text(
                  '\$${entry.value.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation(cat.color),
                minHeight: 6,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
