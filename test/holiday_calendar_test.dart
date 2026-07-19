import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const newYear = Holiday(
    id: 'test.new_year',
    rule: FixedGregorian(1, 1),
    names: {'en': "New Year's Day", 'am': 'አዲስ ዓመት'},
  );

  // Named in law, but institutions stay open — the case that forces
  // isWorkFree to be separate from category.
  const martyrsDay = Holiday(
    id: 'test.martyrs',
    rule: FixedGregorian(2, 20),
    names: {'en': "Martyrs' Day"},
    categories: {HolidayCategory.memorial},
    isWorkFree: false,
  );

  const enkutatash = Holiday(
    id: 'test.enkutatash',
    rule: FixedEthiopian(1, 1),
    names: {'en': 'Enkutatash'},
  );

  test('finds holidays by day, ignoring any time component', () {
    final calendar = HolidayCalendar([newYear]);

    expect(calendar.on(DateTime(2026)).single.id, 'test.new_year');
    // A DateTime carrying a time must still match — mismatched keys are the
    // classic silent-miss bug in calendar widgets.
    expect(calendar.on(DateTime(2026, 1, 1, 13, 45)).single.id,
        'test.new_year');
    expect(calendar.on(DateTime(2026, 1, 2)), isEmpty);
  });

  test('separates "is a holiday" from "is a day off"', () {
    final calendar = HolidayCalendar([newYear, martyrsDay]);

    expect(calendar.isHoliday(DateTime(2026, 2, 20)), isTrue);
    expect(calendar.isWorkFree(DateTime(2026, 2, 20)), isFalse,
        reason: 'a memorial holiday is a working day');

    expect(calendar.isHoliday(DateTime(2026)), isTrue);
    expect(calendar.isWorkFree(DateTime(2026)), isTrue);
  });

  test('respects validity windows', () {
    const retired = Holiday(
      id: 'test.retired',
      rule: FixedGregorian(5, 28),
      names: {'en': 'Downfall of the Derg'},
      validTo: 2023,
    );
    final calendar = HolidayCalendar([retired]);

    expect(calendar.isHoliday(DateTime(2023, 5, 28)), isTrue);
    expect(calendar.isHoliday(DateTime(2024, 5, 28)), isFalse);
  });

  test('resolves each year once however many days are looked up', () {
    var resolutions = 0;
    final counted = Holiday(
      id: 'test.counted',
      rule: CustomRule((year) {
        resolutions++;
        return [DateTime(year, 3, 15)];
      }),
      names: const {'en': 'Counted'},
    );
    final calendar = HolidayCalendar([counted]);

    // A month grid asks about ~42 days per rebuild; that must not re-resolve.
    for (var day = 1; day <= 31; day++) {
      calendar.on(DateTime(2026, 3, day));
    }
    expect(resolutions, 1);

    calendar.on(DateTime(2027, 3, 15));
    expect(resolutions, 2, reason: 'a new year resolves once');
  });

  test('discards dates a custom rule files under the wrong year', () {
    // Out of contract: asked for `year`, this returns a date in the next one.
    // Left in, it would be cached under the wrong year and surface from a
    // range query, so the resolver drops it.
    final stray = Holiday(
      id: 'test.stray',
      rule: CustomRule((year) => [DateTime(year + 1, 2, 2)]),
      names: const {'en': 'Stray'},
    );
    final calendar = HolidayCalendar([stray]);

    expect(calendar.inRange(DateTime(2026), DateTime(2027, 12, 31)), isEmpty);
    expect(calendar.on(DateTime(2027, 2, 2)), isEmpty);
  });

  test('collects a date range across a year boundary', () {
    final calendar = HolidayCalendar([newYear, enkutatash]);
    final found = calendar.inRange(DateTime(2025, 9), DateTime(2026, 1, 31));

    expect(found.keys.map((d) => d.year).toSet(), {2025, 2026});
    expect(found[DateTime(2026)]?.single.id, 'test.new_year');
    expect(
      found.values.expand((h) => h).map((h) => h.id),
      contains('test.enkutatash'),
    );
  });

  test('warmUp resolves the neighbouring years too', () {
    var years = <int>{};
    final tracked = Holiday(
      id: 'test.tracked',
      rule: CustomRule((year) {
        years.add(year);
        return const [];
      }),
      names: const {'en': 'Tracked'},
    );
    HolidayCalendar([tracked]).warmUp(2026);

    expect(years, {2025, 2026, 2027});
  });

  group('composition', () {
    test('merge combines two sets', () {
      final merged =
          HolidayCalendar([newYear]).merge(HolidayCalendar([martyrsDay]));
      expect(merged.holidays, hasLength(2));
    });

    test('without suppresses by stable id, not display name', () {
      final calendar = HolidayCalendar([newYear, martyrsDay])
          .without({'test.martyrs'});

      expect(calendar.holidays.single.id, 'test.new_year');
      expect(calendar.isHoliday(DateTime(2026, 2, 20)), isFalse);
    });

    test('override replaces by id and keeps position', () {
      const moved = Holiday(
        id: 'test.martyrs',
        rule: FixedGregorian(3, 1),
        names: {'en': 'Moved'},
      );
      final calendar =
          HolidayCalendar([newYear, martyrsDay]).override([moved]);

      expect(calendar.holidays.map((h) => h.id),
          ['test.new_year', 'test.martyrs']);
      expect(calendar.isHoliday(DateTime(2026, 2, 20)), isFalse);
      expect(calendar.isHoliday(DateTime(2026, 3)), isTrue);
    });

    test('override appends an id that was not present', () {
      final calendar = HolidayCalendar([newYear]).override([martyrsDay]);
      expect(calendar.holidays, hasLength(2));
    });

    test('forRegion keeps nationwide holidays and drops other regions', () {
      const irreecha = Holiday(
        id: 'test.irreecha',
        rule: FixedEthiopian(1, 25),
        names: {'en': 'Irreecha'},
        categories: {HolidayCategory.observance},
        isWorkFree: false,
        regions: {'oromia'},
      );
      final all = HolidayCalendar([newYear, irreecha]);

      expect(all.forRegion('oromia').holidays, hasLength(2));
      expect(all.forRegion('tigray').holidays.single.id, 'test.new_year');
      expect(all.forRegion(null).holidays.single.id, 'test.new_year');
    });
  });

  group('names', () {
    test('resolve by language code', () {
      expect(newYear.name('am'), 'አዲስ ዓመት');
      expect(newYear.name('en'), "New Year's Day");
    });

    test('fall back to English, then to the id', () {
      // A partial translation degrades instead of showing nothing.
      expect(newYear.name('om'), "New Year's Day");
      const untranslated =
          Holiday(id: 'test.bare', rule: FixedGregorian(1, 1), names: {});
      expect(untranslated.name('en'), 'test.bare');
    });
  });
}
