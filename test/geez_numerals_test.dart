import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeezNumerals.format', () {
    test('single digits', () {
      expect(GeezNumerals.format(1), '፩');
      expect(GeezNumerals.format(5), '፭');
      expect(GeezNumerals.format(9), '፱');
    });

    test('tens and composites — the full day-number range', () {
      expect(GeezNumerals.format(10), '፲');
      expect(GeezNumerals.format(15), '፲፭');
      expect(GeezNumerals.format(21), '፳፩');
      expect(GeezNumerals.format(30), '፴');
    });

    test('hundreds omit a leading one before ፻', () {
      expect(GeezNumerals.format(100), '፻');
      expect(GeezNumerals.format(101), '፻፩');
      expect(GeezNumerals.format(2016), '፳፻፲፮');
      expect(GeezNumerals.format(2018), '፳፻፲፰');
    });

    test('ten-thousands use ፼', () {
      expect(GeezNumerals.format(10000), '፼');
      expect(GeezNumerals.format(20025), '፪፼፳፭');
    });

    test('rejects zero and negatives — Ge\'ez has no zero', () {
      expect(() => GeezNumerals.format(0), throwsArgumentError);
      expect(() => GeezNumerals.format(-3), throwsArgumentError);
    });
  });

  group('geezDayNumbers config option', () {
    test('dayNumber switches to Ge\'ez numerals', () {
      const cal = EthioCalendarConfig(
        calendar: CalendarSystem.ethiopian,
        l10n: CalendarL10n.am,
        geezDayNumbers: true,
      );
      // 2024-08-09 is Nehase 3, 2016.
      expect(cal.dayNumber(DateTime(2024, 8, 9)), '፫');
      expect(
        const EthioCalendarConfig().dayNumber(DateTime(2024, 8, 9)),
        '9',
      );
    });
  });
}
