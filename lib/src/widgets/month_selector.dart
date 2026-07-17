import 'package:ethio_greg_dual_calendar/src/scope.dart';
import 'package:flutter/material.dart';

/// A compact ◀ month ▶ stepper that moves by the active calendar's months —
/// 13 per year when the Ethiopian calendar is active, 12 for Gregorian.
///
/// The arrows step to the first day of the previous/next month and disable at
/// the edges of the (calendar) year, matching
/// `EthioCalendarConfig.previousMonthStart` / `nextMonthStart`.
class MonthSelector extends StatelessWidget {
  /// Creates a month stepper showing the month containing [date].
  const MonthSelector({
    required this.date,
    required this.onDateChanged,
    this.onLabelTap,
    super.key,
  });

  /// A day inside the month to display.
  final DateTime date;

  /// Called with the first day of the newly stepped-to month.
  final ValueChanged<DateTime> onDateChanged;

  /// Optional tap handler for the month label itself.
  final VoidCallback? onLabelTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cal = EthioCalendarScope.of(context);
    final previous = cal.previousMonthStart(date);
    final next = cal.nextMonthStart(date);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          onPressed: previous == null ? null : () => onDateChanged(previous),
          icon: const Icon(Icons.arrow_left, size: 24),
        ),
        TextButton(
          style: ButtonStyle(
            padding: WidgetStateProperty.all<EdgeInsets>(
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          onPressed: onLabelTap,
          child: Text(
            cal.monthShortName(date),
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 16,
            ),
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          onPressed: next == null ? null : () => onDateChanged(next),
          icon: const Icon(Icons.arrow_right, size: 24),
        ),
      ],
    );
  }
}
