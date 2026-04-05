import 'package:flutter/material.dart';
import '../models/transaction.dart' as model;
import '../services/db_helper.dart';
import '../services/insights_engine.dart';
import '../widgets/safe_to_spend_card.dart';
import '../widgets/spending_chart.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_transaction_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DBHelper();
  final _insightsEngine = InsightsEngine();

  InsightSnapshot? _snapshot;
  List<model.Transaction> _recentTransactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final now = DateTime.now();
    final snapshot = await _insightsEngine.generate(now.year, now.month);

    // Get last 10 transactions
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final txns = await _db.getTransactions(startDate: start, endDate: end);
    final recent = txns.take(10).toList();

    if (mounted) {
      setState(() {
        _snapshot = snapshot;
        _recentTransactions = recent;
        _loading = false;
      });
    }
  }

  void _addTransaction() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddTransactionSheet(
        onSave: (txn) async {
          await _db.insertTransaction(txn);
          _loadData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final snap = _snapshot!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LedgerLogic'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: _addTransaction,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          children: [
            const SizedBox(height: 8),
            SafeToSpendCard(
              safeToSpend: snap.safeToSpend,
              dailyBudget: snap.dailyBudget,
              budgetUsed: snap.budgetUsed,
              daysLeft: snap.daysLeft,
            ),
            const SizedBox(height: 20),

            // Quick stats row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _statCard('Income', snap.totalIncome, Colors.green.shade600),
                  const SizedBox(width: 12),
                  _statCard('Expenses', snap.totalExpenses, Colors.red.shade600),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Spending breakdown
            if (snap.categoryBreakdown.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Spending Breakdown',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SpendingChart(categoryTotals: snap.categoryBreakdown),
              ),
              const SizedBox(height: 16),
            ],

            // Recent transactions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${_recentTransactions.length} items',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            if (_recentTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No transactions yet. Tap + to add one!')),
              )
            else
              ...List.generate(_recentTransactions.length, (i) {
                return TransactionTile(transaction: _recentTransactions[i]);
              }),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
