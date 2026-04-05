import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart' as model;
import '../services/db_helper.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _db = DBHelper();
  List<model.Transaction> _transactions = [];
  bool _loading = true;

  final _searchController = TextEditingController();
  DateTime? _filterStart;
  DateTime? _filterEnd;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final txns = await _db.getTransactions(
      startDate: _filterStart,
      endDate: _filterEnd,
      searchQuery: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _transactions = txns;
        _loading = false;
      });
    }
  }

  Future<void> _deleteTransaction(model.Transaction txn) async {
    if (txn.id == null) return;
    await _db.deleteTransaction(txn.id!);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${txn.title}"')),
      );
    }
  }

  void _showDateFilter() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _filterStart != null && _filterEnd != null
          ? DateTimeRange(start: _filterStart!, end: _filterEnd!)
          : null,
    );

    if (range != null) {
      _filterStart = range.start;
      _filterEnd = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);
      _load();
    }
  }

  void _clearFilters() {
    _filterStart = null;
    _filterEnd = null;
    _searchController.clear();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final hasFilters = _filterStart != null || _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        centerTitle: false,
        actions: [
          if (hasFilters)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearFilters,
              tooltip: 'Clear filters',
            ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateFilter,
            tooltip: 'Filter by date',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // Active filter indicator
          if (_filterStart != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.filter_list, size: 14, color: Colors.teal.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${DateFormat.MMMd().format(_filterStart!)} - ${DateFormat.MMMd().format(_filterEnd!)}',
                    style: TextStyle(fontSize: 12, color: Colors.teal.shade600),
                  ),
                ],
              ),
            ),

          // Transaction list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long, size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            Text('No transactions found', style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final txn = _transactions[index];
                            return Dismissible(
                              key: ValueKey(txn.id ?? index),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                color: Colors.red.shade400,
                                child: const Icon(Icons.delete_outline, color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                return await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Delete?'),
                                    content: Text('Remove "${txn.title}"?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (_) => _deleteTransaction(txn),
                              child: TransactionTile(transaction: txn),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => AddTransactionSheet(
              onSave: (txn) async {
                await _db.insertTransaction(txn);
                _load();
              },
            ),
          );
        },
        backgroundColor: const Color(0xFF2E7D6F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
