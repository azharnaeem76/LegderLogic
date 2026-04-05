import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MonthlyBarChart extends StatelessWidget {
  /// Map like {'income_1': 5000, 'expenses_1': 3200, 'income_2': ...}
  final Map<String, double> data;
  final int startMonth;
  final int endMonth;

  const MonthlyBarChart({
    super.key,
    required this.data,
    required this.startMonth,
    required this.endMonth,
  });

  static const _monthLabels = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final groups = <BarChartGroupData>[];
    double maxVal = 0;

    for (var m = startMonth; m <= endMonth; m++) {
      final inc = data['income_$m'] ?? 0;
      final exp = data['expenses_$m'] ?? 0;
      if (inc > maxVal) maxVal = inc;
      if (exp > maxVal) maxVal = exp;

      groups.add(
        BarChartGroupData(
          x: m,
          barRods: [
            BarChartRodData(
              toY: inc,
              color: const Color(0xFF66BB6A),
              width: 12,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
            BarChartRodData(
              toY: exp,
              color: const Color(0xFFEF5350),
              width: 12,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
          barsSpace: 4,
        ),
      );
    }

    if (maxVal == 0) maxVal = 1000;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxVal * 1.2,
          barGroups: groups,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxVal / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.shade200,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (val, _) {
                  if (val == 0) return const SizedBox.shrink();
                  String label;
                  if (val >= 1000) {
                    label = '\$${(val / 1000).toStringAsFixed(1)}k';
                  } else {
                    label = '\$${val.toInt()}';
                  }
                  return Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 1 || idx > 12) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _monthLabels[idx],
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      ),
    );
  }
}
