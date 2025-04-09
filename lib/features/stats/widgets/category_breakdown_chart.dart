import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/extensions/num_extensions.dart';

const _chartColors = [
  Color(0xFF6366F1),
  Color(0xFFEC4899),
  Color(0xFFF59E0B),
  Color(0xFF10B981),
  Color(0xFF3B82F6),
  Color(0xFFEF4444),
  Color(0xFF8B5CF6),
  Color(0xFF06B6D4),
  Color(0xFF84CC16),
  Color(0xFFF97316),
];

class CategoryBreakdownChart extends StatefulWidget {
  final Map<String, double> categoryDebits;
  final String currencySymbol;

  const CategoryBreakdownChart({
    super.key,
    required this.categoryDebits,
    this.currencySymbol = '\$',
  });

  @override
  State<CategoryBreakdownChart> createState() => _CategoryBreakdownChartState();
}

class _CategoryBreakdownChartState extends State<CategoryBreakdownChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryDebits.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text('No debit transactions this month',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final total =
        widget.categoryDebits.values.fold(0.0, (s, v) => s + v);
    final entries = widget.categoryDebits.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final sections = List.generate(entries.length, (i) {
      final isTouched = i == _touched;
      final pct = entries[i].value / total * 100;
      return PieChartSectionData(
        value: entries[i].value,
        title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
        color: _chartColors[i % _chartColors.length],
        radius: isTouched ? 68 : 56,
        titleStyle: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    });

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    _touched = response?.touchedSection?.touchedSectionIndex ?? -1;
                  });
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.md),
        Wrap(
          spacing: AppSizes.md,
          runSpacing: AppSizes.sm,
          children: List.generate(entries.length, (i) {
            final color = _chartColors[i % _chartColors.length];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 4),
                Text(
                  '${entries[i].key} (${entries[i].value.toCurrency(symbol: widget.currencySymbol)})',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
