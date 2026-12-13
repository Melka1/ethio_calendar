import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-07-13 is a Monday, and Hamle 6, 2018 in the Ethiopian calendar.
  // Far enough from any plausible test-run date not to read as "Today".
  final monday = DateTime(2026, 7, 13);

  Widget host(Widget child, [EthioCalendarConfig? config]) => MaterialApp(
        home: Scaffold(
          body: EthioCalendarScope(
            config: config ?? const EthioCalendarConfig(),
            child: Center(child: child),
          ),
        ),
      );

  Widget button(DateTime date, {bool selected = false, VoidCallback? onTap}) =>
      DayButton(date: date, isSelected: selected, onTap: onTap ?? () {});

  testWidgets('shows the weekday initial and the Gregorian day number',
      (tester) async {
    await tester.pumpWidget(host(button(monday)));
    expect(find.text('M'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
  });

  testWidgets('follows the active calendar and language', (tester) async {
    await tester.pumpWidget(host(
      button(monday),
      const EthioCalendarConfig(
        calendar: CalendarSystem.ethiopian,
        l10n: CalendarL10n.am,
      ),
    ));
    expect(find.text('6'), findsOneWidget, reason: 'Hamle 6');
    expect(
      find.text(CalendarL10n.am.weekdaysShort[0].substring(0, 1)),
      findsOneWidget,
    );
  });

  testWidgets('renders Ge\'ez numerals when configured', (tester) async {
    await tester.pumpWidget(host(
      button(monday),
      const EthioCalendarConfig(
        calendar: CalendarSystem.ethiopian,
        l10n: CalendarL10n.am,
        geezDayNumbers: true,
      ),
    ));
    expect(find.text('፮'), findsOneWidget);
  });

  testWidgets('labels today with the localized word instead of the initial',
      (tester) async {
    await tester.pumpWidget(host(
      button(DateTime.now()),
      const EthioCalendarConfig(l10n: CalendarL10n.om),
    ));
    expect(find.text(CalendarL10n.om.today), findsOneWidget);
  });

  testWidgets('reports taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(button(monday, onTap: () => taps++)));
    await tester.tap(find.text('13'));
    expect(taps, 1);
  });

  testWidgets('fills the circle only when selected', (tester) async {
    Color? fill() {
      final ink = tester.widget<Ink>(find.byType(Ink));
      return (ink.decoration! as BoxDecoration).color;
    }

    await tester.pumpWidget(host(button(monday)));
    expect(fill(), Colors.transparent);

    await tester.pumpWidget(host(button(monday, selected: true)));
    final theme = Theme.of(tester.element(find.byType(DayButton)));
    expect(fill(), theme.colorScheme.primaryContainer);
  });
}
