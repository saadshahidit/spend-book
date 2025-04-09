import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/extensions/date_extensions.dart';
import '../../core/extensions/num_extensions.dart';
import '../../providers/profile_provider.dart';
import '../../providers/stats_provider.dart';
import 'widgets/category_breakdown_chart.dart';
import 'widgets/monthly_trend_chart.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(statsMonthProvider);
    final monthNotifier = ref.read(statsMonthProvider.notifier);
    final dailyAsync = ref.watch(dailyBalanceProvider);
    final categoryAsync = ref.watch(categoryDebitsProvider);
    final txAsync = ref.watch(monthlyTransactionsProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    final now = DateTime.now();
    final isCurrentMonth =
        month.year == now.year && month.month == now.month;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Stats',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left,
                      color: AppColors.textPrimary),
                  onPressed: () => monthNotifier.previous(),
                ),
                Text(
                  month.toMonthLabel(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right,
                      color: isCurrentMonth
                          ? AppColors.border
                          : AppColors.textPrimary),
                  onPressed: isCurrentMonth ? null : () => monthNotifier.next(),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),

            // Summary row
            txAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_ , _) => const SizedBox.shrink(),
              data: (txns) {
                final credits = txns
                    .where((t) => t.isCredit)
                    .fold(0.0, (s, t) => s + t.amount);
                final debits = txns
                    .where((t) => t.isDebit)
                    .fold(0.0, (s, t) => s + t.amount);
                return _SummaryRow(
                    credits: credits,
                    debits: debits,
                    net: credits - debits,
                    currencySymbol: currencySymbol);
              },
            ),
            const SizedBox(height: AppSizes.lg),

            // Balance trend
            _Section(
              title: 'Balance Trend',
              child: dailyAsync.when(
                loading: () => const Center(
                    child: Padding(
                  padding: EdgeInsets.all(AppSizes.xl),
                  child: CircularProgressIndicator(color: AppColors.primary),
                )),
                error: (e, _) => Text('Error: $e'),
                data: (daily) => MonthlyTrendChart(
                  dailyBalance: daily,
                  daysInMonth: DateTime(month.year, month.month + 1, 0).day,
                  currencySymbol: currencySymbol,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Category breakdown
            _Section(
              title: 'Debit by Category',
              child: categoryAsync.when(
                loading: () => const Center(
                    child: Padding(
                  padding: EdgeInsets.all(AppSizes.xl),
                  child: CircularProgressIndicator(color: AppColors.primary),
                )),
                error: (e, _) => Text('Error: $e'),
                data: (cats) => CategoryBreakdownChart(
                    categoryDebits: cats,
                    currencySymbol: currencySymbol),
              ),
            ),
            const SizedBox(height: AppSizes.xxl),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: AppSizes.md),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final double credits;
  final double debits;
  final double net;
  final String currencySymbol;

  const _SummaryRow(
      {required this.credits,
      required this.debits,
      required this.net,
      required this.currencySymbol});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _StatCard(
                label: 'Credits',
                amount: credits,
                color: AppColors.credit,
                currencySymbol: currencySymbol)),
        const SizedBox(width: AppSizes.sm),
        Expanded(
            child: _StatCard(
                label: 'Debits',
                amount: debits,
                color: AppColors.debit,
                currencySymbol: currencySymbol)),
        const SizedBox(width: AppSizes.sm),
        Expanded(
            child: _StatCard(
                label: 'Net',
                amount: net,
                color: net >= 0 ? AppColors.credit : AppColors.debit,
                currencySymbol: currencySymbol)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final String currencySymbol;

  const _StatCard(
      {required this.label,
      required this.amount,
      required this.color,
      required this.currencySymbol});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: AppSizes.md, horizontal: AppSizes.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            amount.toCurrency(symbol: currencySymbol),
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
