import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final statutory = EthiopianHolidays.statutory;
  final all = EthiopianHolidays.all;

  group('Proclamation 1334/2024', () {
    test('lists thirteen non-working holidays and two working memorials', () {
      final workFree = statutory.holidays.where((h) => h.isWorkFree);
      final memorial = statutory.holidays.where((h) => !h.isWorkFree);

      // Twelve from the proclamation, plus Ginbot 20.
      expect(workFree, hasLength(13));
      expect(memorial.map((h) => h.id),
          ['et.martyrs_day', 'et.national_unity_day']);
    });

    test('memorial days are holidays but not days off', () {
      // The distinction the statute draws, and the reason isWorkFree is a
      // field of its own rather than being inferred from the category.
      expect(all.isHoliday(DateTime(2026, 2, 20)), isTrue);
      expect(all.isWorkFree(DateTime(2026, 2, 20)), isFalse);

      expect(all.isHoliday(DateTime(2026, 12, 8)), isTrue);
      expect(all.isWorkFree(DateTime(2026, 12, 8)), isFalse);
    });

    test('National Unity Day ships the observed 8 December', () {
      // The statute says the 9th; the House of Federation and ENA celebrate
      // on the 8th. Hosts wanting the statutory date override this id.
      for (var year = 2024; year <= 2030; year++) {
        expect(
            all.on(DateTime(year, 12, 8)).single.id, 'et.national_unity_day');
        expect(all.isHoliday(DateTime(year, 12, 9)), isFalse);
      }

      final statutoryDate = all.override([
        const Holiday(
          id: 'et.national_unity_day',
          rule: FixedGregorian(12, 9),
          names: {'en': 'Ethiopian National Unity Day'},
          isWorkFree: false,
        ),
      ]);
      expect(statutoryDate.isHoliday(DateTime(2026, 12, 9)), isTrue);
    });

    test('includes Ginbot 20 as a non-working holiday', () {
      // Included on the maintainer's authority: it was not in the English
      // transcription of 1334/2024, but that could not be checked against the
      // primary Amharic gazette. Suppressible by id for anyone who needs to
      // match the statute text exactly.
      for (var year = 2024; year <= 2030; year++) {
        expect(all.on(DateTime(year, 5, 28)).single.id, 'et.ginbot_20',
            reason: 'Ginbot 20 $year');
        expect(all.isWorkFree(DateTime(year, 5, 28)), isTrue);
      }

      final strict = all.without({'et.ginbot_20'});
      expect(strict.isHoliday(DateTime(2026, 5, 28)), isFalse);
    });
  });

  group('statutory dates hold against calendar drift', () {
    test('Genna is 7 January every year, never the 8th', () {
      // Art. 6 pins it "notwithstanding a change of date in a leap year",
      // so it must not follow Tahsas 29, which does drift.
      for (var year = 2020; year <= 2035; year++) {
        expect(statutory.on(DateTime(year, 1, 7)).single.id, 'et.genna');
        expect(statutory.isHoliday(DateTime(year, 1, 8)), isFalse,
            reason: 'Genna must not drift to 8 January in $year');
      }
    });

    test('Timkat, Meskel and Enkutatash likewise hold their dates', () {
      // `contains`, not `single`: a lunar holiday can land on the same day —
      // see the collision test below.
      for (var year = 2020; year <= 2035; year++) {
        expect(statutory.on(DateTime(year, 1, 19)).map((h) => h.id),
            contains('et.timkat'));
        expect(statutory.on(DateTime(year, 9, 27)).map((h) => h.id),
            contains('et.meskel'));
        expect(statutory.on(DateTime(year, 9, 11)).map((h) => h.id),
            contains('et.enkutatash'));
      }
    });

    test('two holidays can fall on the same day', () {
      // Mawlid drifts ~11 days earlier each Gregorian year, and in 2023 it
      // landed on Meskel. A day is therefore a list of holidays, not one.
      final meskelDay = statutory.on(DateTime(2023, 9, 27));

      expect(
          meskelDay.map((h) => h.id), containsAll(['et.meskel', 'et.mawlid']));
      expect(meskelDay, hasLength(2));
    });

    test('observances follow the Ethiopian calendar, so they do drift', () {
      // The counterpart to the above: Demera is Meskerem 16, so its Gregorian
      // date moves between 26 and 27 September.
      final days = {
        for (var year = 2020; year <= 2031; year++)
          year: EthiopianHolidays.observances
              .inRange(DateTime(year, 9), DateTime(year, 9, 30))
              .entries
              .where((e) => e.value.any((h) => h.id == 'et.demera'))
              .map((e) => e.key.day)
              .single,
      };
      expect(days.values.toSet(), {26, 27});
    });
  });

  group('movable and lunar holidays resolve', () {
    test('Fasika and Siklet land on the published 2026 dates', () {
      expect(all.on(DateTime(2026, 4, 12)).map((h) => h.id),
          contains('et.fasika'));
      expect(all.on(DateTime(2026, 4, 10)).map((h) => h.id),
          contains('et.siklet'));
      expect(all.isWorkFree(DateTime(2026, 4, 12)), isTrue);
    });

    test('the Eids use observed dates where they are known', () {
      final eid = statutory.on(DateTime(2025, 6, 6)).single;
      expect(eid.id, 'et.eid_al_adha');
      expect(eid.isEstimated, isFalse);

      expect(statutory.on(DateTime(2025, 3, 30)).single.id, 'et.eid_al_fitr');
      expect(statutory.on(DateTime(2024, 9, 15)).single.id, 'et.mawlid');
    });

    test('years past the observed table are flagged estimated', () {
      final found = statutory
          .inRange(DateTime(2040), DateTime(2040, 12, 31))
          .values
          .expand((h) => h)
          .where((h) => h.id == 'et.eid_al_fitr');

      expect(found, hasLength(1));
      expect(found.single.isEstimated, isTrue);
    });
  });

  group('dataset hygiene', () {
    test('every holiday has a unique id and an English name', () {
      final ids = all.holidays.map((h) => h.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: 'duplicate id');

      for (final holiday in all.holidays) {
        expect(holiday.names['en'], isNotNull, reason: holiday.id);
        expect(holiday.name(), isNot(holiday.id),
            reason: '${holiday.id} falls back to its id');
      }
    });

    test('every id is namespaced to Ethiopia', () {
      for (final holiday in all.holidays) {
        expect(holiday.id, startsWith('et.'));
      }
    });

    test('no observance is a day off', () {
      for (final holiday in EthiopianHolidays.observances.holidays) {
        expect(holiday.isWorkFree, isFalse, reason: holiday.id);
      }
    });

    test('a typical year has a plausible number of days off', () {
      // Thirteen work-free holidays, none of which collide in 2026.
      final daysOff = statutory
          .inRange(DateTime(2026), DateTime(2026, 12, 31))
          .entries
          .where((e) => e.value.any((h) => h.isWorkFree));
      expect(daysOff, hasLength(13));
    });
  });
}
