import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // January 2026: Genna on the 7th, Timkat on the 19th.
  final focused = DateTime(2026, 1, 15);
  const holidayRed = Color(0xFFCC0000);

  Widget wrap({
    HolidayCalendar? holidays,
    CalendarStyle calendarStyle = const CalendarStyle(),
    CalendarBuilders calendarBuilders = const CalendarBuilders(),
    DateTime? selected,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: MonthCalendar(
          focusedDate: focused,
          selectedDate: selected ?? focused,
          onDaySelected: (_) {},
          onFocusedDateChanged: (_) {},
          firstDate: DateTime(2024),
          lastDate: DateTime(2027, 12, 31),
          holidays: holidays,
          calendarStyle: calendarStyle,
          calendarBuilders: calendarBuilders,
        ),
      ),
    );
  }

  tearDown(() => AppDate.config = const EthioCalendarConfig());

  testWidgets('holidays are unstyled unless a style asks for it',
      (tester) async {
    await tester.pumpWidget(wrap(holidays: EthiopianHolidays.statutory));
    await tester.pumpAndSettle();

    // Passing holidays alone must not change the look — the defaults are
    // "same as a normal day", so existing hosts see no surprise.
    expect(tester.widget<Text>(find.text('7')).style?.color,
        tester.widget<Text>(find.text('8')).style?.color);
  });

  testWidgets('holidayTextStyle applies to holiday days only', (tester) async {
    await tester.pumpWidget(
      wrap(
        holidays: EthiopianHolidays.statutory,
        calendarStyle: const CalendarStyle(
          holidayTextStyle: TextStyle(color: holidayRed),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Genna (7 Jan) and Timkat (19 Jan) are holidays; their neighbours are not.
    expect(tester.widget<Text>(find.text('7')).style?.color, holidayRed);
    expect(tester.widget<Text>(find.text('19')).style?.color, holidayRed);
    expect(tester.widget<Text>(find.text('8')).style?.color, isNot(holidayRed));
    expect(
        tester.widget<Text>(find.text('20')).style?.color, isNot(holidayRed));
  });

  testWidgets('selection outranks holiday styling', (tester) async {
    // Resolution order is today -> selected -> holiday, so a selected holiday
    // still reads as selected.
    await tester.pumpWidget(
      wrap(
        holidays: EthiopianHolidays.statutory,
        selected: DateTime(2026, 1, 7),
        calendarStyle: const CalendarStyle(
          holidayTextStyle: TextStyle(color: holidayRed),
          selectedTextStyle: TextStyle(color: Color(0xFF0000CC)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text('7')).style?.color,
        const Color(0xFF0000CC));
    expect(tester.widget<Text>(find.text('19')).style?.color, holidayRed);
  });

  testWidgets('holidayBuilder receives the holidays themselves',
      (tester) async {
    // The point of handing over the payload: a cell can render the name
    // without a second lookup, which a bare predicate cannot do.
    await tester.pumpWidget(
      wrap(
        holidays: EthiopianHolidays.statutory,
        calendarBuilders: CalendarBuilders(
          holidayBuilder: (context, day, focusedDay, holidays) =>
              Text(holidays.single.name()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Genna'), findsOneWidget);
    expect(find.text('Timkat'), findsOneWidget);
    expect(find.text('7'), findsNothing, reason: 'replaced by the builder');
  });

  testWidgets('holiday names follow the active locale', (tester) async {
    AppDate.l10n = CalendarL10n.am;
    await tester.pumpWidget(
      wrap(
        holidays: EthiopianHolidays.statutory,
        calendarBuilders: CalendarBuilders(
          holidayBuilder: (context, day, focusedDay, holidays) => Text(
            holidays.single
                .name(EthioCalendarScope.of(context).l10n.languageCode),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ገና'), findsOneWidget);
    expect(find.text('Genna'), findsNothing);
  });

  testWidgets('neighbouring-month days are never marked as holidays',
      (tester) async {
    // January 2026's grid trails into February. Those cells are disabled, so
    // they must not pick up holiday styling either.
    await tester.pumpWidget(
      wrap(
        holidays: HolidayCalendar([
          const Holiday(
            id: 'test.everyday',
            rule: CustomRule(_everyDayOfFebruary),
            names: {'en': 'Every February day'},
          ),
        ]),
        calendarBuilders: CalendarBuilders(
          holidayBuilder: (context, day, focusedDay, holidays) =>
              const Text('HOL'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HOL'), findsNothing);
  });

  testWidgets('no holidays supplied means no lookups and no change',
      (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('January 2026'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });
}

List<DateTime> _everyDayOfFebruary(int year) =>
    [for (var day = 1; day <= 28; day++) DateTime(year, 2, day)];
