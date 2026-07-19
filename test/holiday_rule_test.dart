import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FixedGregorian', () {
    test('resolves the same date every year', () {
      const labourDay = FixedGregorian(5, 1);
      for (var year = 2020; year <= 2030; year++) {
        expect(labourDay.datesIn(year), [DateTime(year, 5, 1)]);
      }
    });

    test('drops a date that does not exist rather than rolling it forward',
        () {
      // DateTime(2025, 2, 29) silently becomes 1 March. A holiday must not
      // move to a day it does not fall on.
      const leapDay = FixedGregorian(2, 29);
      expect(leapDay.datesIn(2024), [DateTime(2024, 2, 29)]);
      expect(leapDay.datesIn(2025), isEmpty);
      expect(leapDay.datesIn(2100), isEmpty, reason: '2100 is not a leap year');
    });
  });

  group('FixedEthiopian', () {
    test('falls exactly once in every Gregorian year', () {
      // An Ethiopian year straddles two Gregorian ones, so this is the
      // property most at risk from a naive year mapping.
      const rules = [
        FixedEthiopian(1, 1), // Meskerem 1  — Enkutatash
        FixedEthiopian(4, 29), // Tahsas 29  — Genna, liturgically
        FixedEthiopian(5, 11), // Tir 11     — Timkat
        FixedEthiopian(9, 20), // Ginbot 20
      ];
      for (final rule in rules) {
        for (var year = 1950; year <= 2100; year++) {
          expect(
            rule.datesIn(year),
            hasLength(1),
            reason: '$rule in $year',
          );
        }
      }
    });

    test('round-trips: the resolved date is that Ethiopian date', () {
      const rule = FixedEthiopian(1, 17); // Meskerem 17 — Meskel
      for (var year = 1950; year <= 2100; year++) {
        final date = rule.datesIn(year).single;
        final ethiopian = EthiopianDate.fromGregorian(date);
        expect(ethiopian.month, 1);
        expect(ethiopian.day, 17);
        expect(date.year, year);
      }
    });

    test('drifts by a day around Ethiopian leap years', () {
      // The whole reason FixedEthiopian exists. Meskerem 1 is 11 September in
      // most years and 12 September in others; a rule hardcoded to Gregorian
      // 11 September would be wrong for a substantial fraction of years.
      const enkutatash = FixedEthiopian(1, 1);
      final days = {
        for (var year = 2020; year <= 2031; year++)
          year: enkutatash.datesIn(year).single.day,
      };

      expect(days.values.toSet(), {11, 12},
          reason: 'should drift between the 11th and 12th, and only those');
      expect(days.values.where((d) => d == 12), isNotEmpty);
      expect(days.values.where((d) => d == 11), isNotEmpty);
    });

    test('Pagume 6 occurs only in Ethiopian leap years', () {
      const pagume6 = FixedEthiopian(13, 6);
      var occurrences = 0;
      for (var year = 2000; year <= 2039; year++) {
        occurrences += pagume6.datesIn(year).length;
      }
      // One Ethiopian year in four is a leap year, so ~10 in a 40-year span.
      expect(occurrences, 10);
    });

    test('Pagume 5 occurs every year', () {
      const pagume5 = FixedEthiopian(13, 5);
      for (var year = 2000; year <= 2039; year++) {
        expect(pagume5.datesIn(year), hasLength(1));
      }
    });
  });

  group('NthWeekdayOfMonth', () {
    test('resolves the nth weekday counting forwards', () {
      // Third Monday of January 2027 is the 18th.
      const rule = NthWeekdayOfMonth(1, DateTime.monday, 3);
      final date = rule.datesIn(2027).single;
      expect(date, DateTime(2027, 1, 18));
      expect(date.weekday, DateTime.monday);
    });

    test('resolves the last weekday counting backwards', () {
      const rule = NthWeekdayOfMonth(5, DateTime.monday, -1);
      for (var year = 2020; year <= 2030; year++) {
        final date = rule.datesIn(year).single;
        expect(date.weekday, DateTime.monday);
        expect(date.month, 5);
        // Nothing later in the month can be the same weekday.
        expect(date.day + 7, greaterThan(31));
      }
    });

    test('returns nothing when the month has no such occurrence', () {
      // No month has five of any weekday every year.
      const fifthFriday = NthWeekdayOfMonth(2, DateTime.friday, 5);
      expect(fifthFriday.datesIn(2026), isEmpty);
    });
  });

  group('CustomRule', () {
    test('defers entirely to the supplied function', () {
      final rule = CustomRule((year) => [DateTime(year, 6, 15)]);
      expect(rule.datesIn(2026), [DateTime(2026, 6, 15)]);
    });
  });
}
