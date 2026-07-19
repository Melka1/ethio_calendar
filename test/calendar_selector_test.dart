import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(CalendarL10n l10n) {
    return MaterialApp(
      home: EthioCalendarScope(
        config: EthioCalendarConfig(l10n: l10n),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CalendarSelector(
              value: CalendarSystem.gregorian,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  // The label used to take its natural width while the dropdown sized itself
  // to its widest option, so a locale with long strings overflowed the row —
  // Afaan Oromoo ("Kaalandarii" / "Giriigooriyaan") by 74px on a phone.
  for (final entry in CalendarL10n.builtIn.entries) {
    testWidgets('fits a phone-width screen in ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrap(entry.value));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('reports the newly chosen calendar system', (tester) async {
    CalendarSystem? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarSelector(
            value: CalendarSystem.gregorian,
            onChanged: (system) => chosen = system,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButton<CalendarSystem>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(CalendarL10n.en.calendarEthiopian).last);
    await tester.pumpAndSettle();

    expect(chosen, CalendarSystem.ethiopian);
  });
}
