import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EthioCalendarConfig equality', () {
    const base = EthioCalendarConfig(
      calendar: CalendarSystem.ethiopian,
      l10n: CalendarL10n.am,
      geezDayNumbers: true,
    );

    test('equal field values are equal, with equal hash codes', () {
      // copyWith() builds a new, non-identical instance with the same fields.
      final copy = base.copyWith();
      expect(identical(copy, base), isFalse);
      expect(copy, base);
      expect(copy.hashCode, base.hashCode);
    });

    test('each field on its own breaks equality', () {
      // A field missing from == would leave EthioCalendarScope unable to see
      // the change, and calendars below it would silently stop rebuilding.
      final variants = {
        'calendar': base.copyWith(calendar: CalendarSystem.gregorian),
        'l10n': base.copyWith(l10n: CalendarL10n.om),
        'geezDayNumbers': base.copyWith(geezDayNumbers: false),
      };
      variants.forEach((field, variant) {
        expect(variant, isNot(base), reason: '$field ignored by ==');
      });
    });

    test('copyWith replaces only the fields it is given', () {
      final changed = base.copyWith(calendar: CalendarSystem.gregorian);
      expect(changed.calendar, CalendarSystem.gregorian);
      expect(changed.l10n, same(CalendarL10n.am));
      expect(changed.geezDayNumbers, isTrue);
    });

    test('compares custom strings by identity, erring towards rebuilding', () {
      // CalendarL10n defines no ==, so two separately built but identical
      // locales compare unequal. That costs a redundant rebuild, never a
      // missed one, which is the safe direction. Pinned so a change to it is
      // deliberate.
      CalendarL10n custom() => CalendarL10n(
            monthsLong: List.of(CalendarL10n.en.monthsLong),
            monthsShort: CalendarL10n.en.monthsShort,
            ethMonths: CalendarL10n.en.ethMonths,
            weekdaysLong: CalendarL10n.en.weekdaysLong,
            weekdaysShort: CalendarL10n.en.weekdaysShort,
            today: 'Today',
            yesterday: 'Yesterday',
            tomorrow: 'Tomorrow',
            calendar: 'Calendar',
            calendarGregorian: 'Gregorian',
            calendarEthiopian: 'Ethiopian',
          );

      expect(
        EthioCalendarConfig(l10n: custom()),
        isNot(EthioCalendarConfig(l10n: custom())),
      );
    });
  });

  group('EthioCalendarScope notification', () {
    testWidgets('rebuilds dependents only when the config really changes',
        (tester) async {
      var builds = 0;
      final probe = Builder(builder: (context) {
        EthioCalendarScope.of(context);
        builds++;
        return const SizedBox();
      });

      Future<void> pumpWith(EthioCalendarConfig config) => tester.pumpWidget(
            EthioCalendarScope(config: config, child: probe),
          );

      const ethiopian = EthioCalendarConfig(calendar: CalendarSystem.ethiopian);
      await pumpWith(ethiopian);
      expect(builds, 1);

      // A new but equal instance: nothing to redraw.
      await pumpWith(ethiopian.copyWith());
      expect(builds, 1);

      await pumpWith(ethiopian.copyWith(geezDayNumbers: true));
      expect(builds, 2);

      await pumpWith(const EthioCalendarConfig());
      expect(builds, 3);
    });
  });
}
