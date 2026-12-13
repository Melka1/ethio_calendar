import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ethiopian = EthioCalendarConfig(calendar: CalendarSystem.ethiopian);

  DateTime? changedTo;
  var labelTaps = 0;

  setUp(() {
    changedTo = null;
    labelTaps = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    DateTime date, [
    EthioCalendarConfig config = const EthioCalendarConfig(),
  ]) =>
      tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: EthioCalendarScope(
            config: config,
            child: Center(
              child: MonthSelector(
                date: date,
                onDateChanged: (d) => changedTo = d,
                onLabelTap: () => labelTaps++,
              ),
            ),
          ),
        ),
      ));

  IconButton arrow(WidgetTester tester, IconData icon) => tester.widget(
        find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton)),
      );

  bool enabled(WidgetTester tester, IconData icon) =>
      arrow(tester, icon).onPressed != null;

  group('Gregorian', () {
    testWidgets('shows the month and steps to the first of the next one',
        (tester) async {
      await pump(tester, DateTime(2026, 7, 13));
      expect(find.text('Jul'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_right));
      expect(changedTo, DateTime(2026, 8));

      await tester.tap(find.byIcon(Icons.arrow_left));
      expect(changedTo, DateTime(2026, 6));
    });

    testWidgets('disables the arrows at the year edges', (tester) async {
      await pump(tester, DateTime(2026, 1, 15));
      expect(enabled(tester, Icons.arrow_left), isFalse);
      expect(enabled(tester, Icons.arrow_right), isTrue);

      await pump(tester, DateTime(2026, 12, 15));
      expect(enabled(tester, Icons.arrow_left), isTrue);
      expect(enabled(tester, Icons.arrow_right), isFalse);
    });
  });

  group('Ethiopian', () {
    testWidgets('steps by Ethiopian months', (tester) async {
      // Hamle 6, 2018 → Nehase 1 and Sene 1.
      await pump(tester, DateTime(2026, 7, 13), ethiopian);
      expect(find.text(CalendarL10n.en.ethMonths[10]), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_right));
      expect(changedTo, EthiopianDate.toGregorian(2018, 12, 1));

      await tester.tap(find.byIcon(Icons.arrow_left));
      expect(changedTo, EthiopianDate.toGregorian(2018, 10, 1));
    });

    testWidgets('reaches Pagume as a 13th month, then stops', (tester) async {
      await pump(tester, EthiopianDate.toGregorian(2018, 12, 10), ethiopian);
      await tester.tap(find.byIcon(Icons.arrow_right));
      expect(changedTo, EthiopianDate.toGregorian(2018, 13, 1));

      await pump(tester, EthiopianDate.toGregorian(2018, 13, 3), ethiopian);
      expect(find.text(CalendarL10n.en.ethMonths[12]), findsOneWidget);
      expect(enabled(tester, Icons.arrow_right), isFalse);
      expect(enabled(tester, Icons.arrow_left), isTrue);
    });

    testWidgets('disables the back arrow in Meskerem', (tester) async {
      await pump(tester, EthiopianDate.toGregorian(2019, 1, 1), ethiopian);
      expect(enabled(tester, Icons.arrow_left), isFalse);
      expect(enabled(tester, Icons.arrow_right), isTrue);
    });
  });

  testWidgets('reports taps on the label', (tester) async {
    await pump(tester, DateTime(2026, 7, 13));
    await tester.tap(find.text('Jul'));
    expect(labelTaps, 1);
    expect(changedTo, isNull, reason: 'the label does not change the month');
  });
}
