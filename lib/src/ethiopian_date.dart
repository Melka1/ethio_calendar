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
///
/// Instances are value objects: equal when year, month and day are equal,
/// ordered chronologically, and printed as `yyyy-MM-dd` — the form [parse]
/// reads back.
class EthiopianDate implements Comparable<EthiopianDate> {
  /// Creates an Ethiopian date from its components.
  ///
  /// The components are not validated; use [tryParse] or [fromGregorian] when
  /// the input is not already known to be a real date.
  const EthiopianDate(this.year, this.month, this.day);

  /// Converts a Gregorian [date] (only the calendar day is used, time ignored).
  factory EthiopianDate.fromGregorian(DateTime date) =>
      EthiopianDate._fromJdn(gregorianToJdn(date.year, date.month, date.day));

  factory EthiopianDate._fromJdn(int jdn) {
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

  /// Day of the week, numbered as [DateTime.weekday]: 1 = Monday … 7 = Sunday.
  ///
  /// A day falls on the same weekday in both calendars, so this always agrees
  /// with `toDateTime().weekday`.
  int get weekday => _jdn % 7 + 1;

  /// Day of the Ethiopian year, 1–365 (366 in a leap year): Meskerem 1 is 1,
  /// Pagumē 5 is 365.
  int get dayOfYear => 30 * (month - 1) + day;

  /// The same day as a Gregorian [DateTime], at local midnight.
  DateTime toDateTime() => toGregorian(year, month, day);

  /// The date [days] days later; negative [days] go back.
  ///
  /// Counts whole days across month, Pagumē and year boundaries, so
  /// `EthiopianDate(2017, 13, 5).add(1)` is Meskerem 1, 2018.
  EthiopianDate add(int days) => EthiopianDate._fromJdn(_jdn + days);

  /// The date [days] days earlier; the inverse of [add].
  EthiopianDate subtract(int days) => add(-days);

  /// Whether this date falls before [other].
  bool isBefore(EthiopianDate other) => compareTo(other) < 0;

  /// Whether this date falls after [other].
  bool isAfter(EthiopianDate other) => compareTo(other) > 0;

  int get _jdn => _epoch + 365 * year + (year ~/ 4) + dayOfYear - 1;

  /// Parses `yyyy-MM-dd` — the form [toString] produces — into a date,
  /// throwing a [FormatException] if [source] is malformed or names a day
  /// that does not exist (month 14, Tir 31, Pagumē 6 in a common year).
  ///
  /// Month and day may have one or two digits; the year has four.
  static EthiopianDate parse(String source) {
    final match = _pattern.firstMatch(source);
    if (match == null) {
      throw FormatException('Expected an Ethiopian date as yyyy-MM-dd', source);
    }
    final date = EthiopianDate(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (!date._isValid) {
      throw FormatException('No such Ethiopian date', source);
    }
    return date;
  }

  /// Like [parse], but returns null instead of throwing.
  static EthiopianDate? tryParse(String source) {
    try {
      return parse(source);
    } on FormatException {
      return null;
    }
  }

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');

  bool get _isValid =>
      month >= 1 &&
      month <= 13 &&
      day >= 1 &&
      day <= (month == 13 ? (isLeapYear ? 6 : 5) : 30);

  @override
  int compareTo(EthiopianDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is EthiopianDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  /// `yyyy-MM-dd`, e.g. `2018-11-05` for Hamle 5, 2018.
  @override
  String toString() => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// Converts an Ethiopian date `(year, month 1–13, day)` back to a Gregorian
  /// [DateTime] (at midnight). Inverse of [EthiopianDate.fromGregorian];
  /// round-trips with zero error across 1900–2100.
  static DateTime toGregorian(int year, int month, int day) {
    final n = 30 * (month - 1) + (day - 1);
    return jdnToGregorian(_epoch + 365 * year + (year ~/ 4) + n);
  }
}
