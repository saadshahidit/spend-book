/// Central date utility — change [_override] to a fixed date for testing,
/// or leave it null to always use the real current date.
abstract final class AppDate {
  static DateTime? _override;

  /// Returns the current date. Override via [setOverride] for testing.
  static DateTime get now => _override ?? DateTime.now();

  /// Returns the first day of the current month.
  static DateTime get currentMonth {
    final d = now;
    return DateTime(d.year, d.month);
  }

  /// Set a fixed date (e.g. for UI testing). Pass null to revert to real date.
  static void setOverride(DateTime? date) => _override = date;
}
