import 'package:flutter/material.dart';

class SafeToSpendCard extends StatelessWidget {
  final double safeToSpend;
  final double dailyBudget;
  final double budgetUsed; // 0.0 to 1.0
  final int daysLeft;

  const SafeToSpendCard({
    super.key,
    required this.safeToSpend,
    required this.dailyBudget,
    required this.budgetUsed,
    required this.daysLeft,
  });

  @override
  Widget build(BuildContext context) {
    final progress = budgetUsed.clamp(0.0, 1.0);
    final progressColor = progress < 0.6
        ? const Color(0xFF66BB6A)
        : progress < 0.85
            ? const Color(0xFFFFB74D)
            : const Color(0xFFEF5350);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D6F), Color(0xFF43A088)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D6F).withValues(alpha:0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular progress
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    backgroundColor: Colors.white.withValues(alpha:0.2),
                    valueColor: AlwaysStoppedAnimation(progressColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safe to Spend',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha:0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${safeToSpend.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${dailyBudget.toStringAsFixed(2)}/day · $daysLeft days left',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha:0.75),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
