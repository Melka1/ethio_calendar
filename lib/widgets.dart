/// The calendar widgets ([MonthCalendar], [WeekLongCalendar], [DayButton],
/// [MonthSelector], [CalendarSelector]), their styling and builders, and
/// [EthioCalendarScope], plus everything in `formatting.dart`.
///
/// Needs Flutter. Holidays are separate: import `holidays.dart` as well to
/// build the [HolidayCalendar] that `MonthCalendar.holidays` takes.
library;

export 'formatting.dart';
export 'src/customization/calendar_builders.dart';
export 'src/customization/calendar_style.dart';
export 'src/customization/days_of_week_style.dart';
export 'src/customization/header_style.dart';
export 'src/customization/shared.dart';
export 'src/scope.dart';
export 'src/widgets/calendar_selector.dart';
export 'src/widgets/day_button.dart';
export 'src/widgets/month_calendar.dart';
export 'src/widgets/month_selector.dart';
export 'src/widgets/week_long_calendar.dart';
