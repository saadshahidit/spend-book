import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/num_extensions.dart';

class MonthlyTrendChart extends StatelessWidget {
  final Map<int, double> dailyBalance;
  final int daysInMonth;
  final String currencySymbol;

  const MonthlyTrendChart({
    super.key,
    required this.dailyBalance,
    required this.daysInMonth,
    this.currencySymbol = '\$',
  });

  @override
  Widget build(BuildContext context) {
    if (dailyBalance.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text('No data for this month',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    // Build cumulative running balance
    double running = 0;
    final spots = <FlSpot>[];
    for (int day = 1; day <= daysInMonth; day++) {
      if (dailyBalance.containsKey(day)) {
        running += dailyBalance[day]!;
      }
      spots.add(FlSpot(day.toDouble(), running));
    }

    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final padding = (maxY - minY).abs() * 0.15 + 10;

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minX: 1,
          maxX: daysInMonth.toDouble(),
          minY: minY - padding,
          maxY: maxY + padding,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: AppColors.primary,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withAlpha(26),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    value.toCurrencyCompact(symbol: ''),
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: (daysInMonth / 4).ceilToDouble(),
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textSecondary),
                ),
              ),
            ),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
