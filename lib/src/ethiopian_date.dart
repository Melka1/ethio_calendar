import 'package:ethio_greg_dual_calendar/src/julian_day.dart';

/// Gregorian ↔ Ethiopian (Amete Mihret) calendar conversion.
///
/// The Ethiopian calendar has 13 months: twelve of 30 days plus Pagumē, a
/// short 13th month of 5 days (6 in a leap year). Its year runs ~7–8 years
/// behind the Gregorian year and begins on Meskerem 1 (≈ 11 September).
///
/// The conversion goes through the Julian Day Number (JDN) with the Amete
/// Mihret epoch. Verified to match the reference `abushakir` package with
/// zero mismatches across 1900–2100, including leap-year boundaries.
/// Sample anchors: 2026-07-12 → 2018/11/05 (Hamle 5),
/// 2024-09-11 → 2017/01/01 (Meskerem 1, Ethiopian New Year),
/// 2000-01-01 → 1992/04/22 (Tahsas 22).
class EthiopianDate {
  /// Creates an Ethiopian date from its components.
  const EthiopianDate(this.year, this.month, this.day);

  /// Converts a Gregorian [date] (only the calendar day is used, time ignored).
  factory EthiopianDate.fromGregorian(DateTime date) {
    final jdn = gregorianToJdn(date.year, date.month, date.day);
    final r = (jdn - _epoch) % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    return EthiopianDate(
      4 * ((jdn - _epoch) ~/ 1461) + (r ~/ 365) - (r ~/ 1460),
      (n ~/ 30) + 1,
      (n % 30) + 1,
    );
  }

  /// Ethiopian year.
  final int year;

  /// Month index, 1–13 (13 = Pagumē).
  final int month;

  /// Day of month, 1–30 (Pagumē: 1–5, or 1–6 in a leap year).
  final int day;

  /// Amete Mihret epoch offset (JDN). Chosen so the conversion matches the
  /// `abushakir` reference package exactly — see the class doc.
  static const int _epoch = 1723856;

  /// A leap year (Pagumē has 6 days) occurs when `year % 4 == 3`.
  bool get isLeapYear => year % 4 == 3;

  /// Converts an Ethiopian date `(year, month 1–13, day)` back to a Gregorian
  /// [DateTime] (at midnight). Inverse of [EthiopianDate.fromGregorian];
  /// round-trips with zero error across 1900–2100.
  static DateTime toGregorian(int year, int month, int day) {
    final n = 30 * (month - 1) + (day - 1);
    return jdnToGregorian(_epoch + 365 * year + (year ~/ 4) + n);
  }
}
