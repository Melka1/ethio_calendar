import 'package:ethio_greg_dual_calendar/src/julian_day.dart';

/// Gregorian ↔ Hijri conversion using the tabular ("Kuwaiti", civil) calendar.
///
/// The tabular calendar is pure arithmetic: twelve months alternating 30 and
/// 29 days, with a 30-year cycle whose leap years (positions 2, 5, 7, 10, 13,
/// 16, 18, 21, 24, 26, 29) give Dhu al-Hijjah a 30th day. It is deterministic
/// and invertible.
///
/// **It is not authoritative for religious observance.** The Islamic calendar
/// in practice is set by crescent sighting, announced locally a day or two
/// ahead — in Ethiopia by the Islamic Affairs Supreme Council. Measured
/// against 20 confirmed Ethiopian dates over 2020–2026, this arithmetic is
/// exactly right half the time and **one day late** the other half; it is
/// never early and never off by more than a day. So a computed date should be
/// presented as provisional, and a confirmed date always wins. See
/// `EthiopianIslamicDates` for the observed table.
class HijriDate {
  /// Creates a Hijri date from its components.
  const HijriDate(this.year, this.month, this.day);

  /// Converts a Gregorian [date] (only the calendar day is used).
  factory HijriDate.fromGregorian(DateTime date) =>
      HijriDate._fromJdn(gregorianToJdn(date.year, date.month, date.day));

  factory HijriDate._fromJdn(int jdn) {
    var l = jdn - _epoch + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final month = (24 * l) ~/ 709;
    return HijriDate(30 * n + j - 30, month, l - (709 * month) ~/ 24);
  }

  /// Hijri year (AH).
  final int year;

  /// Month index, 1–12 (1 = Muharram, 9 = Ramadan, 10 = Shawwal,
  /// 12 = Dhu al-Hijjah).
  final int month;

  /// Day of the month.
  final int day;

  /// The *civil* epoch: 1 Muharram 1 AH = JDN 1948440 = 19 July 622 Gregorian.
  ///
  /// The astronomical epoch is one lower, and swapping them shifts every date
  /// by a day — a quiet, systematic off-by-one that is easy to miss.
  static const int _epoch = 1948440;

  /// Whether [year] is a leap year in the 30-year tabular cycle.
  static bool isLeapYear(int year) => const {
        2,
        5,
        7,
        10,
        13,
        16,
        18,
        21,
        24,
        26,
        29
      }.contains(((year % 30) + 30) % 30);

  /// Converts a Hijri date to the Gregorian [DateTime] (at midnight).
  static DateTime toGregorian(int year, int month, int day) =>
      jdnToGregorian(_toJdn(year, month, day));

  static int _toJdn(int year, int month, int day) =>
      day +
      // Integer form of ceil(29.5 * (month - 1)); avoids float drift.
      ((59 * (month - 1) + 1) ~/ 2) +
      (year - 1) * 354 +
      ((3 + 11 * year) ~/ 30) +
      _epoch -
      1;

  @override
  String toString() => '$year-$month-$day AH';
}
