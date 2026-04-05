import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart' as model;
import '../models/category.dart';

class TransactionTile extends StatelessWidget {
  final model.Transaction transaction;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cat = transaction.isIncome
        ? incomeCategory
        : getCategoryByName(transaction.category);

    final isExpense = transaction.isExpense;
    final amountText = isExpense
        ? '-\$${transaction.amount.toStringAsFixed(2)}'
        : '+\$${transaction.amount.toStringAsFixed(2)}';
    final amountColor = isExpense ? Colors.red.shade600 : Colors.green.shade600;

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: cat.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(cat.icon, color: cat.color, size: 22),
      ),
      title: Text(
        transaction.title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${transaction.category} · ${DateFormat.MMMd().format(transaction.date)}',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
      trailing: Text(
        amountText,
        style: TextStyle(
          color: amountColor,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }
}
