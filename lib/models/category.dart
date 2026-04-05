import 'package:flutter/material.dart';

class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

// Pre-built categories. Not in some fancy registry — just a list.
final List<ExpenseCategory> expenseCategories = [
  ExpenseCategory(name: 'Food', icon: Icons.restaurant, color: Color(0xFFE57373)),
  ExpenseCategory(name: 'Transport', icon: Icons.directions_car, color: Color(0xFF64B5F6)),
  ExpenseCategory(name: 'Shopping', icon: Icons.shopping_bag, color: Color(0xFFBA68C8)),
  ExpenseCategory(name: 'Bills', icon: Icons.receipt_long, color: Color(0xFFFFB74D)),
  ExpenseCategory(name: 'Entertainment', icon: Icons.movie, color: Color(0xFF4DD0E1)),
  ExpenseCategory(name: 'Health', icon: Icons.favorite, color: Color(0xFFEF5350)),
  ExpenseCategory(name: 'Education', icon: Icons.school, color: Color(0xFF81C784)),
  ExpenseCategory(name: 'Other', icon: Icons.more_horiz, color: Color(0xFF90A4AE)),
];

// Quick lookup by name
ExpenseCategory getCategoryByName(String name) {
  return expenseCategories.firstWhere(
    (c) => c.name.toLowerCase() == name.toLowerCase(),
    orElse: () => expenseCategories.last,
  );
}

// Income gets its own look
const incomeCategory = ExpenseCategory(
  name: 'Income',
  icon: Icons.attach_money,
  color: Color(0xFF66BB6A),
);
