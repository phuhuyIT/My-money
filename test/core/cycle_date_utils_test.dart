import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/core/utils/cycle_date_utils.dart';

void main() {
  group('CycleDateUtils', () {
    test('normalizeStartDay clamps values into 1..28', () {
      expect(CycleDateUtils.normalizeStartDay(0), 1);
      expect(CycleDateUtils.normalizeStartDay(-5), 1);
      expect(CycleDateUtils.normalizeStartDay(15), 15);
      expect(CycleDateUtils.normalizeStartDay(31), 28);
    });

    test('periodForDate handles monthStartDay = 1 across leap year Feb', () {
      final febLeap = CycleDateUtils.periodForDate(DateTime(2024, 2, 29, 18), 1);
      expect(febLeap.start, DateTime(2024, 2, 1));
      expect(febLeap.endExclusive, DateTime(2024, 3, 1));
      expect(febLeap.inclusiveEndDate, DateTime(2024, 2, 29));
      expect(febLeap.contains(DateTime(2024, 2, 1, 0, 0)), isTrue);
      expect(febLeap.contains(DateTime(2024, 2, 29, 23, 59)), isTrue);
      expect(febLeap.contains(DateTime(2024, 3, 1, 0, 0)), isFalse);
    });

    test('periodForDate handles custom monthStartDay = 25 and year rollover', () {
      final beforeStart = CycleDateUtils.periodForDate(DateTime(2026, 1, 10), 25);
      expect(beforeStart.start, DateTime(2025, 12, 25));
      expect(beforeStart.endExclusive, DateTime(2026, 1, 25));
      expect(beforeStart.inclusiveEndDate, DateTime(2026, 1, 24));

      final onStart = CycleDateUtils.periodForDate(DateTime(2026, 12, 25), 25);
      expect(onStart.start, DateTime(2026, 12, 25));
      expect(onStart.endExclusive, DateTime(2027, 1, 25));
    });

    test('shiftPeriod and recentPeriods step cleanly across months and years', () {
      final dec = CycleDateUtils.periodForDate(DateTime(2026, 12, 26), 25);
      final prev = CycleDateUtils.shiftPeriod(dec, -1, 25);
      final next = CycleDateUtils.shiftPeriod(dec, 1, 25);

      expect(prev.start, DateTime(2026, 11, 25));
      expect(prev.endExclusive, DateTime(2026, 12, 25));
      expect(next.start, DateTime(2027, 1, 25));
      expect(next.endExclusive, DateTime(2027, 2, 25));

      final recent = CycleDateUtils.recentPeriods(DateTime(2026, 3, 10), 25, count: 4);
      expect(recent.length, 4);
      expect(recent.first.start, DateTime(2025, 11, 25));
      expect(recent.last.start, DateTime(2026, 2, 25));
    });
  });
}
