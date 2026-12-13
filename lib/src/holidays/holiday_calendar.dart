import 'package:ethio_greg_dual_calendar/src/holidays/holiday.dart';

/// A set of [Holiday]s, resolved to dates on demand and cached by year.
///
/// A calendar grid asks whether each visible day is a holiday — around 42
/// lookups, repeated on every rebuild and throughout a page swipe — so
/// resolution is lazy per year and then O(1) per day. Build one instance and
/// hold it (in state, or as a top-level final); building one inside `build()`
/// throws the cache away every frame.
///
/// Instances are otherwise immutable: [merge], [where], [forRegion],
/// [without] and [override] all return new calendars rather than mutating.
class HolidayCalendar {
  /// Creates a calendar over [holidays].
  HolidayCalendar(Iterable<Holiday> holidays)
      : holidays = List.unmodifiable(holidays);

  /// A calendar with no holidays in it. Every lookup returns empty.
  static final HolidayCalendar empty = HolidayCalendar(const []);

  /// The holidays this calendar resolves, in the order supplied.
  final List<Holiday> holidays;

  /// Resolved days by Gregorian year: year → (date key → holidays).
  final Map<int, Map<int, List<Holiday>>> _byYear = {};

  /// Date-only key, so lookups never depend on a [DateTime]'s time component
  /// or its UTC flag — passing a non-normalized DateTime is the classic
  /// source of silent misses in calendar widgets.
  static int _key(int year, int month, int day) =>
      year * 10000 + month * 100 + day;

  Map<int, List<Holiday>> _resolve(int year) {
    return _byYear.putIfAbsent(year, () {
      final days = <int, List<Holiday>>{};
      for (final holiday in holidays) {
        final dates = holiday.datesIn(year);
        if (dates.isEmpty) continue;

        // Estimation depends on the year, not the holiday — an announced Eid
        // is confirmed, the same Eid two years out is not — so the resolved
        // holiday carries the flag for the year it was resolved in.
        final resolved =
            !holiday.isEstimated && holiday.rule.isEstimatedIn(year)
                ? holiday.copyWith(isEstimated: true)
                : holiday;

        for (final date in dates) {
          // Discard anything landing outside the year being resolved, so a
          // misbehaving CustomRule cannot file dates under the wrong year.
          if (date.year != year) continue;
          (days[_key(date.year, date.month, date.day)] ??= []).add(resolved);
        }
      }
      return days;
    });
  }

  /// The holidays falling on [day], or an empty list. Only the calendar day is
  /// used; any time component is ignored.
  List<Holiday> on(DateTime day) =>
      _resolve(day.year)[_key(day.year, day.month, day.day)] ?? const [];

  /// Whether any holiday falls on [day]. Suitable as a predicate for a
  /// calendar widget.
  bool isHoliday(DateTime day) => on(day).isNotEmpty;

  /// Whether [day] is a day off — i.e. some holiday on it has
  /// [Holiday.isWorkFree] set.
  ///
  /// Not the same question as [isHoliday]: a memorial holiday is a holiday
  /// that institutions stay open on.
  bool isWorkFree(DateTime day) => on(day).any((h) => h.isWorkFree);

  /// Every holiday-bearing day from [start] to [end], both inclusive.
  Map<DateTime, List<Holiday>> inRange(DateTime start, DateTime end) {
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day);
    final found = <DateTime, List<Holiday>>{};

    for (var year = from.year; year <= to.year; year++) {
      _resolve(year).forEach((key, holidays) {
        final date = DateTime(
          key ~/ 10000,
          (key % 10000) ~/ 100,
          key % 100,
        );
        if (!date.isBefore(from) && !date.isAfter(to)) found[date] = holidays;
      });
    }
    return found;
  }

  /// Resolves [year] and its neighbours up front, so paging across a year
  /// boundary does not populate mid-frame.
  void warmUp(int year) {
    for (var y = year - 1; y <= year + 1; y++) {
      _resolve(y);
    }
  }

  /// This calendar's holidays plus [other]'s.
  HolidayCalendar merge(HolidayCalendar other) =>
      HolidayCalendar([...holidays, ...other.holidays]);

  /// Only the holidays matching [test].
  HolidayCalendar where(bool Function(Holiday holiday) test) =>
      HolidayCalendar(holidays.where(test));

  /// Only the holidays observed in [region], which includes every nationwide
  /// holiday. Passing null keeps nationwide holidays only.
  HolidayCalendar forRegion(String? region) =>
      where((holiday) => holiday.appliesInRegion(region));

  /// Without the holidays whose [Holiday.id] is in [ids].
  ///
  /// Suppression matches on the stable id, not the display name, so it keeps
  /// working across translations and rewordings.
  HolidayCalendar without(Set<String> ids) =>
      where((holiday) => !ids.contains(holiday.id));

  /// With [replacements] substituted in by [Holiday.id], keeping position.
  /// Any replacement whose id is not already present is appended.
  HolidayCalendar override(Iterable<Holiday> replacements) {
    final byId = {for (final holiday in replacements) holiday.id: holiday};
    final merged = [
      for (final holiday in holidays) byId.remove(holiday.id) ?? holiday,
      ...byId.values,
    ];
    return HolidayCalendar(merged);
  }
}
