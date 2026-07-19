import 'package:ethio_greg_dual_calendar/src/holidays/holiday.dart';
import 'package:flutter/widgets.dart';

/// Signature for a builder producing a widget for [day], with the currently
/// focused day for context. Return null to fall back to the next builder in
/// priority order, and finally to the default cell.
typedef FocusedDayBuilder = Widget? Function(
  BuildContext context,
  DateTime day,
  DateTime focusedDay,
);

/// Signature for a builder producing a day cell that carries [holidays].
///
/// Unlike a bare predicate, this hands over the holidays themselves, so a cell
/// can render their names without a second lookup. Return null to fall through
/// to the default cell.
typedef HolidayDayBuilder = Widget? Function(
  BuildContext context,
  DateTime day,
  DateTime focusedDay,
  List<Holiday> holidays,
);

/// Signature for a builder producing the event-marker area under [day], given
/// the (uncapped) event [count] for it. Return null for the default dots.
typedef MarkerCountBuilder = Widget? Function(
  BuildContext context,
  DateTime day,
  int count,
);

/// Signature for a builder producing a day-of-week label. [weekday] follows
/// [DateTime.weekday]: Monday = 1 … Sunday = 7. Return null for the default
/// localized label.
typedef WeekdayBuilder = Widget? Function(BuildContext context, int weekday);

/// Signature for a builder replacing the header title for the page holding
/// [focusedDay]. Return null for the default month-and-year text.
typedef HeaderTitleBuilder = Widget? Function(
  BuildContext context,
  DateTime focusedDay,
);

/// Days of the week the calendar grid can start with.
enum StartingDayOfWeek {
  /// Monday-first columns.
  monday,

  /// Tuesday-first columns.
  tuesday,

  /// Wednesday-first columns.
  wednesday,

  /// Thursday-first columns.
  thursday,

  /// Friday-first columns.
  friday,

  /// Saturday-first columns.
  saturday,

  /// Sunday-first columns.
  sunday;

  /// The [DateTime.weekday] number of this day: Monday = 1 … Sunday = 7.
  int get weekdayNumber => index + 1;
}
