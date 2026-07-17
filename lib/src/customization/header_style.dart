import 'package:flutter/material.dart';

/// Styling for `MonthCalendar`'s header row, in the spirit of
/// `table_calendar`'s class of the same name.
class HeaderStyle {
  /// Creates a header style. Every default preserves the built-in look.
  const HeaderStyle({
    this.titleTextStyle,
    this.titleTextFormatter,
    this.titleCentered = true,
    this.leftChevronIcon = const Icon(Icons.chevron_left),
    this.rightChevronIcon = const Icon(Icons.chevron_right),
    this.leftChevronVisible = true,
    this.rightChevronVisible = true,
    this.headerPadding = EdgeInsets.zero,
    this.decoration = const BoxDecoration(),
  });

  /// Style for the month-and-year title.
  /// Null: `textTheme.headlineSmall` at weight 500 in
  /// `colorScheme.onTertiaryContainer`.
  final TextStyle? titleTextStyle;

  /// Replaces the title text. Null: the active configuration's localized
  /// month and year (`AppDate.monthYear`-style, e.g. "Hamle 2018").
  final String Function(DateTime focusedDay)? titleTextFormatter;

  /// Whether the title is centered between the chevrons.
  final bool titleCentered;

  /// Widget for the ◀ chevron. Tapping it turns to the previous page.
  final Widget leftChevronIcon;

  /// Widget for the ▶ chevron. Tapping it turns to the next page.
  final Widget rightChevronIcon;

  /// Whether the ◀ chevron is shown at all.
  final bool leftChevronVisible;

  /// Whether the ▶ chevron is shown at all.
  final bool rightChevronVisible;

  /// Padding inside the header, around the chevrons and title.
  final EdgeInsets headerPadding;

  /// Background decoration of the whole header row.
  final BoxDecoration decoration;
}
