import 'package:flutter/widgets.dart';

/// Styling for `MonthCalendar`'s day-of-week labels, in the spirit of
/// `table_calendar`'s class of the same name.
class DaysOfWeekStyle {
  /// Creates a days-of-week style. Every default preserves the built-in look.
  const DaysOfWeekStyle({
    this.weekdayStyle,
    this.weekendStyle,
    this.height = 42,
    this.decoration = const BoxDecoration(),
    this.dowTextFormatter,
  });

  /// Style for weekday labels. Null: `textTheme.titleMedium` at weight 300.
  final TextStyle? weekdayStyle;

  /// Style for labels of days in `MonthCalendar.weekendDays`.
  /// Null: same as [weekdayStyle].
  final TextStyle? weekendStyle;

  /// Height of the label row.
  final double height;

  /// Background decoration of the label row.
  final Decoration decoration;

  /// Replaces the label text for a weekday (Monday = 1 … Sunday = 7).
  /// Null: the active configuration's localized short weekday names.
  final String Function(int weekday)? dowTextFormatter;
}
