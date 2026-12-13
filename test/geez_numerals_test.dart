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

  group('GeezNumerals.parse', () {
    test('inverts format for every value up to 20,000', () {
      for (var n = 1; n <= 20000; n++) {
        expect(GeezNumerals.parse(GeezNumerals.format(n)), n);
      }
    });

    test('inverts format across the full range', () {
      for (final n in [
        99999,
        100000,
        1010000,
        1234567,
        10000000,
        99999999,
      ]) {
        expect(GeezNumerals.parse(GeezNumerals.format(n)), n, reason: '$n');
      }
    });

    test('reads the examples from the docs', () {
      expect(GeezNumerals.parse('፭'), 5);
      expect(GeezNumerals.parse('፲፭'), 15);
      expect(GeezNumerals.parse('፴'), 30);
      expect(GeezNumerals.parse('፳፻፲፮'), 2016);
      expect(GeezNumerals.parse('፪፼፳፭'), 20025);
    });

    test('tolerates an explicit leading one before ፻ or ፼', () {
      expect(GeezNumerals.parse('፩፻'), 100);
      expect(GeezNumerals.parse('፩፻፩'), 101);
      expect(GeezNumerals.parse('፩፼'), 10000);
      expect(GeezNumerals.parse('፼፩፻'), 10100);
    });

    test('rejects glyph orders format never produces', () {
      for (final bad in [
        '፭፲', // ones before tens
        '፲፲', // two tens
        '፭፭', // two ones
        '፻፻', // two hundreds markers
        '፼፼', // two ten-thousands markers
        '፲፻፳፻', // hundreds marker twice in a group
        '፩፩፻', // stray one
      ]) {
        expect(() => GeezNumerals.parse(bad), throwsFormatException,
            reason: bad);
        expect(GeezNumerals.tryParse(bad), isNull, reason: bad);
      }
    });

    test('rejects anything that is not a Ge\'ez numeral', () {
      for (final bad in ['', '12', '፭ ', 'ሀ', '፲a', '፲፭.']) {
        expect(() => GeezNumerals.parse(bad), throwsFormatException,
            reason: '"$bad"');
        expect(GeezNumerals.tryParse(bad), isNull, reason: '"$bad"');
      }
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
