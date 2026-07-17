import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-07-13 → Hamle 6, 2018 in the Ethiopian calendar.
  final focused = DateTime(2026, 7, 13);

  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  /// Wired the way a screen wires it: the page it lands on is fed straight
  /// back in as the focused date, and recorded in [paged] on the way through.
  Widget calendar({
    List<DateTime>? paged,
    DateTime? focusedDate,
    MonthCalendarFormat format = MonthCalendarFormat.month,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    var focus = focusedDate ?? focused;

    return StatefulBuilder(
      builder: (context, setState) => MonthCalendar(
        focusedDate: focus,
        selectedDate: focused,
        onDaySelected: (_) {},
        onFocusedDateChanged: (day) {
          paged?.add(day);
          setState(() => focus = day);
        },
        firstDate: firstDate ?? DateTime(2024),
        lastDate: lastDate ?? DateTime(2027, 12, 31),
        format: format,
      ),
    );
  }

  tearDown(() => AppDate.config = const EthioCalendarConfig());

  testWidgets('renders the Gregorian month when Gregorian is active',
      (tester) async {
    await tester.pumpWidget(wrap(calendar()));
    await tester.pumpAndSettle();

    expect(find.text('July 2026'), findsOneWidget);
    // July has 31 days.
    expect(find.text('31'), findsOneWidget);
  });

  testWidgets('renders the Ethiopian month when Ethiopian is active',
      (tester) async {
    AppDate.calendar = CalendarSystem.ethiopian;
    await tester.pumpWidget(wrap(calendar()));
    await tester.pumpAndSettle();

    expect(find.text('Hamle 2018'), findsOneWidget);
    // Ethiopian months are exactly 30 days — no 31st, and the grid is numbered
    // in Ethiopian days rather than the Gregorian ones underneath. Hamle 30
    // shows once, plus Sene 30 as a disabled leading outside day.
    expect(find.text('30'), findsNWidgets(2));
    expect(find.text('31'), findsNothing);
  });

  testWidgets('renders Amharic month names when the Amharic strings are active',
      (tester) async {
    AppDate.calendar = CalendarSystem.ethiopian;
    AppDate.l10n = CalendarL10n.am;
    await tester.pumpWidget(wrap(calendar()));
    await tester.pumpAndSettle();

    expect(find.text('ሐምሌ 2018'), findsOneWidget);
  });

  /// Drags the grid sideways: left pulls the next page in, right the previous.
  Future<void> swipe(WidgetTester tester, {required bool forward}) async {
    await tester.fling(
      find.text('13'),
      Offset(forward ? -200 : 200, 0),
      800,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('swiping the expanded grid pages a month at a time',
      (tester) async {
    final paged = <DateTime>[];
    await tester.pumpWidget(wrap(calendar(paged: paged)));
    await tester.pumpAndSettle();

    await swipe(tester, forward: true);
    expect(find.text('August 2026'), findsOneWidget);

    // Back the way we came: the page view holds its place, so this returns to
    // July rather than stepping on to June.
    await swipe(tester, forward: false);

    expect(paged, [DateTime(2026, 8), DateTime(2026, 7)]);
    expect(find.text('July 2026'), findsOneWidget);
  });

  testWidgets('chevrons page by Ethiopian months across the year',
      (tester) async {
    AppDate.calendar = CalendarSystem.ethiopian;
    final paged = <DateTime>[];
    // Pagume 2, 2017.
    final pagume = EthiopianDate.toGregorian(2017, 13, 2);
    await tester.pumpWidget(
      wrap(calendar(paged: paged, focusedDate: pagume)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pagume 2017'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    final next = EthiopianDate.fromGregorian(paged.single);
    expect((next.year, next.month, next.day), (2018, 1, 1));
    expect(find.text('Meskerem 2018'), findsOneWidget);
  });

  testWidgets('swiping the collapsed grid pages two weeks at a time',
      (tester) async {
    // July 2026 falls into five Sunday-first weeks, sliced into pages of two:
    // the 1st–11th, the 12th–25th, then the 26th–31st. The 13th is on the
    // second.
    final paged = <DateTime>[];
    await tester.pumpWidget(
      wrap(
        calendar(
          paged: paged,
          format: MonthCalendarFormat.twoWeeks,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    // Its neighbours are a page away, not on screen.
    expect(find.text('11'), findsNothing);
    expect(find.text('26'), findsNothing);

    await swipe(tester, forward: true);
    expect(paged, [DateTime(2026, 7, 26)]);
    expect(find.text('26'), findsOneWidget);

    await tester.fling(find.text('26'), const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    expect(paged.last, DateTime(2026, 7, 12));
  });

  testWidgets('paging off the end of a collapsed month lands in the next one',
      (tester) async {
    final paged = <DateTime>[];
    await tester.pumpWidget(
      wrap(
        calendar(
          // July's last page: the 26th–31st.
          paged: paged,
          focusedDate: DateTime(2026, 7, 26),
          format: MonthCalendarFormat.twoWeeks,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.text('26'), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();

    expect(paged, [DateTime(2026, 8)]);
  });

  testWidgets('paging off the front of a collapsed month lands in the previous',
      (tester) async {
    final paged = <DateTime>[];
    await tester.pumpWidget(
      wrap(
        calendar(
          // July's first page.
          paged: paged,
          focusedDate: DateTime(2026, 7),
          format: MonthCalendarFormat.twoWeeks,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.text('1'), const Offset(200, 0), 800);
    await tester.pumpAndSettle();

    // June's last page — the 28th–30th — so paging back mirrors paging forward.
    expect(paged, [DateTime(2026, 6, 28)]);
  });

  testWidgets('a half-finished drag shows both pages, and settles back',
      (tester) async {
    final paged = <DateTime>[];
    await tester.pumpWidget(wrap(calendar(paged: paged)));
    await tester.pumpAndSettle();

    // Drag part of the way to August and hold: the page follows the finger, so
    // July and August are both on screen. The first move only takes up the
    // touch slop, the second is what drags.
    final drag = await tester.startGesture(tester.getCenter(find.text('13')));
    await drag.moveBy(const Offset(-30, 0));
    await drag.moveBy(const Offset(-100, 0));
    await tester.pump();

    expect(find.text('July 2026'), findsOneWidget);
    expect(find.text('15'), findsNWidgets(2));

    // Too short a drag to turn the page, so it settles back on July.
    await drag.up();
    await tester.pumpAndSettle();

    expect(paged, isEmpty);
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('a drag past halfway keeps following the finger', (tester) async {
    // The parent feeds the page turn straight back in as focusedDate mid-drag
    // (onPageChanged fires as the drag crosses the middle). That update must
    // not start a page animation of its own — that would snatch the page out
    // from under the finger, and here, cancel the drag back to July.
    final paged = <DateTime>[];
    await tester.pumpWidget(wrap(calendar(paged: paged)));
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(tester.getCenter(find.text('13')));
    await drag.moveBy(const Offset(-30, 0));
    await drag.moveBy(const Offset(-500, 0));
    await tester.pump();
    expect(paged, [DateTime(2026, 8)]);

    // Drag most of the way back: still following the finger, not an animation.
    await drag.moveBy(const Offset(450, 0));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    expect(paged.last, DateTime(2026, 7));
    expect(find.text('July 2026'), findsOneWidget);
  });

  testWidgets('swiping past the first or last month does nothing',
      (tester) async {
    final paged = <DateTime>[];
    await tester.pumpWidget(
      wrap(
        calendar(
          // The only month there is: nothing to page to on either side.
          paged: paged,
          firstDate: DateTime(2026, 7),
          lastDate: DateTime(2026, 7, 31),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await swipe(tester, forward: true);
    await swipe(tester, forward: false);

    expect(paged, isEmpty);
    expect(find.text('July 2026'), findsOneWidget);
  });

  testWidgets('fills the grid edges with disabled neighbouring-month days',
      (tester) async {
    await tester.pumpWidget(wrap(calendar()));
    await tester.pumpAndSettle();

    // July 1, 2026 is a Wednesday, so the first row leads with June 28–30, and
    // the last row trails into August 1 — filling the grid to whole weeks.
    // June 30 shares its text with July 30, so it shows twice.
    expect(find.text('30'), findsNWidgets(2));
    // August 1 shares its text with July 1 — two "1"s.
    expect(find.text('1'), findsNWidgets(2));

    // Those outside days aren't tappable: tapping August 1 (the trailing "1")
    // selects nothing.
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        MonthCalendar(
          focusedDate: focused,
          selectedDate: focused,
          onDaySelected: (_) => tapped++,
          onFocusedDateChanged: (_) {},
          firstDate: DateTime(2024),
          lastDate: DateTime(2027, 12, 31),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The last "1" in tree order is the trailing August day.
    await tester.tap(find.text('1').last);
    await tester.pump();
    expect(tapped, 0);
    // The in-month "1" (July) still selects.
    await tester.tap(find.text('1').first);
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('a collapsed page is always two full weeks', (tester) async {
    // July's last slice is a single in-month week (the 26th–31st). It is padded
    // back up to two weeks with disabled August days, so the page is the same
    // height as every other collapsed page.
    await tester.pumpWidget(
      wrap(
        calendar(
          focusedDate: DateTime(2026, 7, 26),
          format: MonthCalendarFormat.twoWeeks,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The page is two full weeks: the in-month 26–31, then a padded week of
    // disabled August days (1–8). Without padding the last row (August 7, 8)
    // wouldn't exist...
    expect(find.text('7'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    // ...and it stops at two weeks — no August 9 spilling into a third.
    expect(find.text('9'), findsNothing);
  });

  testWidgets('collapsing and expanding keeps the focused day on screen',
      (tester) async {
    // Collapsing re-slices the month into different pages, so the page the
    // controller is sitting on stops meaning what it did — it has to be moved
    // onto the slice holding the focused day, and without asking for a rebuild
    // part-way through the frame that is already laying the page view out.
    var format = MonthCalendarFormat.month;
    late StateSetter setFormat;

    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) {
            setFormat = setState;
            return MonthCalendar(
              focusedDate: focused,
              selectedDate: focused,
              onDaySelected: (_) {},
              onFocusedDateChanged: (_) {},
              firstDate: DateTime(2024),
              lastDate: DateTime(2027, 12, 31),
              format: format,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('31'), findsOneWidget);

    setFormat(() => format = MonthCalendarFormat.twoWeeks);
    await tester.pumpAndSettle();

    // The slice holding the 13th, and nothing either side of it.
    expect(find.text('12'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('11'), findsNothing);
    expect(find.text('26'), findsNothing);
    expect(find.text('July 2026'), findsOneWidget);

    setFormat(() => format = MonthCalendarFormat.month);
    await tester.pumpAndSettle();

    expect(find.text('31'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
  });
}
