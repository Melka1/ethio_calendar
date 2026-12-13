/// Holidays: the rule engine ([HolidayRule], [HolidayCalendar]), Ethiopia's
/// dataset ([EthiopianHolidays], [SharedObservances]), and the calendars it
/// is computed with ([BahireHasab], [HijriDate], [EthiopianIslamicDates]).
///
/// Pure Dart; nothing here imports Flutter. To show holidays in a grid, pass a
/// [HolidayCalendar] to `MonthCalendar` from `widgets.dart`.
library;

export 'src/holidays/bahire_hasab.dart';
export 'src/holidays/ethiopian_holidays.dart';
export 'src/holidays/ethiopian_islamic_dates.dart';
export 'src/holidays/hijri_date.dart';
export 'src/holidays/holiday.dart';
export 'src/holidays/holiday_calendar.dart';
export 'src/holidays/holiday_rule.dart';
export 'src/holidays/shared_observances.dart';
