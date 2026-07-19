import 'package:ethio_greg_dual_calendar/src/scope.dart';
import 'package:ethio_greg_dual_calendar/src/types.dart';
import 'package:flutter/material.dart';

/// Settings-row control for choosing the calendar used to render dates
/// (Gregorian or Ethiopian).
///
/// A dumb widget: the host owns the setting. Persist [value] (e.g. in app
/// settings), and in [onChanged] store the new system and assign it to
/// `AppDate.calendar` before rebuilding. Labels come from the active
/// configuration's strings.
class CalendarSelector extends StatelessWidget {
  /// Creates a labeled dropdown for the calendar system.
  const CalendarSelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The currently selected calendar system.
  final CalendarSystem value;

  /// Called with the newly chosen calendar system.
  final ValueChanged<CalendarSystem> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = EthioCalendarScope.of(context).l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // The dropdown sizes itself to its widest option, so the label takes
        // what is left rather than its natural width — otherwise a locale with
        // long strings (Afaan Oromoo) overflows the row on a phone.
        Expanded(
          child: Text(
            l10n.calendar,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        DropdownButton<CalendarSystem>(
          value: value,
          onChanged: (val) {
            if (val == null) return;
            onChanged(val);
          },
          items: [
            DropdownMenuItem(
              value: CalendarSystem.gregorian,
              child: Text(l10n.calendarGregorian),
            ),
            DropdownMenuItem(
              value: CalendarSystem.ethiopian,
              child: Text(l10n.calendarEthiopian),
            ),
          ],
        ),
      ],
    );
  }
}
