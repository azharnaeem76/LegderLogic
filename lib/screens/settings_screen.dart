import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../services/db_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _db = DBHelper();
  bool _biometricEnabled = false;
  Map<String, double> _budgets = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    final now = DateTime.now();
    final budgets = await _db.getBudgets(now.year, now.month);
    final map = <String, double>{};
    for (final b in budgets) {
      map[b.category] = b.limit;
    }
    if (mounted) {
      setState(() {
        _budgets = map;
        _loading = false;
      });
    }
  }

  void _editBudget(String category) {
    final controller = TextEditingController(
      text: _budgets[category]?.toStringAsFixed(0) ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Budget for $category'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            prefixText: '\$ ',
            hintText: 'Monthly limit',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                final now = DateTime.now();
                await _db.setBudget(Budget(
                  category: category,
                  limit: val,
                  month: now.month,
                  year: now.year,
                ));
                _loadBudgets();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D6F),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    // Mock export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export coming soon! Data would be saved as CSV.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Monthly budgets section
                const Text(
                  'Monthly Budgets',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Set spending limits per category',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),

                ...expenseCategories.map((cat) {
                  final budget = _budgets[cat.name];
                  return Card(
                    elevation: 0,
                    color: Colors.grey.shade50,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: cat.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(cat.icon, color: cat.color, size: 20),
                      ),
                      title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (budget != null)
                            Text(
                              '\$${budget.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                            )
                          else
                            Text('Not set', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                        ],
                      ),
                      onTap: () => _editBudget(cat.name),
                    ),
                  );
                }),

                const SizedBox(height: 28),

                // Security section
                const Text(
                  'Security',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: Colors.grey.shade50,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: SwitchListTile(
                    title: const Text('Biometric Lock'),
                    subtitle: const Text('Require fingerprint or face to open'),
                    secondary: Icon(Icons.fingerprint, color: Colors.teal.shade400),
                    value: _biometricEnabled,
                    activeThumbColor: const Color(0xFF2E7D6F),
                    onChanged: (val) {
                      setState(() => _biometricEnabled = val);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(val ? 'Biometric lock enabled (mock)' : 'Biometric lock disabled'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // Export
                const Text(
                  'Data',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: Colors.grey.shade50,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Icon(Icons.download, color: Colors.teal.shade400),
                    title: const Text('Export Data'),
                    subtitle: const Text('Download as CSV file'),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                    onTap: _exportData,
                  ),
                ),

                const SizedBox(height: 32),

                // App info
                Center(
                  child: Column(
                    children: [
                      Text(
                        'LedgerLogic v1.0.0',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your finances, your way.',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
