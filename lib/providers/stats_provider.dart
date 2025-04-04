import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/utils/app_date.dart';
import '../models/transaction.dart';
import 'transaction_provider.dart';

part 'stats_provider.g.dart';

@riverpod
class StatsMonth extends _$StatsMonth {
  @override
  DateTime build() => AppDate.currentMonth;

  void previous() =>
      state = DateTime(state.year, state.month - 1);

  void next() {
    final next = DateTime(state.year, state.month + 1);
    final now = DateTime.now();
    if (next.year < now.year ||
        (next.year == now.year && next.month <= now.month)) {
      state = next;
    }
  }
}

@riverpod
Future<List<Transaction>> monthlyTransactions(Ref ref) {
  final month = ref.watch(statsMonthProvider);
  return ref.read(transactionRepositoryProvider).fetchAll(
        from: month,
        to: DateTime(month.year, month.month + 1, 0),
      );
}

class BalanceSummary {
  final double credits;
  final double debits;
  final double net;

  const BalanceSummary({
    required this.credits,
    required this.debits,
    required this.net,
  });
}

@riverpod
Future<BalanceSummary> currentMonthSummary(Ref ref) async {
  final month = AppDate.currentMonth;
  final txns = await ref.read(transactionRepositoryProvider).fetchAll(
        from: month,
        to: DateTime(month.year, month.month + 1, 0),
      );
  final credits =
      txns.where((t) => t.isCredit).fold(0.0, (s, t) => s + t.amount);
  final debits =
      txns.where((t) => t.isDebit).fold(0.0, (s, t) => s + t.amount);
  return BalanceSummary(
    credits: credits,
    debits: debits,
    net: credits - debits,
  );
}

// Daily cumulative balance for line chart
@riverpod
AsyncValue<Map<int, double>> dailyBalance(Ref ref) {
  return ref.watch(monthlyTransactionsProvider).whenData((txns) {
    final Map<int, double> daily = {};
    for (final t in txns) {
      final day = t.date.day;
      daily[day] = (daily[day] ?? 0) + (t.isCredit ? t.amount : -t.amount);
    }
    return daily;
  });
}

// Debit total per category for pie chart
@riverpod
AsyncValue<Map<String, double>> categoryDebits(Ref ref) {
  return ref.watch(monthlyTransactionsProvider).whenData((txns) {
    final Map<String, double> totals = {};
    for (final t in txns.where((t) => t.isDebit)) {
      final name = t.categoryName ?? 'Uncategorized';
      totals[name] = (totals[name] ?? 0) + t.amount;
    }
    return totals;
  });
}
