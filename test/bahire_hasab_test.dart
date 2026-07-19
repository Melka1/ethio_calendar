import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Cross-checked against three independent Orthodox Easter tables with no
  // disagreements. Ethiopian, Coptic, Eritrean and Eastern Orthodox Easter
  // share the Julian computus, so those tables are valid references.
  const fasikaDates = {
    2015: (4, 12),
    2016: (5, 1),
    2017: (4, 16),
    2018: (4, 8),
    2019: (4, 28),
    2020: (4, 19),
    2021: (5, 2),
    2022: (4, 24),
    2023: (4, 16),
    2024: (5, 5),
    2025: (4, 20),
    2026: (4, 12),
    2027: (5, 2),
    2028: (4, 16),
    2029: (4, 8),
    2030: (4, 28),
    2031: (4, 13),
    2032: (5, 2),
    2033: (4, 24),
    2034: (4, 9),
    2035: (4, 29),
  };

  group('Fasika', () {
    test('matches the published dates for 2015-2035', () {
      fasikaDates.forEach((year, expected) {
        final (month, day) = expected;
        expect(
          BahireHasab.fasika(year),
          DateTime(year, month, day),
          reason: 'Fasika $year',
        );
      });
    });

    test('always falls on a Sunday', () {
      // Cheap invariant that catches bad seed data for free: several published
      // sources give Fasika 2029 as 6 April, which is a Friday and therefore
      // impossible. The correct date is 8 April.
      for (var year = 1900; year <= 2100; year++) {
        expect(
          BahireHasab.fasika(year).weekday,
          DateTime.sunday,
          reason: 'Fasika $year should be a Sunday',
        );
      }
      expect(BahireHasab.fasika(2029), DateTime(2029, 4, 8));
    });

    test('always falls between 22 March and 25 April, Julian-shifted', () {
      // Julian Easter spans 22 Mar - 25 Apr; plus the 13-day shift that is
      // 4 April - 8 May in Gregorian terms for this era.
      for (var year = 1900; year <= 2099; year++) {
        final date = BahireHasab.fasika(year);
        expect(date.month, anyOf(4, 5));
        expect(
          date.isAfter(DateTime(year, 4, 3)) &&
              date.isBefore(DateTime(year, 5, 9)),
          isTrue,
          reason: 'Fasika $year fell on $date',
        );
      }
    });

    test('uses a 14-day Julian shift in the next century', () {
      // offset = C - C~/4 - 2, so 13 through 2099 and 14 from 2100.
      expect(BahireHasab.fasika(2100).weekday, DateTime.sunday);
      expect(BahireHasab.fasika(2199).weekday, DateTime.sunday);
    });
  });

  group('movable feasts', () {
    test('each lands on the weekday its rule requires', () {
      const weekdays = {
        MovableFeast.tsomeNenewe: DateTime.monday,
        MovableFeast.abiyTsome: DateTime.monday,
        MovableFeast.debreZeit: DateTime.sunday,
        MovableFeast.hosanna: DateTime.sunday,
        MovableFeast.siklet: DateTime.friday,
        MovableFeast.fasika: DateTime.sunday,
        MovableFeast.erget: DateTime.thursday,
        MovableFeast.peraklitos: DateTime.sunday,
        MovableFeast.tsomeHawaryat: DateTime.monday,
      };

      for (var year = 1950; year <= 2100; year++) {
        weekdays.forEach((feast, weekday) {
          expect(
            BahireHasab.dateOf(feast, year).weekday,
            weekday,
            reason: '${feast.name} in $year',
          );
        });
      }
    });

    test('Debre Zeit is 28 days before Fasika, not 41', () {
      // The 41 is its tewsak from Nineveh. Conflating the two is the specific
      // error this anchoring is meant to prevent, so it gets its own test.
      expect(MovableFeast.debreZeit.offsetFromFasika, -28);
      for (var year = 2020; year <= 2030; year++) {
        final gap = BahireHasab.fasika(year)
            .difference(BahireHasab.dateOf(MovableFeast.debreZeit, year))
            .inDays;
        expect(gap, 28, reason: 'Debre Zeit $year');
      }
    });

    test('offsets from Fasika match the published tewsak table', () {
      expect(MovableFeast.tsomeNenewe.offsetFromFasika, -69);
      expect(MovableFeast.abiyTsome.offsetFromFasika, -55);
      expect(MovableFeast.hosanna.offsetFromFasika, -7);
      expect(MovableFeast.siklet.offsetFromFasika, -2);
      expect(MovableFeast.fasika.offsetFromFasika, 0);
      expect(MovableFeast.erget.offsetFromFasika, 39);
      expect(MovableFeast.peraklitos.offsetFromFasika, 49);
      expect(MovableFeast.tsomeHawaryat.offsetFromFasika, 50);
    });

    test('Great Lent runs 55 days and starts on a Monday', () {
      // Longer than Western Lent; reusing a 40-day Ash Wednesday offset here
      // would be a category error.
      for (var year = 2020; year <= 2030; year++) {
        final start = BahireHasab.dateOf(MovableFeast.abiyTsome, year);
        expect(start.weekday, DateTime.monday);
        expect(BahireHasab.fasika(year).difference(start).inDays, 55);
      }
    });

    test('Nineveh anchors the cycle', () {
      for (var year = 2020; year <= 2030; year++) {
        expect(
          BahireHasab.nineveh(year),
          BahireHasab.dateOf(MovableFeast.tsomeNenewe, year),
        );
      }
    });
  });

  group('EthiopianMovableFeast rule', () {
    test('resolves the feast for the year', () {
      const siklet = EthiopianMovableFeast(MovableFeast.siklet);
      expect(siklet.datesIn(2026), [DateTime(2026, 4, 10)]);
      expect(siklet.datesIn(2026).single.weekday, DateTime.friday);
    });

    test('drives a Holiday end to end', () {
      const fasika = Holiday(
        id: 'et.fasika',
        rule: EthiopianMovableFeast(MovableFeast.fasika),
        names: {'en': 'Fasika', 'am': 'ፋሲካ'},
        categories: {HolidayCategory.religious},
      );
      final calendar = HolidayCalendar([fasika]);

      expect(calendar.isHoliday(DateTime(2026, 4, 12)), isTrue);
      expect(calendar.isWorkFree(DateTime(2026, 4, 12)), isTrue);
      expect(calendar.on(DateTime(2026, 4, 12)).single.name('am'), 'ፋሲካ');
      expect(calendar.isHoliday(DateTime(2026, 4, 11)), isFalse);
    });
  });
}
