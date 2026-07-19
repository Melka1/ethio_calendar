import 'package:flutter/widgets.dart';

/// Styling for `MonthCalendar`'s day grid, in the spirit of `table_calendar`'s
/// class of the same name.
///
/// Text styles and decorations are nullable: null means "derive from the
/// app's `ThemeData`", which is how the calendar looked before it was
/// customizable — today is filled with `colorScheme.primary`, the selected day
/// is outlined with it, day numbers use `colorScheme.onTertiaryContainer`,
/// and markers use `colorScheme.onSurface`. Provide a value to take over.
class CalendarStyle {
  /// Creates a grid style. Every default preserves the built-in look.
  const CalendarStyle({
    this.cellSize = 42,
    this.cellRadius = 12,
    this.cellMargin = EdgeInsets.zero,
    this.defaultTextStyle,
    this.defaultDecoration,
    this.todayTextStyle,
    this.todayDecoration,
    this.selectedTextStyle,
    this.selectedDecoration,
    this.weekendTextStyle,
    this.weekendDecoration,
    this.holidayTextStyle,
    this.holidayDecoration,
    this.outsideTextStyle,
    this.outsideDecoration,
    this.outsideDaysVisible = true,
    this.isTodayHighlighted = true,
    this.markersMaxCount = 4,
    this.markerSize = 5,
    this.markerMargin = const EdgeInsets.symmetric(horizontal: 1),
    this.markerDecoration,
    this.markerAreaHeight = 8,
  });

  /// Width and height of the tappable day cell.
  final double cellSize;

  /// Corner radius of the day cell (today fill, selected outline, ink ripple).
  final double cellRadius;

  /// Margin around each day cell.
  final EdgeInsets cellMargin;

  /// Text style for day numbers that match no other state.
  /// Null: `colorScheme.onTertiaryContainer`, size 16.
  final TextStyle? defaultTextStyle;

  /// Decoration for day cells that match no other state. Null: none.
  final Decoration? defaultDecoration;

  /// Text style for the cell matching the current day.
  /// Null: `colorScheme.onPrimary`, size 16.
  final TextStyle? todayTextStyle;

  /// Decoration for the cell matching the current day.
  /// Null: filled with `colorScheme.primary`, [cellRadius] corners.
  final Decoration? todayDecoration;

  /// Text style for the selected day's cell. Null: `colorScheme.primary`,
  /// size 16.
  final TextStyle? selectedTextStyle;

  /// Decoration for the selected day's cell.
  /// Null: a `colorScheme.primary` outline with [cellRadius] corners.
  final Decoration? selectedDecoration;

  /// Text style for days in `MonthCalendar.weekendDays`.
  /// Null: same as the default style.
  final TextStyle? weekendTextStyle;

  /// Decoration for days in `MonthCalendar.weekendDays`.
  /// Null: same as the default decoration.
  final Decoration? weekendDecoration;

  /// Text style for a day carrying a holiday. Null: same as the default
  /// style — holidays are not highlighted unless you ask for it.
  final TextStyle? holidayTextStyle;

  /// Decoration for a day carrying a holiday. Null: same as the default
  /// decoration.
  final Decoration? holidayDecoration;

  /// Text style for days that belong to a neighbouring month — the leading and
  /// trailing cells shown to fill out the grid. These days are disabled (not
  /// tappable, never today/selected/weekend). Null: the default style dimmed to
  /// the theme's `disabledColor`.
  final TextStyle? outsideTextStyle;

  /// Decoration for neighbouring-month cells. Null: none.
  final Decoration? outsideDecoration;

  /// Whether neighbouring-month cells are drawn at all. When false they render
  /// as blanks, the way the grid looked before outside days were shown. When
  /// true (the default) the grid always fills complete weeks — and a collapsed
  /// two-week page always shows two full weeks — with disabled outside days.
  final bool outsideDaysVisible;

  /// Whether the cell matching the current day gets the today treatment at
  /// all. When false, today renders like any other day.
  final bool isTodayHighlighted;

  /// Maximum number of marker dots drawn under a day.
  final int markersMaxCount;

  /// Diameter of a single marker dot.
  final double markerSize;

  /// Margin around each marker dot.
  final EdgeInsets markerMargin;

  /// Decoration of a single marker dot.
  /// Null: a `colorScheme.onSurface` circle.
  final Decoration? markerDecoration;

  /// Height of the marker strip under every day cell (part of the row height
  /// whether or not a day has markers).
  final double markerAreaHeight;

  /// Height of one grid row: the day cell plus its marker strip.
  double get rowHeight => cellSize + markerAreaHeight + cellMargin.vertical;
}
