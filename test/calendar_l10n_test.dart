import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarL10n.forLocale', () {
    test('returns each built-in locale by its code', () {
      expect(CalendarL10n.forLocale('en'), same(CalendarL10n.en));
      expect(CalendarL10n.forLocale('am'), same(CalendarL10n.am));
      expect(CalendarL10n.forLocale('om'), same(CalendarL10n.om));
      expect(CalendarL10n.forLocale('ti'), same(CalendarL10n.ti));
    });

    test('falls back to English for any other code', () {
      // The path every host hits for a language the package does not ship.
      for (final code in ['fr', '', 'EN', 'am_ET', 'so']) {
        expect(
          CalendarL10n.forLocale(code),
          same(CalendarL10n.en),
          reason: '"$code"',
        );
      }
    });
  });

  group('every built-in locale', () {
    CalendarL10n.builtIn.forEach((code, l10n) {
      group(code, () {
        test('declares the language code it is registered under', () {
          // Holiday names are looked up by this code, so a mismatch would
          // silently show English holiday names.
          expect(l10n.languageCode, code);
        });

        test('has the documented list lengths', () {
          expect(l10n.monthsLong, hasLength(12));
          expect(l10n.monthsShort, hasLength(12));
          expect(l10n.ethMonths, hasLength(13));
          expect(l10n.weekdaysLong, hasLength(7));
          expect(l10n.weekdaysShort, hasLength(7));
        });

        test('has no blank or duplicate names', () {
          final lists = {
            'monthsLong': l10n.monthsLong,
            'monthsShort': l10n.monthsShort,
            'ethMonths': l10n.ethMonths,
            'weekdaysLong': l10n.weekdaysLong,
            'weekdaysShort': l10n.weekdaysShort,
          };
          lists.forEach((name, list) {
            expect(list.where((s) => s.trim().isEmpty), isEmpty,
                reason: '$name has a blank entry');
            expect(list.toSet(), hasLength(list.length),
                reason: '$name has a duplicate entry');
          });

          for (final word in [
            l10n.today,
            l10n.yesterday,
            l10n.tomorrow,
            l10n.calendar,
            l10n.calendarGregorian,
            l10n.calendarEthiopian,
          ]) {
            expect(word.trim(), isNotEmpty);
          }
        });

        test('formats real dates through the config', () {
          // Exercises the strings end to end in both calendars, which is the
          // only coverage om and ti otherwise get.
          for (final calendar in CalendarSystem.values) {
            final config = EthioCalendarConfig(calendar: calendar, l10n: l10n);
            for (var day = DateTime(2026, 9, 1);
                day.isBefore(DateTime(2027, 9, 12));
                day = day.add(const Duration(days: 7))) {
              expect(config.mediumDate(day), isNotEmpty);
              expect(config.weekdayMonthDay(day), isNotEmpty);
            }
          }
        });
      });
    });
  });
}
