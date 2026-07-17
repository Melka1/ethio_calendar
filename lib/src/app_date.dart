import 'package:ethio_greg_dual_calendar/src/config.dart';
import 'package:ethio_greg_dual_calendar/src/l10n/calendar_l10n.dart';
import 'package:ethio_greg_dual_calendar/src/types.dart';

/// Locale- and calendar-aware date formatting — the global entry point.
///
/// Month and weekday names come from the active [l10n] strings, and the
/// day/month/year are taken from the active [calendar] system — Gregorian or
/// Ethiopian — so callers never branch on either. All methods delegate to the
/// global [config]; use `EthioCalendarScope` to override it for a subtree.
///
/// `DateTime` (Gregorian) stays the single storage and transport type
/// everywhere; the Ethiopian calendar exists only at this formatting/layout
/// layer. Keep [calendar] and [l10n] in sync with the host app's settings and
/// rebuild the widget tree when they change (e.g. via the state management
/// wrapping `MaterialApp`), and every rendered date re-resolves automatically.
class AppDate {
  const AppDate._();

  /// The global configuration. Assign a new [EthioCalendarConfig] (or use the
  /// [calendar] / [l10n] setters) when the user's settings change.
  static EthioCalendarConfig config = const EthioCalendarConfig();

  /// Active calendar system. Defaults to Gregorian.
  static CalendarSystem get calendar => config.calendar;
  static set calendar(CalendarSystem value) =>
      config = config.copyWith(calendar: value);

  /// Active calendar strings. Defaults to English; see
  /// [CalendarL10n.forLocale] for the built-in locales.
  static CalendarL10n get l10n => config.l10n;
  static set l10n(CalendarL10n value) => config = config.copyWith(l10n: value);

  /// Long weekday name for [date], e.g. "Monday" / "ሰኞ". The weekday is the
  /// same physical day in both calendars.
  static String weekdayLong(DateTime date) => config.weekdayLong(date);

  /// Short weekday name for [date], e.g. "Mon".
  static String weekdayShort(DateTime date) => config.weekdayShort(date);

  /// Weekday + short month + day, no year. e.g. "Friday, Aug 9".
  static String weekdayMonthDay(DateTime date) =>
      config.weekdayMonthDay(date);

  /// Short month, day, year. e.g. "Aug 9, 2024" / "ነሐሴ 3, 2016".
  static String mediumDate(DateTime date) => config.mediumDate(date);

  /// Long month name only, no day/year. e.g. "August" / "ነሐሴ".
  static String monthName(DateTime date) => config.monthName(date);

  /// Short month name only, no day/year. e.g. "Aug" / "ነሐሴ".
  static String monthShortName(DateTime date) => config.monthShortName(date);

  /// Day of month in the active calendar. e.g. 9 (Gregorian) / 3 (Ethiopian).
  static int dayOfMonth(DateTime date) => config.dayOfMonth(date);

  /// Short month + day, no year. e.g. "Aug 9" / "ነሐሴ 3".
  static String monthShortDay(DateTime date) => config.monthShortDay(date);

  /// Long month and day, no year. e.g. "August 9" / "ነሐሴ 3".
  static String monthDay(DateTime date) => config.monthDay(date);

  /// Long month and year. e.g. "August 2024" / "ነሐሴ 2016".
  static String monthYear(DateTime date) => config.monthYear(date);

  /// Day, long month, year. e.g. "9 August 2024".
  static String dayMonthYear(DateTime date) => config.dayMonthYear(date);

  /// The days of the month (in the active calendar) that contains [date],
  /// returned as Gregorian DateTimes — e.g. the 30 days of an Ethiopian month,
  /// or Pagumē's 5–6 days, or the 28–31 days of a Gregorian month.
  static List<DateTime> monthDays(DateTime date) => config.monthDays(date);

  /// First day of the month [offset] months from [date] in the active calendar,
  /// crossing year boundaries — Ethiopian years have 13 months, Gregorian 12.
  ///
  /// Unlike [previousMonthStart] / [nextMonthStart], which stop at the year
  /// edge, this keeps stepping (Pagumē → Meskerem of the next year).
  static DateTime monthStart(DateTime date, [int offset = 0]) =>
      config.monthStart(date, offset);

  /// Whether [a] and [b] fall in the same month of the active calendar.
  static bool isSameMonth(DateTime a, DateTime b) => config.isSameMonth(a, b);

  /// First day of the previous month in the active calendar, or null if [date]
  /// is already in the first month of its (calendar) year — so "◀" steps by
  /// Ethiopian months when the Ethiopian calendar is active.
  static DateTime? previousMonthStart(DateTime date) =>
      config.previousMonthStart(date);

  /// First day of the next month in the active calendar, or null if [date] is
  /// already in the last month of its (calendar) year (December / Pagumē).
  static DateTime? nextMonthStart(DateTime date) =>
      config.nextMonthStart(date);

  /// "Today" / "Yesterday" / "Tomorrow" when applicable, otherwise
  /// [weekdayMonthDay]. Compares calendar days in local time.
  static String relativeOrWeekdayMonthDay(DateTime date) =>
      config.relativeOrWeekdayMonthDay(date);
}
