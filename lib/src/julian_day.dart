/// Gregorian ↔ Julian Day Number conversion.
///
/// Internal plumbing shared by the calendar converters: the Ethiopian and
/// Hijri calendars both reach Gregorian through the JDN, so the arithmetic
/// lives in one place rather than being restated per calendar.
library;

/// The Julian Day Number for a Gregorian date.
int gregorianToJdn(int year, int month, int day) {
  final a = (14 - month) ~/ 12;
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day +
      ((153 * m + 2) ~/ 5) +
      365 * y +
      (y ~/ 4) -
      (y ~/ 100) +
      (y ~/ 400) -
      32045;
}

/// The Gregorian date (at midnight) for a Julian Day Number.
DateTime jdnToGregorian(int jdn) {
  final a = jdn + 32044;
  final b = (4 * a + 3) ~/ 146097;
  final c = a - (146097 * b) ~/ 4;
  final d = (4 * c + 3) ~/ 1461;
  final e = c - (1461 * d) ~/ 4;
  final m = (5 * e + 2) ~/ 153;
  return DateTime(
    100 * b + d - 4800 + (m ~/ 10),
    m + 3 - 12 * (m ~/ 10),
    e - (153 * m + 2) ~/ 5 + 1,
  );
}
