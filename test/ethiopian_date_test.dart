import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EthiopianDate anchors', () {
    test('2026-07-12 is Hamle 5, 2018', () {
      final e = EthiopianDate.fromGregorian(DateTime(2026, 7, 12));
      expect((e.year, e.month, e.day), (2018, 11, 5));
    });

    test('2024-09-11 is Meskerem 1, 2017 — Ethiopian New Year', () {
      final e = EthiopianDate.fromGregorian(DateTime(2024, 9, 11));
      expect((e.year, e.month, e.day), (2017, 1, 1));
    });

    test('2000-01-01 is Tahsas 22, 1992', () {
      final e = EthiopianDate.fromGregorian(DateTime(2000));
      expect((e.year, e.month, e.day), (1992, 4, 22));
    });

    test('Ethiopian new year lands on September 11 (12 after a leap Pagume)',
        () {
      expect(EthiopianDate.toGregorian(2017, 1, 1), DateTime(2024, 9, 11));
      // 2015 is an Ethiopian leap year, so Meskerem 1, 2016 shifts to Sep 12.
      expect(EthiopianDate.toGregorian(2016, 1, 1), DateTime(2023, 9, 12));
    });
  });

  group('EthiopianDate.isLeapYear', () {
    test('is true exactly when year % 4 == 3', () {
      expect(const EthiopianDate(2015, 1, 1).isLeapYear, isTrue);
      expect(const EthiopianDate(2016, 1, 1).isLeapYear, isFalse);
      expect(const EthiopianDate(2017, 1, 1).isLeapYear, isFalse);
      expect(const EthiopianDate(2018, 1, 1).isLeapYear, isFalse);
      expect(const EthiopianDate(2019, 1, 1).isLeapYear, isTrue);
    });
  });

  group('round trip', () {
    test('every Gregorian day 1900–2100 survives the round trip', () {
      var date = DateTime(1900);
      final end = DateTime(2101);
      while (date.isBefore(end)) {
        final e = EthiopianDate.fromGregorian(date);
        expect(
          EthiopianDate.toGregorian(e.year, e.month, e.day),
          date,
          reason: '$date → ${e.year}/${e.month}/${e.day} did not round-trip',
        );
        expect(e.month, inInclusiveRange(1, 13));
        expect(
          e.day,
          inInclusiveRange(1, e.month == 13 ? (e.isLeapYear ? 6 : 5) : 30),
          reason: '$date mapped to out-of-range day ${e.day}',
        );
        date = DateTime(date.year, date.month, date.day + 1);
      }
    });

    test(
        'consecutive Gregorian days map to consecutive Ethiopian days across '
        'Pagume edges', () {
      // Pagume 5 (common year) → Meskerem 1.
      final endOf2017 = EthiopianDate.toGregorian(2017, 13, 5);
      final next = EthiopianDate.fromGregorian(
        endOf2017.add(const Duration(days: 1)),
      );
      expect((next.year, next.month, next.day), (2018, 1, 1));

      // Pagume 6 (leap year 2015) → Meskerem 1.
      final endOf2015 = EthiopianDate.toGregorian(2015, 13, 6);
      final afterLeap = EthiopianDate.fromGregorian(
        endOf2015.add(const Duration(days: 1)),
      );
      expect((afterLeap.year, afterLeap.month, afterLeap.day), (2016, 1, 1));
    });
  });
}
