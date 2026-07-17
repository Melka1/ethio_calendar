import 'package:ethio_greg_dual_calendar/src/scope.dart';
import 'package:flutter/material.dart';

/// One day in a [WeekLongCalendar]-style strip: the localized weekday initial
/// (or "Today") above a tappable circle with the day number in the active
/// calendar.
class DayButton extends StatelessWidget {
  /// Creates a day button for [date].
  const DayButton({
    required this.date,
    required this.onTap,
    required this.isSelected,
    super.key,
  });

  /// The day this button represents.
  final DateTime date;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Whether the button is drawn as selected.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cal = EthioCalendarScope.of(context);
    // Weekday initial is calendar-agnostic but localized; the day number
    // follows the active calendar (Gregorian or Ethiopian).
    final weekdayInitial = cal.weekdayShort(date).substring(0, 1);
    final day = cal.dayNumber(date);
    final isToday = DateUtils.isSameDay(date, DateTime.now());

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isToday ? cal.l10n.today : weekdayInitial,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w200,
          ),
        ),
        const SizedBox(height: 4),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primaryContainer
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  day,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
