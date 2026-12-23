class CyclePeriod {
  const CyclePeriod({
    required this.start,
    required this.endExclusive,
    required this.labelYear,
    required this.labelMonth,
  });

  /// Inclusive start date at 00:00:00 local time.
  final DateTime start;

  /// Exclusive end date at 00:00:00 local time.
  final DateTime endExclusive;

  final int labelYear;
  final int labelMonth;

  /// Inclusive last day of this cycle (23:59:59.999 equivalent date).
  DateTime get inclusiveEndDate => endExclusive.subtract(const Duration(days: 1));

  bool contains(DateTime date) {
    return !date.isBefore(start) && date.isBefore(endExclusive);
  }

  @override
  bool operator ==(Object other) {
    return other is CyclePeriod &&
        other.start == start &&
        other.endExclusive == endExclusive;
  }

  @override
  int get hashCode => Object.hash(start, endExclusive);
}

class CycleDateUtils {
  CycleDateUtils._();

  /// Clamps [monthStartDay] into `[1, 28]` so every calendar month has a valid day.
  static int normalizeStartDay(int monthStartDay) => monthStartDay.clamp(1, 28);

  /// Returns the billing/budget cycle period containing [referenceDate].
  ///
  /// Example: with `monthStartDay = 25`:
  /// - `2026-12-26` -> `2026-12-25` to `2027-01-25` (exclusive)
  /// - `2026-12-10` -> `2026-11-25` to `2026-12-25` (exclusive)
  static CyclePeriod periodForDate(DateTime referenceDate, int monthStartDay) {
    final startDay = normalizeStartDay(monthStartDay);
    final local = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);

    final DateTime start;
    if (local.day >= startDay) {
      start = DateTime(local.year, local.month, startDay);
    } else {
      start = DateTime(local.year, local.month - 1, startDay);
    }

    final endExclusive = DateTime(start.year, start.month + 1, startDay);
    return CyclePeriod(
      start: start,
      endExclusive: endExclusive,
      labelYear: start.year,
      labelMonth: start.month,
    );
  }

  /// Shifts a [CyclePeriod] by [deltaMonths] (e.g., -1 for previous cycle, +1 for next).
  static CyclePeriod shiftPeriod(CyclePeriod period, int deltaMonths, int monthStartDay) {
    final startDay = normalizeStartDay(monthStartDay);
    final nextStart = DateTime(period.start.year, period.start.month + deltaMonths, startDay);
    final nextEnd = DateTime(nextStart.year, nextStart.month + 1, startDay);
    return CyclePeriod(
      start: nextStart,
      endExclusive: nextEnd,
      labelYear: nextStart.year,
      labelMonth: nextStart.month,
    );
  }

  /// Returns the last [count] cycle periods ending with the period containing [referenceDate],
  /// ordered chronologically from oldest to newest.
  static List<CyclePeriod> recentPeriods(
    DateTime referenceDate,
    int monthStartDay, {
    int count = 6,
  }) {
    final current = periodForDate(referenceDate, monthStartDay);
    return List.generate(
      count,
      (i) => shiftPeriod(current, -(count - 1 - i), monthStartDay),
    );
  }
}
