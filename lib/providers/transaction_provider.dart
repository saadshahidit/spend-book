import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/supabase_client.dart';
import '../core/utils/app_date.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

part 'transaction_provider.g.dart';

@riverpod
TransactionRepository transactionRepository(Ref ref) =>
    TransactionRepository(supabase);

// Filter state for the Transactions screen
class TxFilter {
  final String? type; // null = all
  final DateTime month;

  const TxFilter({this.type, required this.month});

  TxFilter copyWith({String? type, bool clearType = false, DateTime? month}) =>
      TxFilter(
        type: clearType ? null : type ?? this.type,
        month: month ?? this.month,
      );
}

@riverpod
class TxFilterNotifier extends _$TxFilterNotifier {
  @override
  TxFilter build() => TxFilter(month: AppDate.currentMonth);

  void setType(String? type) => state = state.copyWith(
        type: type,
        clearType: type == null,
      );

  void setMonth(DateTime month) => state = state.copyWith(month: month);
}

@riverpod
Future<List<Transaction>> transactions(Ref ref) {
  final filter = ref.watch(txFilterProvider);
  return ref.read(transactionRepositoryProvider).fetchAll(
        type: filter.type,
        from: filter.month,
        to: DateTime(filter.month.year, filter.month.month + 1, 0),
      );
}

@riverpod
Future<List<Transaction>> recentTransactions(Ref ref) {
  final month = ref.watch(txFilterProvider).month;
  return ref.read(transactionRepositoryProvider).fetchAll(
        from: month,
        to: DateTime(month.year, month.month + 1, 0),
        limit: 5,
      );
}
