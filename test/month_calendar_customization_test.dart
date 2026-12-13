import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final focused = DateTime(2026, 7, 13);

  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  Widget calendar({
    DateTime? focusedDate,
    CalendarStyle calendarStyle = const CalendarStyle(),
    HeaderStyle headerStyle = const HeaderStyle(),
    DaysOfWeekStyle daysOfWeekStyle = const DaysOfWeekStyle(),
    CalendarBuilders calendarBuilders = const CalendarBuilders(),
    StartingDayOfWeek startingDayOfWeek = StartingDayOfWeek.sunday,
    int Function(DateTime day)? eventCountForDay,
  }) {
    return MonthCalendar(
      focusedDate: focusedDate ?? focused,
      selectedDate: focused,
      onDaySelected: (_) {},
      onFocusedDateChanged: (_) {},
      firstDate: DateTime(2024),
      lastDate: DateTime(2027, 12, 31),
      calendarStyle: calendarStyle,
      headerStyle: headerStyle,
      daysOfWeekStyle: daysOfWeekStyle,
      calendarBuilders: calendarBuilders,
      startingDayOfWeek: startingDayOfWeek,
      eventCountForDay: eventCountForDay,
    );
  }

  tearDown(() => AppDate.config = const EthioCalendarConfig());

  testWidgets('startingDayOfWeek reorders columns; days keep their weekday',
      (tester) async {
    // Default: Sunday-first labels.
    await tester.pumpWidget(wrap(calendar()));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Sun')).dx,
      lessThan(tester.getCenter(find.text('Mon')).dx),
    );
    // July 8, 2026 is a Wednesday, so "8" sits in the Wed column. (An in-month
    // day, unlike "1" which now also appears as a disabled next-month cell.)
    expect(
      tester.getCenter(find.text('8')).dx,
      closeTo(tester.getCenter(find.text('Wed')).dx, 1),
    );

    await tester.pumpWidget(
      wrap(calendar(startingDayOfWeek: StartingDayOfWeek.monday)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Mon')).dx,
      lessThan(tester.getCenter(find.text('Sun')).dx),
    );
    // The columns moved, and "8" moved with its weekday.
    expect(
      tester.getCenter(find.text('8')).dx,
      closeTo(tester.getCenter(find.text('Wed')).dx, 1),
    );
  });

  testWidgets('builders replace the header, labels, cells, and markers',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        calendar(
          eventCountForDay: (day) => day.day == 20 ? 3 : 0,
          calendarBuilders: CalendarBuilders(
            headerTitleBuilder: (context, day) => const Text('HEADER'),
            dowBuilder: (context, weekday) => Text('W$weekday'),
            selectedBuilder: (context, day, focusedDay) => const Text('SEL'),
            markerBuilder: (context, day, count) =>
                count == 0 ? null : Text('$count events'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HEADER'), findsOneWidget);
    expect(find.text('July 2026'), findsNothing);
    for (var weekday = 1; weekday <= 7; weekday++) {
      expect(find.text('W$weekday'), findsOneWidget);
    }
    expect(find.text('SEL'), findsOneWidget);
    expect(find.text('13'), findsNothing);
    expect(find.text('3 events'), findsOneWidget);
  });

  testWidgets('todayBuilder takes over the cell matching the current day',
      (tester) async {
    // Focus whatever month holds the real today, so the test doesn't depend
    // on the wall clock.
    await tester.pumpWidget(
      wrap(
        calendar(
          focusedDate: DateTime.now(),
          calendarBuilders: CalendarBuilders(
            todayBuilder: (context, day, focusedDay) => const Text('TODAY'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TODAY'), findsOneWidget);
  });

  testWidgets('styles override the theme-derived defaults', (tester) async {
    const red = Color(0xFFFF0000);
    await tester.pumpWidget(
      wrap(
        calendar(
          calendarStyle:
              const CalendarStyle(weekendTextStyle: TextStyle(color: red)),
          headerStyle: HeaderStyle(
            titleTextFormatter: (day) => 'Custom ${day.year}',
            leftChevronVisible: false,
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            dowTextFormatter: (weekday) => 'D$weekday',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Custom 2026'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    expect(find.text('D7'), findsOneWidget);
    expect(find.text('Sun'), findsNothing);

    // July 5, 2026 is a Sunday — a weekend day; July 6 a Monday.
    expect(tester.widget<Text>(find.text('5')).style?.color, red);
    expect(tester.widget<Text>(find.text('6')).style?.color, isNot(red));
  });

  testWidgets('markersMaxCount caps the marker dots', (tester) async {
    const green = Color(0xFF00FF00);
    await tester.pumpWidget(
      wrap(
        calendar(
          eventCountForDay: (day) => day.day == 20 ? 5 : 0,
          calendarStyle: const CalendarStyle(
            markersMaxCount: 2,
            markerDecoration: BoxDecoration(color: green),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final dots = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration == const BoxDecoration(color: green),
    );
    expect(dots, findsNWidgets(2));
  });
}
