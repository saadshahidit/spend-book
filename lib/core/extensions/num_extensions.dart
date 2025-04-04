import 'package:intl/intl.dart';

extension NumExtensions on num {
  String toCurrency({String symbol = '\$'}) {
    final formatter = NumberFormat('#,##0.00');
    return '$symbol${formatter.format(this)}';
  }

  String toCurrencyCompact({String symbol = '\$'}) {
    if (abs() >= 1000) {
      return '$symbol${NumberFormat('#,##0.#').format(this / 1000)}k';
    }
    return toCurrency(symbol: symbol);
  }
}
