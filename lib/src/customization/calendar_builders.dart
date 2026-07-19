import 'package:ethio_greg_dual_calendar/src/customization/shared.dart';

/// Custom widget builders for `MonthCalendar`, in the spirit of
/// `table_calendar`'s class of the same name.
///
/// Day cells resolve in priority order — [prioritizedBuilder], then
/// [todayBuilder] / [selectedBuilder] for matching days, then
/// [defaultBuilder] — and a builder returning null passes the day down the
/// chain to the built-in cell. Builder-provided cells keep the tap handling
/// and marker strip; use [markerBuilder] to take over the markers too.
class CalendarBuilders {
  /// Creates a set of builders; every one is optional.
  const CalendarBuilders({
    this.prioritizedBuilder,
    this.todayBuilder,
    this.selectedBuilder,
    this.defaultBuilder,
    this.holidayBuilder,
    this.outsideBuilder,
    this.markerBuilder,
    this.dowBuilder,
    this.headerTitleBuilder,
  });

  /// Builder for any day cell, consulted before all others.
  final FocusedDayBuilder? prioritizedBuilder;

  /// Builder for the cell matching the current day.
  final FocusedDayBuilder? todayBuilder;

  /// Builder for the selected day's cell.
  final FocusedDayBuilder? selectedBuilder;

  /// Builder for day cells that match no other builder.
  final FocusedDayBuilder? defaultBuilder;

  /// Builder for a cell carrying one or more holidays, receiving them so the
  /// cell can show their names.
  final HolidayDayBuilder? holidayBuilder;

  /// Builder for a neighbouring-month cell (the disabled leading/trailing days
  /// that fill out the grid).
  final FocusedDayBuilder? outsideBuilder;

  /// Builder for the marker area under a day cell (called with the raw event
  /// count, including zero). Replaces the default dots.
  final MarkerCountBuilder? markerBuilder;

  /// Builder for a day-of-week label (Monday = 1 … Sunday = 7).
  final WeekdayBuilder? dowBuilder;

  /// Builder replacing the header's month-and-year title.
  final HeaderTitleBuilder? headerTitleBuilder;
}
