/// A Flutter dual-calendar package: render dates and full calendar UIs in
/// either the Gregorian or the Ethiopian (Amete Mihret) calendar, localized
/// in English, Amharic, and Afaan Oromoo.
///
/// Layering: conversion math ([EthiopianDate]) → formatting API ([AppDate]) →
/// widgets ([MonthCalendar], [WeekLongCalendar], [CalendarSelector]) — each
/// layer usable on its own.
library;

export 'src/app_date.dart';
export 'src/config.dart';
export 'src/customization/calendar_builders.dart';
export 'src/customization/calendar_style.dart';
export 'src/customization/days_of_week_style.dart';
export 'src/customization/header_style.dart';
export 'src/customization/shared.dart';
export 'src/ethiopian_date.dart';
export 'src/geez_numerals.dart';
export 'src/holidays/bahire_hasab.dart';
export 'src/holidays/ethiopian_holidays.dart';
export 'src/holidays/ethiopian_islamic_dates.dart';
export 'src/holidays/hijri_date.dart';
export 'src/holidays/holiday.dart';
export 'src/holidays/holiday_calendar.dart';
export 'src/holidays/holiday_rule.dart';
export 'src/holidays/shared_observances.dart';
export 'src/l10n/calendar_l10n.dart';
export 'src/scope.dart';
export 'src/types.dart';
export 'src/widgets/calendar_selector.dart';
export 'src/widgets/day_button.dart';
export 'src/widgets/month_calendar.dart';
export 'src/widgets/month_selector.dart';
export 'src/widgets/week_long_calendar.dart';
