import 'dart:math' as math;

import 'package:ethio_greg_dual_calendar/src/config.dart';
import 'package:ethio_greg_dual_calendar/src/customization/calendar_builders.dart';
import 'package:ethio_greg_dual_calendar/src/customization/calendar_style.dart';
import 'package:ethio_greg_dual_calendar/src/customization/days_of_week_style.dart';
import 'package:ethio_greg_dual_calendar/src/customization/header_style.dart';
import 'package:ethio_greg_dual_calendar/src/customization/shared.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday_calendar.dart';
import 'package:ethio_greg_dual_calendar/src/scope.dart';
import 'package:flutter/material.dart';

/// How much of the month [MonthCalendar] shows at once — which is also what it
/// pages by.
enum MonthCalendarFormat {
  /// Every week of the focused month.
  month,

  /// A two-week slice of the focused month.
  twoWeeks,
}

/// A month grid that follows the active calendar system.
///
/// The grid itself is built from `EthioCalendarConfig.monthDays`, so an
/// Ethiopian month renders as 30 cells (or Pagumē's 5–6) numbered 1–30, with
/// an Ethiopian header — not a Gregorian month wearing Ethiopian labels.
/// Weekday columns are shared: a given day falls on the same weekday in both
/// calendars.
///
/// Pages are swipeable, and follow the finger the way any page view does: drag
/// halfway and half of the next page is on screen, let go and it settles either
/// side. A page is a month when expanded and two weeks when collapsed, and ◀ /
/// ▶ animate through the same pages.
///
/// Appearance is customizable the way `table_calendar` is: [calendarStyle],
/// [headerStyle], and [daysOfWeekStyle] restyle the built-in pieces, and
/// [calendarBuilders] replaces any of them outright. Defaults derive from the
/// app's `ThemeData`, keeping the original look.
class MonthCalendar extends StatefulWidget {
  /// Creates a month grid for the page containing [focusedDate].
  const MonthCalendar({
    required this.focusedDate,
    required this.selectedDate,
    required this.onDaySelected,
    required this.onFocusedDateChanged,
    required this.firstDate,
    required this.lastDate,
    this.format = MonthCalendarFormat.month,
    this.eventCountForDay,
    this.holidays,
    this.calendarStyle = const CalendarStyle(),
    this.headerStyle = const HeaderStyle(),
    this.daysOfWeekStyle = const DaysOfWeekStyle(),
    this.calendarBuilders = const CalendarBuilders(),
    this.startingDayOfWeek = StartingDayOfWeek.sunday,
    this.weekendDays = const [DateTime.saturday, DateTime.sunday],
    super.key,
  });

  /// Any day inside the page to show: it picks the month, and in
  /// [MonthCalendarFormat.twoWeeks] the two-week slice of it.
  final DateTime focusedDate;

  /// The day drawn as selected.
  final DateTime selectedDate;

  /// Called with the tapped day.
  final ValueChanged<DateTime> onDaySelected;

  /// Called with the first day of the page landed on — by ◀ / ▶ or by a
  /// swipe. Feed it back in as [focusedDate].
  final ValueChanged<DateTime> onFocusedDateChanged;

  /// Earliest date whose month is reachable.
  final DateTime firstDate;

  /// Latest date whose month is reachable.
  final DateTime lastDate;

  /// Whether a page is a full month or a two-week slice.
  final MonthCalendarFormat format;

  /// Number of event markers to draw under a day. Capped at
  /// [CalendarStyle.markersMaxCount].
  final int Function(DateTime day)? eventCountForDay;

  /// Holidays to mark on the grid, or null for none.
  ///
  /// Days carrying a holiday get [CalendarStyle.holidayTextStyle] and
  /// [CalendarStyle.holidayDecoration], or
  /// [CalendarBuilders.holidayBuilder] if supplied. Hold one instance rather
  /// than constructing it in `build` — it caches per year, and rebuilding it
  /// every frame throws that away.
  final HolidayCalendar? holidays;

  /// Styling of the day grid: cell sizes, per-state text styles and
  /// decorations, marker dots.
  final CalendarStyle calendarStyle;

  /// Styling of the header row: title and chevrons.
  final HeaderStyle headerStyle;

  /// Styling of the day-of-week label row.
  final DaysOfWeekStyle daysOfWeekStyle;

  /// Builders replacing built-in pieces of the calendar entirely.
  final CalendarBuilders calendarBuilders;

  /// The weekday of the leftmost grid column.
  final StartingDayOfWeek startingDayOfWeek;

  /// Days styled with the weekend text style and decoration, as
  /// [DateTime.weekday] numbers (Monday = 1 … Sunday = 7).
  final List<int> weekendDays;

  /// Weeks to a page when collapsed.
  static const int _windowWeeks = 2;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  /// How long ◀ / ▶ take to turn the page, and a collapse to settle. A swipe
  /// has no duration of its own — it follows the finger, then the page view's
  /// own physics carry it home.
  static const Duration _pageDuration = Duration(milliseconds: 250);

  late EthioCalendarConfig _cal;
  PageController? _controller;

  /// Every page in [MonthCalendar.firstDate]–[MonthCalendar.lastDate], and what
  /// they were built from — the month grid, and the two-week slicing of it,
  /// depend on the active calendar configuration and the starting weekday, so
  /// the pages are rebuilt if either is switched underneath us.
  List<_CalendarPage> _pages = const [];
  Object? _pagesBuiltFrom;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // First chance to read the scope (not available in initState), and where
    // a scope config change lands.
    _cal = EthioCalendarScope.of(context);
    if (_syncPages()) _replaceController();
  }

  @override
  void didUpdateWidget(MonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);

    // The global fallback config carries no change notification of its own —
    // hosts assign it and rebuild — so re-read it on every widget update.
    _cal = EthioCalendarScope.of(context);

    // Collapsing (or a config switch) re-slices the range into different
    // pages, so the page the controller is sitting on stops meaning anything:
    // page 30 of the months is not page 30 of the two-week slices. It gets a
    // fresh controller opened on the page holding the focused day, rather than
    // being jumped through a list that has moved under it.
    if (_syncPages()) {
      _replaceController();
      return;
    }

    // Otherwise the parent has moved the focused day — by tapping into another
    // page, say.
    final target = _pageIndexOf(widget.focusedDate);
    if (target == _pageIndexOf(oldWidget.focusedDate)) return;

    // A swipe arrives here too, via onPageChanged feeding the parent: the
    // controller is already on (or settling onto) the target page, and
    // animating now would snatch the page out from under the finger.
    final current = _controller!.hasClients ? _controller!.page : null;
    if (current != null && current.round() == target) return;

    _turnTo(target);
  }

  void _replaceController() {
    final replaced = _controller;
    _controller = PageController(
      initialPage: _pageIndexOf(widget.focusedDate),
    );
    if (replaced != null) {
      // The page view it is still attached to goes away with this build.
      WidgetsBinding.instance.addPostFrameCallback((_) => replaced.dispose());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = _pageIndexOf(widget.focusedDate);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Header(
          focusedDate: widget.focusedDate,
          style: widget.headerStyle,
          builders: widget.calendarBuilders,
          onPrevious: index > 0 ? () => _turnTo(index - 1) : null,
          onNext: index < _pages.length - 1 ? () => _turnTo(index + 1) : null,
        ),
        _WeekdayLabels(
          style: widget.daysOfWeekStyle,
          builders: widget.calendarBuilders,
          startingDayOfWeek: widget.startingDayOfWeek,
          weekendDays: widget.weekendDays,
        ),
        // Pages aren't all the same height — five- and six-week months, and the
        // stub week a month can end on when collapsed — so the grid is sized to
        // the page it has settled on, and eases between them. A taller page
        // being dragged in is clipped until the height catches up on landing.
        AnimatedSize(
          duration: _pageDuration,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: _pages[index].weeks.length * widget.calendarStyle.rowHeight,
            child: PageView.builder(
              // A new controller can only be attached to a new page view.
              key: ValueKey(_pagesBuiltFrom),
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (page) =>
                  widget.onFocusedDateChanged(_pages[page].firstDay),
              itemBuilder: (context, page) => _grid(_pages[page]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _grid(_CalendarPage page) {
    final style = widget.calendarStyle;

    // A page keeps its own height whatever the viewport is doing: while a
    // six-week month is being dragged in over a five-week one the viewport is
    // still growing into it, and rows that don't fit yet are clipped rather
    // than squeezed — or complained about.
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final week in page.weeks)
              Row(
                children: [
                  for (final day in week)
                    Expanded(
                      child: _cell(page, day, style),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// One day cell. Days outside the page's month are drawn disabled — or, if
  /// [CalendarStyle.outsideDaysVisible] is off, left blank the way they were
  /// before outside days were shown.
  Widget _cell(_CalendarPage page, DateTime day, CalendarStyle style) {
    final isOutside = page.isOutside(day);
    if (isOutside && !style.outsideDaysVisible) {
      return SizedBox(height: style.cellSize);
    }
    // Outside days are disabled, so they are not marked as holidays either.
    final holidays =
        isOutside ? const <Holiday>[] : widget.holidays?.on(day) ?? const [];

    return _DayCell(
      day: day,
      focusedDay: widget.focusedDate,
      style: style,
      builders: widget.calendarBuilders,
      holidays: holidays,
      isOutside: isOutside,
      isSelected: !isOutside && DateUtils.isSameDay(day, widget.selectedDate),
      isWeekend: !isOutside && widget.weekendDays.contains(day.weekday),
      markerCount: isOutside ? 0 : widget.eventCountForDay?.call(day) ?? 0,
      onTap: () => widget.onDaySelected(day),
    );
  }

  void _turnTo(int page) {
    _controller!.animateToPage(
      page,
      duration: _pageDuration,
      curve: Curves.easeInOut,
    );
  }

  /// The page [day] sits on, falling back to the one its month opens on, and to
  /// the first page for a day outside the range entirely.
  int _pageIndexOf(DateTime day) {
    final onPage = _pages.indexWhere((page) => page.contains(day));
    if (onPage >= 0) return onPage;

    final inMonth = _pages.indexWhere(
      (page) => _cal.isSameMonth(page.firstDay, day),
    );
    return inMonth < 0 ? 0 : inMonth;
  }

  /// Rebuilds the pages if what they are made of has changed, and says whether
  /// it did. Nothing to do unless the format, the range, the starting weekday,
  /// or the active calendar configuration moved.
  bool _syncPages() {
    final builtFrom = (
      widget.format,
      widget.firstDate,
      widget.lastDate,
      widget.startingDayOfWeek,
      _cal,
    );
    if (builtFrom == _pagesBuiltFrom && _pages.isNotEmpty) return false;
    _pagesBuiltFrom = builtFrom;

    final pages = <_CalendarPage>[];
    final lastMonth = _cal.monthStart(widget.lastDate);

    for (var month = _cal.monthStart(widget.firstDate);
        !month.isAfter(lastMonth);
        month = _cal.monthStart(month, 1)) {
      final weeks = _monthWeeks(month);

      if (widget.format == MonthCalendarFormat.month) {
        pages.add(_CalendarPage(weeks, month, _cal));
        continue;
      }

      // Sliced front to back, so a month whose weeks don't divide evenly ends
      // on a short page rather than a page that repeats the week before it —
      // then that short page is padded back up so every collapsed page is a
      // full two weeks, the tail filled with disabled outside days.
      const size = MonthCalendar._windowWeeks;
      for (var week = 0; week < weeks.length; week += size) {
        final end = math.min(week + size, weeks.length);
        pages.add(
          _CalendarPage(
              _padToWeeks(weeks.sublist(week, end), size), month, _cal),
        );
      }
    }

    _pages = pages;
    return true;
  }

  /// The month holding [day], laid out as weeks of 7 starting on
  /// [MonthCalendar.startingDayOfWeek]. The leading and trailing cells needed
  /// to complete the first and last weeks are filled with the neighbouring
  /// months' days (rendered disabled) rather than left blank, so every week is
  /// full and each day still sits under its weekday.
  List<List<DateTime>> _monthWeeks(DateTime day) {
    final days = _cal.monthDays(day);

    // How many columns the first day sits from the leftmost one — which is how
    // many days of the previous month the first row leads with.
    final start = widget.startingDayOfWeek.weekdayNumber;
    final leading = (days.first.weekday - start) % 7;

    final cells = <DateTime>[
      for (var i = leading; i > 0; i--) days.first.subtract(Duration(days: i)),
      ...days,
    ];
    // Trailing days of the next month, continuing on from the last one.
    while (cells.length % 7 != 0) {
      cells.add(cells.last.add(const Duration(days: 1)));
    }

    return [
      for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7),
    ];
  }

  /// Continues [weeks] with consecutive days until it holds [target] weeks, so
  /// every collapsed page settles at the same height. The appended days fall
  /// outside the month and render disabled.
  List<List<DateTime>> _padToWeeks(List<List<DateTime>> weeks, int target) {
    final padded = [for (final week in weeks) week];
    while (padded.length < target) {
      final last = padded.last.last;
      padded.add([
        for (var i = 1; i <= 7; i++) last.add(Duration(days: i)),
      ]);
    }
    return padded;
  }
}

/// One swipeable page: a month, or a two-week slice of one.
class _CalendarPage {
  const _CalendarPage(this.weeks, this.month, this._cal);

  /// Weeks of 7, starting-day-first, filled edge to edge — see `_monthWeeks`.
  /// Cells outside [month] are the neighbouring months' days.
  final List<List<DateTime>> weeks;

  /// First day of the calendar month this page belongs to; the cells that fall
  /// in it are the page's own days, the rest are disabled outside days.
  final DateTime month;

  final EthioCalendarConfig _cal;

  /// Whether [day] belongs to a neighbouring month rather than this page's own.
  bool isOutside(DateTime day) => !_cal.isSameMonth(day, month);

  /// The day the page opens on, which is what identifies it to the caller: its
  /// first day that actually belongs to the month, past any leading outside
  /// days.
  DateTime get firstDay =>
      weeks.expand((week) => week).firstWhere((day) => !isOutside(day));

  /// Whether [day] is one of this page's own (in-month) cells — outside days
  /// belong to their own month's page, not this one.
  bool contains(DateTime day) =>
      !isOutside(day) &&
      weeks.any((week) => week.any((cell) => DateUtils.isSameDay(cell, day)));
}

class _Header extends StatelessWidget {
  const _Header({
    required this.focusedDate,
    required this.style,
    required this.builders,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime focusedDate;
  final HeaderStyle style;
  final CalendarBuilders builders;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cal = EthioCalendarScope.of(context);

    final title = builders.headerTitleBuilder?.call(context, focusedDate) ??
        Text(
          style.titleTextFormatter?.call(focusedDate) ??
              cal.monthYear(focusedDate),
          textAlign: style.titleCentered ? TextAlign.center : TextAlign.start,
          style: style.titleTextStyle ??
              theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onTertiaryContainer,
              ) ??
              const TextStyle(fontSize: 24),
        );

    return DecoratedBox(
      decoration: style.decoration,
      child: Padding(
        padding: style.headerPadding,
        child: Row(
          children: [
            if (style.leftChevronVisible)
              IconButton(
                onPressed: onPrevious,
                icon: style.leftChevronIcon,
                color: theme.colorScheme.onTertiaryContainer,
              ),
            Expanded(child: title),
            if (style.rightChevronVisible)
              IconButton(
                onPressed: onNext,
                icon: style.rightChevronIcon,
                color: theme.colorScheme.onTertiaryContainer,
              ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayLabels extends StatelessWidget {
  const _WeekdayLabels({
    required this.style,
    required this.builders,
    required this.startingDayOfWeek,
    required this.weekendDays,
  });

  final DaysOfWeekStyle style;
  final CalendarBuilders builders;
  final StartingDayOfWeek startingDayOfWeek;
  final List<int> weekendDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cal = EthioCalendarScope.of(context);
    final start = startingDayOfWeek.weekdayNumber;

    final weekdayStyle = style.weekdayStyle ??
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w300);

    return Container(
      height: style.height,
      decoration: style.decoration,
      child: Row(
        children: [
          // Columns begin on the starting day; `weekdaysShort` is
          // Monday-first (weekday - 1).
          for (var column = 0; column < 7; column++)
            Expanded(
              child: Center(
                child: _label(
                  context,
                  (start - 1 + column) % 7 + 1,
                  cal,
                  weekdayStyle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _label(
    BuildContext context,
    int weekday,
    EthioCalendarConfig cal,
    TextStyle? weekdayStyle,
  ) {
    final custom = builders.dowBuilder?.call(context, weekday);
    if (custom != null) return custom;

    final isWeekend = weekendDays.contains(weekday);
    return Text(
      style.dowTextFormatter?.call(weekday) ??
          cal.l10n.weekdaysShort[weekday - 1],
      style: isWeekend ? style.weekendStyle ?? weekdayStyle : weekdayStyle,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.focusedDay,
    required this.style,
    required this.builders,
    required this.holidays,
    required this.isOutside,
    required this.isSelected,
    required this.isWeekend,
    required this.markerCount,
    required this.onTap,
  });

  final DateTime day;
  final DateTime focusedDay;
  final CalendarStyle style;
  final CalendarBuilders builders;
  final List<Holiday> holidays;
  final bool isOutside;
  final bool isSelected;
  final bool isWeekend;
  final int markerCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = !isOutside &&
        style.isTodayHighlighted &&
        DateUtils.isSameDay(day, DateTime.now());

    return InkWell(
      // Outside days are disabled: no ripple, no tap.
      onTap: isOutside ? null : onTap,
      borderRadius: BorderRadius.circular(style.cellRadius),
      child: Padding(
        padding: style.cellMargin,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: _content(context, isToday: isToday)),
            SizedBox(
              height: style.markerAreaHeight,
              child: isOutside
                  ? null
                  : builders.markerBuilder?.call(context, day, markerCount) ??
                      _markers(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool isToday}) {
    final custom = builders.prioritizedBuilder
            ?.call(context, day, focusedDay) ??
        (isOutside
            ? builders.outsideBuilder?.call(context, day, focusedDay)
            : (isToday
                    ? builders.todayBuilder?.call(context, day, focusedDay)
                    : null) ??
                (isSelected
                    ? builders.selectedBuilder?.call(context, day, focusedDay)
                    : null) ??
                (holidays.isNotEmpty
                    ? builders.holidayBuilder
                        ?.call(context, day, focusedDay, holidays)
                    : null) ??
                builders.defaultBuilder?.call(context, day, focusedDay));
    if (custom != null) return custom;

    final theme = Theme.of(context);
    final cal = EthioCalendarScope.of(context);

    return Container(
      width: style.cellSize,
      height: style.cellSize,
      decoration: _decoration(theme, isToday: isToday),
      child: Center(
        child: Text(
          // The day number comes from the active calendar, so an Ethiopian
          // month reads 1–30 rather than the Gregorian day.
          cal.dayNumber(day),
          style: _textStyle(theme, isToday: isToday),
        ),
      ),
    );
  }

  Decoration? _decoration(ThemeData theme, {required bool isToday}) {
    if (isOutside) return style.outsideDecoration;
    if (isToday) {
      return style.todayDecoration ??
          BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(style.cellRadius),
          );
    }
    if (isSelected) {
      return style.selectedDecoration ??
          BoxDecoration(
            borderRadius: BorderRadius.circular(style.cellRadius),
            border: Border.all(color: theme.colorScheme.primary),
          );
    }
    if (holidays.isNotEmpty && style.holidayDecoration != null) {
      return style.holidayDecoration;
    }
    if (isWeekend && style.weekendDecoration != null) {
      return style.weekendDecoration;
    }
    return style.defaultDecoration;
  }

  TextStyle _textStyle(ThemeData theme, {required bool isToday}) {
    if (isOutside) {
      return style.outsideTextStyle ??
          (style.defaultTextStyle ?? const TextStyle(fontSize: 16))
              .copyWith(color: theme.disabledColor);
    }
    if (isToday) {
      return style.todayTextStyle ??
          TextStyle(color: theme.colorScheme.onPrimary, fontSize: 16);
    }
    if (isSelected) {
      return style.selectedTextStyle ??
          TextStyle(color: theme.colorScheme.primary, fontSize: 16);
    }
    if (holidays.isNotEmpty && style.holidayTextStyle != null) {
      return style.holidayTextStyle!;
    }
    if (isWeekend && style.weekendTextStyle != null) {
      return style.weekendTextStyle!;
    }
    return style.defaultTextStyle ??
        TextStyle(color: theme.colorScheme.onTertiaryContainer, fontSize: 16);
  }

  Widget _markers(BuildContext context) {
    final theme = Theme.of(context);
    final count = markerCount.clamp(0, style.markersMaxCount);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: style.markerSize,
            height: style.markerSize,
            margin: style.markerMargin,
            decoration: style.markerDecoration ??
                BoxDecoration(
                  color: theme.colorScheme.onSurface,
                  shape: BoxShape.circle,
                ),
          ),
      ],
    );
  }
}
