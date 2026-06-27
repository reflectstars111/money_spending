/// Date utility functions for the app.
class AppDateUtils {
  AppDateUtils._();

  /// Get the number of remaining days in the current month.
  /// If [date] is provided, calculates from that date instead of today.
  static int getRemainingDaysInMonth(DateTime date) {
    final lastDay = DateTime(date.year, date.month + 1, 0);
    return lastDay.day - date.day + 1;
  }

  /// Get the total number of days in a given month.
  static int getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Get the start of the current month (day 1, 00:00:00).
  static DateTime startOfMonth(int year, int month) {
    return DateTime(year, month, 1);
  }

  /// Get the end of the current month (last day, 23:59:59).
  static DateTime endOfMonth(int year, int month) {
    final lastDay = DateTime(year, month + 1, 0);
    return DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59);
  }

  /// Get the first day of the current month (today's month).
  static DateTime startOfCurrentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  /// Get the last day of the current month.
  static DateTime endOfCurrentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  }
}
