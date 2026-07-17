import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-07-13 → Hamle 6, 2018 in the Ethiopian calendar.
  final focused = DateTime(2026, 7, 13);

  Widget calendar() {
    return MonthCalendar(
      focusedDate: focused,
      selectedDate: focused,
      onDaySelected: (_) {},
      onFocusedDateChanged: (_) {},
      firstDate: DateTime(2024),
      lastDate: DateTime(2027, 12, 31),
    );
  }

  tearDown(() => AppDate.config = const EthioCalendarConfig());

  testWidgets('scopes render both calendar systems side by side',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Expanded(
                child: EthioCalendarScope(
                  config: const EthioCalendarConfig(),
                  child: calendar(),
                ),
              ),
              Expanded(
                child: EthioCalendarScope(
                  config: const EthioCalendarConfig(
                    calendar: CalendarSystem.ethiopian,
                    l10n: CalendarL10n.am,
                  ),
                  child: calendar(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Both grids exist in one tree, each in its own calendar and language.
    expect(find.text('July 2026'), findsOneWidget);
    expect(find.text('ሐምሌ 2018'), findsOneWidget);
    // 31 exists only in the Gregorian grid; each grid numbers its own days.
    // 30 shows twice per grid — the month's own 30th plus a disabled outside
    // 30th from the neighbouring month — so four across both grids.
    expect(find.text('31'), findsOneWidget);
    expect(find.text('30'), findsNWidgets(4));
  });

  testWidgets('widgets fall back to the global AppDate config without a scope',
      (tester) async {
    AppDate.config = const EthioCalendarConfig(
      calendar: CalendarSystem.ethiopian,
      geezDayNumbers: true,
    );
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: calendar())));
    await tester.pumpAndSettle();

    expect(find.text('Hamle 2018'), findsOneWidget);
    // Day numbers render in Ge'ez numerals: ፴ = 30. Hamle 30 plus the disabled
    // leading Sene 30.
    expect(find.text('፴'), findsNWidgets(2));
    expect(find.text('30'), findsNothing);
  });
}
