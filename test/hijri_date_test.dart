import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HijriDate conversion', () {
    test('places the epoch on the civil date', () {
      // 1 Muharram 1 AH = 19 July 622 Gregorian (JDN 1948440). The
      // astronomical epoch is a day earlier; picking the wrong one shifts
      // every date in the package by one.
      expect(HijriDate.toGregorian(1, 1, 1), DateTime(622, 7, 19));
    });

    test('round-trips across eleven centuries', () {
      var date = DateTime(1000);
      for (var i = 0; i < 400000; i += 97) {
        final day = DateTime(1000, 1, 1 + i);
        final hijri = HijriDate.fromGregorian(day);
        expect(
          HijriDate.toGregorian(hijri.year, hijri.month, hijri.day),
          day,
          reason: 'round trip failed for $day ($hijri)',
        );
        date = day;
      }
      expect(date.year, greaterThan(2000));
    });

    test('leap years follow the 30-year cycle', () {
      const leaps = {2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29};
      for (var year = 1441; year < 1471; year++) {
        expect(HijriDate.isLeapYear(year), leaps.contains(year % 30),
            reason: 'year $year');
      }
      // A leap year gives Dhu al-Hijjah a 30th day. 1442 % 30 == 2, which is
      // in the cycle; 1443 is not, so the 30th rolls into the next year.
      expect(HijriDate.isLeapYear(1442), isTrue);
      expect(
        HijriDate.fromGregorian(HijriDate.toGregorian(1442, 12, 30)).day,
        30,
      );
      expect(HijriDate.isLeapYear(1443), isFalse);
    });
  });

  group('FixedHijri', () {
    test('can fall twice in one Gregorian year', () {
      // The lunar year is ~354 days, so a Hijri date drifts ~11 days earlier
      // each Gregorian year and occasionally lands in both January and
      // December. This is precisely why rules return a list.
      const muharram1 = FixedHijri(1, 1);
      final doubled = [
        for (var year = 2000; year <= 2100; year++)
          if (muharram1.datesIn(year).length == 2) year,
      ];

      expect(doubled, isNotEmpty,
          reason: 'no Gregorian year held two new years in 2000-2100');
      final dates = muharram1.datesIn(doubled.first);
      expect(dates, hasLength(2));
      expect(dates.first.month, lessThan(3));
      expect(dates.last.month, greaterThan(10));
    });

    test('falls once in most years', () {
      const eid = FixedHijri(10, 1);
      for (var year = 2020; year <= 2030; year++) {
        expect(eid.datesIn(year), isNotEmpty);
      }
    });

    test('announced dates take precedence over computation', () {
      const computed = FixedHijri(10, 1);
      const announced = FixedHijri(
        10,
        1,
        announced: EthiopianIslamicDates.eidAlFitr,
      );

      // 2025's observed date is 30 March; the tabular value is a day later.
      expect(announced.datesIn(2025), [DateTime(2025, 3, 30)]);
      expect(computed.datesIn(2025), isNot([DateTime(2025, 3, 30)]));
    });

    test('marks only the years it cannot confirm as estimated', () {
      const eid = FixedHijri(
        10,
        1,
        announced: EthiopianIslamicDates.eidAlFitr,
      );
      expect(eid.isEstimatedIn(2025), isFalse);
      expect(eid.isEstimatedIn(2040), isTrue);
    });
  });

  group('tabular vs observed in Ethiopia', () {
    /// The tabular date nearest [observed] in the same Gregorian year.
    int deviation(FixedHijri rule, int year, DateTime observed) {
      final candidates = rule.datesIn(year);
      expect(candidates, isNotEmpty, reason: 'no tabular date for $year');
      return candidates
          .map((d) => d.difference(observed).inDays)
          .reduce((a, b) => a.abs() <= b.abs() ? a : b);
    }

    test('is never early, and never off by more than a day', () {
      // The headline measurement behind shipping observed dates rather than
      // computed ones: across every confirmed Ethiopian date, tabular is
      // exact or one day LATE. Never early, never off by two. If this test
      // ever fails, either the algorithm or the table has drifted.
      const rules = {
        'Eid al-Fitr': (FixedHijri(10, 1), EthiopianIslamicDates.eidAlFitr),
        'Eid al-Adha': (FixedHijri(12, 10), EthiopianIslamicDates.eidAlAdha),
        'Mawlid': (FixedHijri(3, 12), EthiopianIslamicDates.mawlid),
      };

      var exact = 0;
      var late = 0;
      rules.forEach((name, entry) {
        final (rule, observed) = entry;
        observed.forEach((year, monthDay) {
          final delta =
              deviation(rule, year, DateTime(year, monthDay.$1, monthDay.$2));
          expect(delta, anyOf(0, 1), reason: '$name $year deviated by $delta');
          delta == 0 ? exact++ : late++;
        });
      });

      // Both outcomes occur, so neither branch is untested.
      expect(exact, greaterThan(0));
      expect(late, greaterThan(0));
    });
  });

  group('observed-date tables are complete up to their review date', () {
    // Deliberately independent of DateTime.now(): CI must not start failing
    // on its own. The reminder is the release step of bumping
    // reviewedThrough, after which these tests name every missing date.
    final reviewed = EthiopianIslamicDates.reviewedThrough;
    const tables = {
      'Eid al-Fitr': (FixedHijri(10, 1), EthiopianIslamicDates.eidAlFitr),
      'Eid al-Adha': (FixedHijri(12, 10), EthiopianIslamicDates.eidAlAdha),
      'Mawlid': (FixedHijri(3, 12), EthiopianIslamicDates.mawlid),
    };
    const firstYear = 2020;

    test('every holiday that has passed is recorded', () {
      tables.forEach((name, entry) {
        final (rule, observed) = entry;
        for (var year = firstYear; year <= reviewed.year; year++) {
          for (final estimate in rule.datesIn(year)) {
            // Tabular is at most a day late (pinned above), so a holiday
            // whose estimate is more than a day before the review date has
            // certainly happened, and must have been recorded.
            if (estimate.isBefore(reviewed.subtract(const Duration(days: 1)))) {
              expect(observed, contains(year),
                  reason: '$name $year has passed (≈ $estimate) but is not in '
                      'EthiopianIslamicDates — add the observed date');
            }
          }
        }
      });
    });

    test('nothing after the review date is recorded as observed', () {
      tables.forEach((name, entry) {
        entry.$2.forEach((year, monthDay) {
          final date = DateTime(year, monthDay.$1, monthDay.$2);
          expect(date.isAfter(reviewed), isFalse,
              reason: '$name $year ($date) is after reviewedThrough: either '
                  'it is a prediction, which does not belong in the table, or '
                  'reviewedThrough needs bumping');
        });
      });
    });
  });

  group('end to end', () {
    test('resolves an Eid, flagging the computed years', () {
      const eidAlAdha = Holiday(
        id: 'et.eid_al_adha',
        rule: FixedHijri(12, 10, announced: EthiopianIslamicDates.eidAlAdha),
        names: {'en': 'Eid al-Adha', 'am': 'ዒድ አል አድሐ'},
        categories: {HolidayCategory.religious},
      );
      final calendar = HolidayCalendar([eidAlAdha]);

      // A confirmed year resolves to the observed date, unflagged.
      final confirmed = calendar.on(DateTime(2025, 6, 6));
      expect(confirmed.single.name('en'), 'Eid al-Adha');
      expect(confirmed.single.isEstimated, isFalse);

      // A year past the table still resolves, but is marked provisional.
      final future = calendar.inRange(DateTime(2040), DateTime(2040, 12, 31));
      expect(future, hasLength(1));
      expect(future.values.single.single.isEstimated, isTrue);
    });
  });
}
