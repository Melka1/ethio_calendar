import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppDate.calendar = CalendarSystem.gregorian;
    AppDate.l10n = CalendarL10n.en;
  });

  group('AppDate.monthStart (Gregorian)', () {
    setUp(() => AppDate.calendar = CalendarSystem.gregorian);

    test('returns the first of the current month', () {
      expect(AppDate.monthStart(DateTime(2026, 7, 13)), DateTime(2026, 7));
    });

    test('steps backwards across the year boundary', () {
      expect(AppDate.monthStart(DateTime(2026, 1, 15), -1), DateTime(2025, 12));
    });

    test('steps forwards across the year boundary', () {
      expect(AppDate.monthStart(DateTime(2026, 12, 15), 1), DateTime(2027));
    });
  });

  group('AppDate.monthStart (Ethiopian)', () {
    setUp(() => AppDate.calendar = CalendarSystem.ethiopian);

    // 2026-07-13 is Hamle 6, 2018 — see EthiopianDate's anchors.
    test('returns the first of the current Ethiopian month', () {
      final start = AppDate.monthStart(DateTime(2026, 7, 13));
      final eth = EthiopianDate.fromGregorian(start);
      expect((eth.year, eth.month, eth.day), (2018, 11, 1));
    });

    test('steps from Meskerem back into Pagume of the previous year', () {
      // Meskerem 1, 2018.
      final meskerem = EthiopianDate.toGregorian(2018, 1, 1);
      final previous = EthiopianDate.fromGregorian(
        AppDate.monthStart(meskerem, -1),
      );
      expect((previous.year, previous.month, previous.day), (2017, 13, 1));
    });

    test('steps from Pagume forward into Meskerem of the next year', () {
      // Pagume 1, 2017.
      final pagume = EthiopianDate.toGregorian(2017, 13, 1);
      final next = EthiopianDate.fromGregorian(AppDate.monthStart(pagume, 1));
      expect((next.year, next.month, next.day), (2018, 1, 1));
    });
  });

  group('AppDate.monthDays', () {
    test('an Ethiopian month has 30 days', () {
      AppDate.calendar = CalendarSystem.ethiopian;
      final days = AppDate.monthDays(DateTime(2026, 7, 13));
      expect(days.length, 30);
      expect(AppDate.dayOfMonth(days.first), 1);
      expect(AppDate.dayOfMonth(days.last), 30);
    });

    test('Pagume has 5 days in a common year and 6 in a leap year', () {
      AppDate.calendar = CalendarSystem.ethiopian;
      final common = AppDate.monthDays(EthiopianDate.toGregorian(2017, 13, 1));
      expect(common.length, 5);
      // 2015 % 4 == 3, so Pagume has a sixth day.
      final leap = AppDate.monthDays(EthiopianDate.toGregorian(2015, 13, 1));
      expect(leap.length, 6);
    });
  });

  group('AppDate.previousMonthStart / nextMonthStart', () {
    test('stop at the Ethiopian year edges', () {
      AppDate.calendar = CalendarSystem.ethiopian;
      final meskerem = EthiopianDate.toGregorian(2018, 1, 15);
      final pagume = EthiopianDate.toGregorian(2017, 13, 2);
      expect(AppDate.previousMonthStart(meskerem), isNull);
      expect(AppDate.nextMonthStart(pagume), isNull);
    });

    test('stop at the Gregorian year edges', () {
      expect(AppDate.previousMonthStart(DateTime(2026, 1, 15)), isNull);
      expect(AppDate.nextMonthStart(DateTime(2026, 12, 15)), isNull);
    });
  });

  group('AppDate formatting', () {
    // 2024-08-09 is Nehase 3, 2016 and a Friday.
    final date = DateTime(2024, 8, 9);

    test('formats a Gregorian date in English', () {
      expect(AppDate.mediumDate(date), 'Aug 9, 2024');
      expect(AppDate.monthYear(date), 'August 2024');
      expect(AppDate.weekdayMonthDay(date), 'Friday, Aug 9');
      expect(AppDate.dayOfMonth(date), 9);
    });

    test('formats the same date as Ethiopian in Amharic', () {
      AppDate.calendar = CalendarSystem.ethiopian;
      AppDate.l10n = CalendarL10n.am;
      expect(AppDate.mediumDate(date), 'ነሐሴ 3, 2016');
      expect(AppDate.monthYear(date), 'ነሐሴ 2016');
      expect(AppDate.dayOfMonth(date), 3);
      // The weekday is the same physical day in both calendars.
      expect(AppDate.weekdayLong(date), 'ዓርብ');
    });

    test('isSameMonth follows the active calendar', () {
      // Aug 31 and Sep 1, 2024 are different Gregorian months but both fall
      // in Nehase 2016.
      final a = DateTime(2024, 8, 31);
      final b = DateTime(2024, 9);
      expect(AppDate.isSameMonth(a, b), isFalse);
      AppDate.calendar = CalendarSystem.ethiopian;
      expect(AppDate.isSameMonth(a, b), isTrue);
    });
  });
}
