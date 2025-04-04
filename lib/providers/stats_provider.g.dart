// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StatsMonth)
final statsMonthProvider = StatsMonthProvider._();

final class StatsMonthProvider extends $NotifierProvider<StatsMonth, DateTime> {
  StatsMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsMonthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsMonthHash();

  @$internal
  @override
  StatsMonth create() => StatsMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$statsMonthHash() => r'4ba4579889b9511ae1d9eb02f54730736dc8b798';

abstract class _$StatsMonth extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(monthlyTransactions)
final monthlyTransactionsProvider = MonthlyTransactionsProvider._();

final class MonthlyTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Transaction>>,
          List<Transaction>,
          FutureOr<List<Transaction>>
        >
    with
        $FutureModifier<List<Transaction>>,
        $FutureProvider<List<Transaction>> {
  MonthlyTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'monthlyTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthlyTransactionsHash();

  @$internal
  @override
  $FutureProviderElement<List<Transaction>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Transaction>> create(Ref ref) {
    return monthlyTransactions(ref);
  }
}

String _$monthlyTransactionsHash() =>
    r'84a571318fb59a80777df73dbc8aac16dd37ff0f';

@ProviderFor(currentMonthSummary)
final currentMonthSummaryProvider = CurrentMonthSummaryProvider._();

final class CurrentMonthSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<BalanceSummary>,
          BalanceSummary,
          FutureOr<BalanceSummary>
        >
    with $FutureModifier<BalanceSummary>, $FutureProvider<BalanceSummary> {
  CurrentMonthSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthSummaryHash();

  @$internal
  @override
  $FutureProviderElement<BalanceSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BalanceSummary> create(Ref ref) {
    return currentMonthSummary(ref);
  }
}

String _$currentMonthSummaryHash() =>
    r'60357eb2d5c557573e264f3123cac92e9e70e09c';

@ProviderFor(dailyBalance)
final dailyBalanceProvider = DailyBalanceProvider._();

final class DailyBalanceProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<int, double>>,
          AsyncValue<Map<int, double>>,
          AsyncValue<Map<int, double>>
        >
    with $Provider<AsyncValue<Map<int, double>>> {
  DailyBalanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyBalanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyBalanceHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<Map<int, double>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Map<int, double>> create(Ref ref) {
    return dailyBalance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Map<int, double>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Map<int, double>>>(value),
    );
  }
}

String _$dailyBalanceHash() => r'c05876ad96cdbb55d0a743d42d88ed1f07f02650';

@ProviderFor(categoryDebits)
final categoryDebitsProvider = CategoryDebitsProvider._();

final class CategoryDebitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, double>>,
          AsyncValue<Map<String, double>>,
          AsyncValue<Map<String, double>>
        >
    with $Provider<AsyncValue<Map<String, double>>> {
  CategoryDebitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryDebitsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryDebitsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<Map<String, double>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Map<String, double>> create(Ref ref) {
    return categoryDebits(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Map<String, double>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Map<String, double>>>(
        value,
      ),
    );
  }
}

String _$categoryDebitsHash() => r'181d1cc886e78c4fd8ba3f82f25c6248e71d4d6f';
