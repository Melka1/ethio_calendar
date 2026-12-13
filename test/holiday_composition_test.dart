import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

/// Worked example of a host app bending the shipped holiday set to its own
/// needs — adding, overriding, suppressing and filtering — without forking the
/// package. Doubles as documentation for the composition API.
void main() {
  // Stand-in for what the package will ship once the Ethiopian dataset lands.
  final shipped = HolidayCalendar(const [
    Holiday(
      id: 'et.enkutatash',
      rule: FixedGregorian(9, 11),
      names: {'en': 'Enkutatash', 'am': 'እንቁጣጣሽ'},
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.adwa',
      rule: FixedGregorian(3, 2),
      names: {'en': 'Adwa Victory Day'},
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.martyrs',
      rule: FixedGregorian(2, 20),
      names: {'en': "Martyrs' Day"},
      categories: {HolidayCategory.memorial},
      isWorkFree: false,
    ),
  ]);

  test('a host adds its own holidays alongside the shipped ones', () {
    const foundingDay = Holiday(
      id: 'acme.founding',
      rule: FixedGregorian(6, 14),
      names: {'en': 'Founding Day'},
    );

    final calendar = shipped.merge(HolidayCalendar([foundingDay]));

    expect(calendar.isWorkFree(DateTime(2026, 6, 14)), isTrue);
    expect(calendar.isWorkFree(DateTime(2026, 3, 2)), isTrue);
    expect(calendar.holidays, hasLength(4));
  });

  test('a host expresses something no built-in rule covers', () {
    // Last calendar day of every month. Nothing in the package models this,
    // and nothing needs to — CustomRule is the escape hatch.
    final payday = Holiday(
      id: 'acme.payday',
      rule: CustomRule(
        (year) => [
          for (var month = 1; month <= 12; month++) DateTime(year, month + 1, 0)
        ],
      ),
      names: const {'en': 'Payday'},
      isWorkFree: false,
    );

    final calendar = shipped.merge(HolidayCalendar([payday]));

    expect(calendar.on(DateTime(2026, 2, 28)).single.id, 'acme.payday');
    expect(calendar.on(DateTime(2028, 2, 29)).single.id, 'acme.payday',
        reason: 'leap year');
    expect(calendar.on(DateTime(2026, 12, 31)).single.id, 'acme.payday');
    expect(calendar.on(DateTime(2026, 12, 30)), isEmpty);
  });

  test('a host overrides a shipped holiday by id', () {
    // Same identity, different rule and wording — e.g. a host that observes
    // the liturgical date rather than the statutory one.
    const observed = Holiday(
      id: 'et.enkutatash',
      rule: FixedEthiopian(1, 1),
      names: {'en': 'Ethiopian New Year'},
    );

    final calendar = shipped.override([observed]);

    expect(calendar.holidays, hasLength(3), reason: 'replaced, not appended');
    expect(calendar.holidays.first.id, 'et.enkutatash',
        reason: 'keeps its position');
    expect(
        calendar.on(DateTime(2026, 9, 11)).single.name(), 'Ethiopian New Year');
  });

  test('overriding survives translation, because ids are not display names',
      () {
    // The failure this design avoids: matching on "Adwa Victory Day" breaks
    // the moment the name is translated or reworded. The id does not move.
    final translated = shipped.override([
      const Holiday(
        id: 'et.adwa',
        rule: FixedGregorian(3, 2),
        names: {'en': 'Adwa Victory Day', 'am': 'የዓድዋ ድል በዓል'},
      ),
    ]);

    expect(translated.holidays, hasLength(3));
    expect(
        translated.on(DateTime(2026, 3, 2)).single.name('am'), 'የዓድዋ ድል በዓል');
  });

  test('a host suppresses a shipped holiday it does not observe', () {
    final calendar = shipped.without({'et.martyrs'});

    expect(calendar.isHoliday(DateTime(2026, 2, 20)), isFalse);
    expect(calendar.holidays, hasLength(2));
  });

  test('a host keeps only the days its staff actually get off', () {
    final daysOff = shipped.where((holiday) => holiday.isWorkFree);

    expect(daysOff.holidays.map((h) => h.id), ['et.enkutatash', 'et.adwa']);
    expect(daysOff.isHoliday(DateTime(2026, 2, 20)), isFalse);
  });

  test('composition chains, and leaves the original untouched', () {
    const extra = Holiday(
      id: 'acme.retreat',
      rule: FixedGregorian(8, 3),
      names: {'en': 'Company Retreat'},
    );

    final custom = shipped
        .without({'et.martyrs'})
        .override([
          const Holiday(
            id: 'et.adwa',
            rule: FixedGregorian(3, 2),
            names: {'en': 'Adwa'},
          ),
        ])
        .merge(HolidayCalendar([extra]))
        .where((holiday) => holiday.isWorkFree);

    expect(custom.holidays.map((h) => h.id),
        ['et.enkutatash', 'et.adwa', 'acme.retreat']);
    expect(custom.on(DateTime(2026, 3, 2)).single.name(), 'Adwa');

    // Every operation returned a new calendar; the shipped one still has all
    // three, so a host cannot corrupt a shared instance.
    expect(shipped.holidays, hasLength(3));
    expect(shipped.isHoliday(DateTime(2026, 2, 20)), isTrue);
  });
}
