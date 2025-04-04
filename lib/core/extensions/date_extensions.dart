import 'package:intl/intl.dart';

extension DateExtensions on DateTime {
  String toDisplayString() => DateFormat('dd MMM yyyy').format(this);

  String toMonthLabel() => DateFormat('MMM yyyy').format(this);

  String toShortDate() => DateFormat('dd MMM').format(this);

  bool isSameMonth(DateTime other) =>
      year == other.year && month == other.month;

  DateTime get startOfMonth => DateTime(year, month, 1);

  DateTime get endOfMonth => DateTime(year, month + 1, 0);

  String toApiDate() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
