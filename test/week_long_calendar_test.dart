import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ethiopian = EthioCalendarConfig(calendar: CalendarSystem.ethiopian);

  // Mirrors the widget's private layout constants; if those change, these
  // expectations should be revisited along with them.
  const itemExtent = 48.0;
  const alignment = 0.425;
  const width = 280.0;

  /// Where the strip should scroll to put day [dayOfMonth] in view.
  double expectedOffset(int dayOfMonth, int daysInMonth) {
    final target =
        (dayOfMonth - 1) * itemExtent - (width - itemExtent) * alignment;
    final max = daysInMonth * itemExtent - width;
    return target.clamp(0.0, max < 0 ? 0.0 : max);
  }

  Widget host(
    DateTime selected, {
    EthioCalendarConfig config = const EthioCalendarConfig(),
    ValueChanged<DateTime>? onDaySelected,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: EthioCalendarScope(
            config: config,
            child: WeekLongCalendar(
              selectedDate: selected,
              onDaySelected: onDaySelected ?? (_) {},
            ),
          ),
        ),
      );

  ListView strip(WidgetTester tester) => tester.widget(find.byType(ListView));

  int itemCount(WidgetTester tester) =>
      (strip(tester).childrenDelegate as SliverChildBuilderDelegate)
          .childCount!;

  double offset(WidgetTester tester) => strip(tester).controller!.offset;

  group('shows one button per day of the active calendar\'s month', () {
    testWidgets('31 for July', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 13)));
      expect(itemCount(tester), 31);
    });

    testWidgets('28 for a common-year February', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 2, 10)));
      expect(itemCount(tester), 28);
    });

    testWidgets('30 for an Ethiopian month', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 13), config: ethiopian));
      expect(itemCount(tester), 30);
    });

    testWidgets('5 or 6 for Pagume', (tester) async {
      await tester.pumpWidget(
        host(EthiopianDate.toGregorian(2018, 13, 2), config: ethiopian),
      );
      expect(itemCount(tester), 5);

      await tester.pumpWidget(
        host(EthiopianDate.toGregorian(2019, 13, 2), config: ethiopian),
      );
      expect(itemCount(tester), 6, reason: '2019 E.C. is a leap year');
    });
  });

  group('auto-scroll', () {
    testWidgets('brings a mid-month day into view on first build',
        (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 20)));
      await tester.pumpAndSettle();
      expect(offset(tester), closeTo(expectedOffset(20, 31), 0.01));
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('stays at the start for early days', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 2)));
      await tester.pumpAndSettle();
      expect(offset(tester), 0);
    });

    testWidgets('clamps to the end for the last day', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 31)));
      await tester.pumpAndSettle();
      expect(offset(tester), closeTo(expectedOffset(31, 31), 0.01));
      expect(
          offset(tester), strip(tester).controller!.position.maxScrollExtent);
    });

    testWidgets('positions by the Ethiopian day of month', (tester) async {
      // 2026-07-31 is Hamle 24: the target follows the Ethiopian index, not
      // the Gregorian 31.
      await tester.pumpWidget(host(DateTime(2026, 7, 31), config: ethiopian));
      await tester.pumpAndSettle();
      expect(offset(tester), closeTo(expectedOffset(24, 30), 0.01));
    });

    testWidgets('re-scrolls when the selected day changes', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 2)));
      await tester.pumpAndSettle();
      expect(offset(tester), 0);

      await tester.pumpWidget(host(DateTime(2026, 7, 25)));
      await tester.pumpAndSettle();
      expect(offset(tester), closeTo(expectedOffset(25, 31), 0.01));
    });

    testWidgets('animates rather than jumping', (tester) async {
      await tester.pumpWidget(host(DateTime(2026, 7, 25)));
      await tester.pump(); // runs the post-frame callback, starting the scroll
      await tester.pump(const Duration(milliseconds: 100));
      final partway = offset(tester);
      expect(partway, greaterThan(0));
      expect(partway, lessThan(expectedOffset(25, 31)));

      await tester.pumpAndSettle();
      expect(offset(tester), closeTo(expectedOffset(25, 31), 0.01));
    });
  });

  testWidgets('reports the tapped day', (tester) async {
    DateTime? tapped;
    await tester.pumpWidget(
      host(DateTime(2026, 7, 2), onDaySelected: (d) => tapped = d),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('4'));
    expect(tapped, DateTime(2026, 7, 4));
  });

  testWidgets('marks only the selected day', (tester) async {
    await tester.pumpWidget(host(DateTime(2026, 7, 3)));
    await tester.pumpAndSettle();

    final selected = tester
        .widgetList<DayButton>(find.byType(DayButton))
        .where((b) => b.isSelected)
        .map((b) => b.date);
    expect(selected, [DateTime(2026, 7, 3)]);
  });
}
