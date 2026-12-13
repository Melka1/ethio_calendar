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
  group('value semantics', () {
    const hamle5 = EthiopianDate(2018, 11, 5);

    test('equal components are equal, with equal hash codes', () {
      final converted = EthiopianDate.fromGregorian(DateTime(2026, 7, 12));
      expect(converted, hamle5);
      expect(converted.hashCode, hamle5.hashCode);
      expect({converted, hamle5}, hasLength(1));
    });

    test('each component on its own breaks equality', () {
      expect(const EthiopianDate(2017, 11, 5), isNot(hamle5));
      expect(const EthiopianDate(2018, 10, 5), isNot(hamle5));
      expect(const EthiopianDate(2018, 11, 6), isNot(hamle5));
    });

    test('orders chronologically, year then month then day', () {
      final shuffled = [
        const EthiopianDate(2018, 13, 1),
        const EthiopianDate(2017, 13, 6),
        const EthiopianDate(2018, 1, 30),
        const EthiopianDate(2018, 2, 1),
        const EthiopianDate(2018, 1, 1),
      ]..sort();
      expect(shuffled, [
        const EthiopianDate(2017, 13, 6),
        const EthiopianDate(2018, 1, 1),
        const EthiopianDate(2018, 1, 30),
        const EthiopianDate(2018, 2, 1),
        const EthiopianDate(2018, 13, 1),
      ]);
    });

    test('ordering agrees with Gregorian ordering', () {
      var previous = EthiopianDate.fromGregorian(DateTime(2023, 1, 1));
      for (var d = DateTime(2023, 1, 2);
          d.isBefore(DateTime(2028));
          d = DateTime(d.year, d.month, d.day + 1)) {
        final current = EthiopianDate.fromGregorian(d);
        expect(previous.isBefore(current), isTrue, reason: '$d');
        expect(current.isAfter(previous), isTrue, reason: '$d');
        expect(current.compareTo(current), 0);
        previous = current;
      }
    });

    test('prints as zero-padded yyyy-MM-dd', () {
      expect(hamle5.toString(), '2018-11-05');
      expect(const EthiopianDate(2017, 13, 6).toString(), '2017-13-06');
      expect(const EthiopianDate(992, 1, 1).toString(), '0992-01-01');
    });
  });

  group('calendar facts', () {
    test('weekday agrees with DateTime on every day 1900–2100', () {
      for (var d = DateTime(1900);
          d.isBefore(DateTime(2101));
          d = DateTime(d.year, d.month, d.day + 1)) {
        expect(EthiopianDate.fromGregorian(d).weekday, d.weekday, reason: '$d');
      }
    });

    test('Meskerem 1, 2017 (11 Sep 2024) was a Wednesday', () {
      expect(const EthiopianDate(2017, 1, 1).weekday, DateTime.wednesday);
    });

    test('dayOfYear runs 1 to 365, or 366 in a leap year', () {
      expect(const EthiopianDate(2018, 1, 1).dayOfYear, 1);
      expect(const EthiopianDate(2018, 2, 1).dayOfYear, 31);
      expect(const EthiopianDate(2018, 13, 5).dayOfYear, 365);
      expect(const EthiopianDate(2019, 13, 6).dayOfYear, 366);
    });

    test('toDateTime matches the static conversion', () {
      expect(
          const EthiopianDate(2018, 11, 5).toDateTime(), DateTime(2026, 7, 12));
      expect(const EthiopianDate(2017, 1, 1).toDateTime(),
          EthiopianDate.toGregorian(2017, 1, 1));
    });
  });

  group('add / subtract', () {
    test('steps across month, Pagume and year boundaries', () {
      expect(const EthiopianDate(2018, 1, 30).add(1),
          const EthiopianDate(2018, 2, 1));
      expect(const EthiopianDate(2017, 13, 5).add(1),
          const EthiopianDate(2018, 1, 1),
          reason: 'common-year Pagume ends on the 5th');
      expect(const EthiopianDate(2015, 13, 5).add(1),
          const EthiopianDate(2015, 13, 6),
          reason: 'leap-year Pagume has a 6th');
      expect(const EthiopianDate(2018, 1, 1).subtract(1),
          const EthiopianDate(2017, 13, 5));
    });

    test('agrees with Gregorian day arithmetic', () {
      final start = DateTime(2024, 1, 1);
      final origin = EthiopianDate.fromGregorian(start);
      for (var n = -800; n <= 800; n += 7) {
        expect(origin.add(n),
            EthiopianDate.fromGregorian(DateTime(2024, 1, 1 + n)),
            reason: '$n days');
      }
    });

    test('subtract undoes add', () {
      const date = EthiopianDate(2016, 13, 3);
      for (final n in [0, 1, 3, 30, 365, 366, 1461]) {
        expect(date.add(n).subtract(n), date);
      }
    });
  });

  group('parse', () {
    test('round-trips toString for every day 2000–2030', () {
      for (var d = DateTime(2000);
          d.isBefore(DateTime(2031));
          d = DateTime(d.year, d.month, d.day + 1)) {
        final e = EthiopianDate.fromGregorian(d);
        expect(EthiopianDate.parse(e.toString()), e);
      }
    });

    test('accepts one- or two-digit month and day', () {
      expect(EthiopianDate.parse('2018-1-5'), const EthiopianDate(2018, 1, 5));
      expect(
          EthiopianDate.parse('2018-11-05'), const EthiopianDate(2018, 11, 5));
    });

    test('accepts Pagume 6 only in a leap year', () {
      expect(
          EthiopianDate.parse('2019-13-06'), const EthiopianDate(2019, 13, 6));
      expect(() => EthiopianDate.parse('2018-13-06'), throwsFormatException);
    });

    test('rejects days that do not exist', () {
      for (final bad in [
        '2018-00-01',
        '2018-14-01',
        '2018-01-00',
        '2018-01-31',
        '2018-13-07',
      ]) {
        expect(() => EthiopianDate.parse(bad), throwsFormatException,
            reason: bad);
        expect(EthiopianDate.tryParse(bad), isNull, reason: bad);
      }
    });

    test('rejects malformed input', () {
      for (final bad in [
        '',
        '2018',
        '2018-11',
        '18-11-05',
        '2018/11/05',
        ' 2018-11-05',
        '2018-11-05T00:00',
        '2018-011-05',
        'abcd-ef-gh',
      ]) {
        expect(() => EthiopianDate.parse(bad), throwsFormatException,
            reason: '"$bad"');
        expect(EthiopianDate.tryParse(bad), isNull, reason: '"$bad"');
      }
    });
  });
}
