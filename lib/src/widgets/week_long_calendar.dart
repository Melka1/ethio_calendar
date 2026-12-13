import 'package:ethio_greg_dual_calendar/src/scope.dart';
import 'package:ethio_greg_dual_calendar/src/widgets/day_button.dart';
import 'package:flutter/material.dart';

/// A horizontal, scrollable strip of the days in the active calendar's month
/// containing [selectedDate] — 30 buttons for an Ethiopian month, Pagumē's
/// 5–6, or 28–31 for a Gregorian month — that auto-scrolls to keep the
/// selected day in view.
class WeekLongCalendar extends StatefulWidget {
  /// Creates a day strip over the month containing [selectedDate].
  const WeekLongCalendar({
    required this.selectedDate,
    required this.onDaySelected,
    this.width = 280,
    super.key,
  });

  /// The day drawn as selected; also picks the month shown.
  final DateTime selectedDate;

  /// Called with the tapped day.
  final ValueChanged<DateTime> onDaySelected;

  /// Width of the visible strip.
  final double width;

  @override
  State<WeekLongCalendar> createState() => _WeekLongCalendarState();
}

class _WeekLongCalendarState extends State<WeekLongCalendar> {
  static const double _itemExtent = 48;

  /// Where the selected day sits in the viewport (0 = left, 1 = right);
  /// slightly left of center, matching the original app.
  static const double _alignment = 0.425;

  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(WeekLongCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!DateUtils.isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollToSelected() {
    if (!mounted || !_controller.hasClients) return;
    final cal = EthioCalendarScope.of(context);
    final index = cal.dayOfMonth(widget.selectedDate) - 1;
    final target =
        index * _itemExtent - (widget.width - _itemExtent) * _alignment;
    _controller.animateTo(
      target.clamp(0.0, _controller.position.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = EthioCalendarScope.of(context).monthDays(widget.selectedDate);

    return Center(
      child: SizedBox(
        width: widget.width,
        height: 70,
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemExtent: _itemExtent,
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            return DayButton(
              date: day,
              isSelected: DateUtils.isSameDay(day, widget.selectedDate),
              onTap: () => widget.onDaySelected(day),
            );
          },
        ),
      ),
    );
  }
}
