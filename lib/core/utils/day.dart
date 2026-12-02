/// Local calendar-day helpers (web `date.helper.ts`). The device's local
/// date is used, not UTC, so late evening in Sri Lanka is still "today".
class Day {
  const Day._();

  /// `YYYY-MM-DD` of [d] (local).
  static String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String today([DateTime? now]) => ymd(now ?? DateTime.now());

  /// True when [date] (`YYYY-MM-DD...`) is after today. Bad / empty dates
  /// are not in the future.
  static bool isFuture(String date, [DateTime? now]) {
    if (date.length < 10) return false;
    return date.substring(0, 10).compareTo(today(now)) > 0;
  }
}
