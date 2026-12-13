import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarSystem string form', () {
    test('round-trips every value', () {
      // The string form is what hosts persist; it must survive a round trip.
      for (final system in CalendarSystem.values) {
        expect(CalendarSystem.fromString(system.toString()), system);
      }
    });

    test('uses stable lowercase names, not the enum prefix', () {
      expect(CalendarSystem.gregorian.toString(), 'gregorian');
      expect(CalendarSystem.ethiopian.toString(), 'ethiopian');
    });

    test('rejects anything else with an ArgumentError', () {
      for (final bad in [
        '',
        'Ethiopian',
        'CalendarSystem.ethiopian',
        'julian'
      ]) {
        expect(
          () => CalendarSystem.fromString(bad),
          throwsA(isA<ArgumentError>()),
          reason: '"$bad" should not parse',
        );
      }
    });
  });
}
