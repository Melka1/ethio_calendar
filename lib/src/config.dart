import 'package:ethio_greg_dual_calendar/src/ethiopian_date.dart';
import 'package:ethio_greg_dual_calendar/src/geez_numerals.dart';
import 'package:ethio_greg_dual_calendar/src/l10n/calendar_l10n.dart';
import 'package:ethio_greg_dual_calendar/src/types.dart';

/// One immutable calendar + locale configuration, with all the formatting and
/// month-arithmetic methods that depend on it.
///
/// Most apps use a single global configuration through the `AppDate` facade
/// and never touch this class directly. Use it (with `EthioCalendarScope`)
/// when part of the widget tree needs a different calendar or language than
/// the rest — e.g. two month grids side by side in both systems.
class EthioCalendarConfig {
  /// Creates a configuration. Defaults to Gregorian in English.
  const EthioCalendarConfig({
    this.calendar = CalendarSystem.gregorian,
    this.l10n = CalendarL10n.en,
    this.geezDayNumbers = false,
  });

  /// The calendar system dates are rendered in.
  final CalendarSystem calendar;

  /// The month/weekday/relative-word strings.
  final CalendarL10n l10n;

  /// Whether [dayNumber] renders day-of-month in Ge'ez numerals (፩, ፲, ፴ …)
  /// instead of Arabic digits. Only sensible with Ethiopic-script locales.
  final bool geezDayNumbers;

  /// A copy with the given fields replaced.
  EthioCalendarConfig copyWith({
    CalendarSystem? calendar,
    CalendarL10n? l10n,
    bool? geezDayNumbers,
  }) {
    return EthioCalendarConfig(
      calendar: calendar ?? this.calendar,
      l10n: l10n ?? this.l10n,
      geezDayNumbers: geezDayNumbers ?? this.geezDayNumbers,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EthioCalendarConfig &&
      other.calendar == calendar &&
      other.l10n == l10n &&
      other.geezDayNumbers == geezDayNumbers;

  @override
  int get hashCode => Object.hash(calendar, l10n, geezDayNumbers);

  bool get _ethiopian => calendar == CalendarSystem.ethiopian;

  /// Long weekday name for [date], e.g. "Monday" / "ሰኞ". The weekday is the
  /// same physical day in both calendars.
  String weekdayLong(DateTime date) => l10n.weekdaysLong[date.weekday - 1];

  /// Short weekday name for [date], e.g. "Mon".
  String weekdayShort(DateTime date) => l10n.weekdaysShort[date.weekday - 1];

  String _monthShort(DateTime date) => _ethiopian
      ? l10n.ethMonths[EthiopianDate.fromGregorian(date).month - 1]
      : l10n.monthsShort[date.month - 1];

  String _monthLong(DateTime date) => _ethiopian
      ? l10n.ethMonths[EthiopianDate.fromGregorian(date).month - 1]
      : l10n.monthsLong[date.month - 1];

  int _dayOfMonth(DateTime date) =>
      _ethiopian ? EthiopianDate.fromGregorian(date).day : date.day;

  int _year(DateTime date) =>
      _ethiopian ? EthiopianDate.fromGregorian(date).year : date.year;

  /// Weekday + short month + day, no year. e.g. "Friday, Aug 9".
  String weekdayMonthDay(DateTime date) =>
      '${weekdayLong(date)}, ${_monthShort(date)} ${_dayOfMonth(date)}';

  /// Short month, day, year. e.g. "Aug 9, 2024" / "ነሐሴ 3, 2016".
  String mediumDate(DateTime date) =>
      '${_monthShort(date)} ${_dayOfMonth(date)}, ${_year(date)}';

  /// Long month name only, no day/year. e.g. "August" / "ነሐሴ".
  String monthName(DateTime date) => _monthLong(date);

  /// Short month name only, no day/year. e.g. "Aug" / "ነሐሴ".
  String monthShortName(DateTime date) => _monthShort(date);

  /// Day of month in the active calendar. e.g. 9 (Gregorian) / 3 (Ethiopian).
  int dayOfMonth(DateTime date) => _dayOfMonth(date);

  /// Day of month as the string widgets display: Arabic digits, or Ge'ez
  /// numerals when [geezDayNumbers] is set. e.g. "9" / "፱".
  String dayNumber(DateTime date) {
    final day = _dayOfMonth(date);
    return geezDayNumbers ? GeezNumerals.format(day) : day.toString();
  }

  /// Short month + day, no year. e.g. "Aug 9" / "ነሐሴ 3".
  String monthShortDay(DateTime date) =>
      '${_monthShort(date)} ${_dayOfMonth(date)}';

  /// Long month and day, no year. e.g. "August 9" / "ነሐሴ 3".
  String monthDay(DateTime date) =>
      '${_monthLong(date)} ${_dayOfMonth(date)}';

  /// Long month and year. e.g. "August 2024" / "ነሐሴ 2016".
  String monthYear(DateTime date) => '${_monthLong(date)} ${_year(date)}';

  /// Day, long month, year. e.g. "9 August 2024".
  String dayMonthYear(DateTime date) =>
      '${_dayOfMonth(date)} ${_monthLong(date)} ${_year(date)}';

  /// The days of the month (in the active calendar) that contains [date],
  /// returned as Gregorian DateTimes — e.g. the 30 days of an Ethiopian month,
  /// or Pagumē's 5–6 days, or the 28–31 days of a Gregorian month.
  List<DateTime> monthDays(DateTime date) {
    if (_ethiopian) {
      final e = EthiopianDate.fromGregorian(date);
      final first = EthiopianDate.toGregorian(e.year, e.month, 1);
      final count = e.month == 13 ? (e.isLeapYear ? 6 : 5) : 30;
      return List<DateTime>.generate(
        count,
        (i) => first.add(Duration(days: i)),
      );
    }
    final first = DateTime(date.year, date.month);
    final count = DateTime(date.year, date.month + 1, 0).day;
    return List<DateTime>.generate(count, (i) => first.add(Duration(days: i)));
  }

  /// First day of the month [offset] months from [date] in the active calendar,
  /// crossing year boundaries — Ethiopian years have 13 months, Gregorian 12.
  ///
  /// Unlike [previousMonthStart] / [nextMonthStart], which stop at the year
  /// edge, this keeps stepping (Pagumē → Meskerem of the next year).
  DateTime monthStart(DateTime date, [int offset = 0]) {
    if (_ethiopian) {
      final e = EthiopianDate.fromGregorian(date);
      final months = e.year * 13 + (e.month - 1) + offset;
      return EthiopianDate.toGregorian(months ~/ 13, months % 13 + 1, 1);
    }
    final months = date.year * 12 + (date.month - 1) + offset;
    return DateTime(months ~/ 12, months % 12 + 1);
  }

  /// Whether [a] and [b] fall in the same month of the active calendar.
  bool isSameMonth(DateTime a, DateTime b) =>
      monthStart(a).isAtSameMomentAs(monthStart(b));

  /// First day of the previous month in the active calendar, or null if [date]
  /// is already in the first month of its (calendar) year — so "◀" steps by
  /// Ethiopian months when the Ethiopian calendar is active.
  DateTime? previousMonthStart(DateTime date) {
    if (_ethiopian) {
      final e = EthiopianDate.fromGregorian(date);
      if (e.month <= 1) return null;
      return EthiopianDate.toGregorian(e.year, e.month - 1, 1);
    }
    if (date.month <= 1) return null;
    return DateTime(date.year, date.month - 1);
  }

  /// First day of the next month in the active calendar, or null if [date] is
  /// already in the last month of its (calendar) year (December / Pagumē).
  DateTime? nextMonthStart(DateTime date) {
    if (_ethiopian) {
      final e = EthiopianDate.fromGregorian(date);
      if (e.month >= 13) return null;
      return EthiopianDate.toGregorian(e.year, e.month + 1, 1);
    }
    if (date.month >= 12) return null;
    return DateTime(date.year, date.month + 1);
  }

  /// "Today" / "Yesterday" / "Tomorrow" when applicable, otherwise
  /// [weekdayMonthDay]. Compares calendar days in local time.
  String relativeOrWeekdayMonthDay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return l10n.today;
    if (diff == -1) return l10n.yesterday;
    if (diff == 1) return l10n.tomorrow;
    return weekdayMonthDay(date);
  }
}
