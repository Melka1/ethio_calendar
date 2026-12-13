/// A Flutter dual-calendar package: render dates and full calendar UIs in
/// either the Gregorian or the Ethiopian (Amete Mihret) calendar, localized
/// in English, Amharic, and Afaan Oromoo.
///
/// This imports everything. Each layer is also its own import, usable on its
/// own:
///
/// - `conversion.dart`: [EthiopianDate], [GeezNumerals] (pure Dart)
/// - `formatting.dart`: [AppDate], [EthioCalendarConfig], [CalendarL10n]
///   (pure Dart)
/// - `holidays.dart`: [HolidayCalendar], [EthiopianHolidays] (pure Dart)
/// - `widgets.dart`: [MonthCalendar], [WeekLongCalendar], [CalendarSelector]
library;

export 'formatting.dart';
export 'holidays.dart';
export 'widgets.dart';
