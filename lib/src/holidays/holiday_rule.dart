import 'package:ethio_greg_dual_calendar/src/ethiopian_date.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/bahire_hasab.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/hijri_date.dart';

/// When a holiday falls, as a rule that can be resolved for any year.
///
/// Rules resolve to a **list** of Gregorian dates per Gregorian year rather
/// than a single date. That is deliberate, and it is what lets one type cover
/// three otherwise awkward cases without special-casing:
///
/// - A fixed *Ethiopian* date ([FixedEthiopian]): an Ethiopian year straddles
///   two Gregorian ones, so the mapping is not one-to-one by construction.
/// - A lunar date: the Hijri year is ~354 days, so a Hijri date can fall
///   **twice** in one Gregorian year. (Rule type arrives in a later phase; the
///   signature already accommodates it.)
/// - A date that does not occur at all in a given year — 29 February in a
///   common year, Pagumē 6 outside an Ethiopian leap year, or a holiday
///   outside its validity window — which returns an empty list.
///
/// Implementations are immutable and const-constructible. [CustomRule] is the
/// escape hatch for anything not covered here.
sealed class HolidayRule {
  /// Creates a rule.
  const HolidayRule();

  /// Every Gregorian date this rule falls on during [gregorianYear].
  ///
  /// Returns an empty list when the rule does not occur that year. Dates are
  /// at midnight local time.
  List<DateTime> datesIn(int gregorianYear);

  /// Whether this rule's dates for [gregorianYear] are computed rather than
  /// confirmed.
  ///
  /// Estimation is a property of the *year*, not of the holiday: a moon-sighted
  /// Eid is confirmed for years already announced and provisional for the rest,
  /// so a fixed flag on the holiday could not state it. [HolidayCalendar]
  /// consults this and marks the resolved [Holiday.isEstimated] accordingly.
  bool isEstimatedIn(int gregorianYear) => false;
}

/// A fixed date in the Gregorian calendar, e.g. Labour Day on 1 May.
///
/// This is the right rule for a *statutory* Ethiopian holiday: Proclamation
/// 1334/2024 enumerates them by Gregorian date, and pins Christmas to 7
/// January "notwithstanding a change of date in a leap year" — the law
/// anticipates the Ethiopian leap-year drift and overrides it. Use
/// [FixedEthiopian] for the liturgical or cultural date instead, which is a
/// different thing and can land a day away.
class FixedGregorian extends HolidayRule {
  /// Creates a rule for [month] (1–12) and [day] of the Gregorian calendar.
  const FixedGregorian(this.month, this.day)
      : assert(month >= 1 && month <= 12, 'month must be 1-12'),
        assert(day >= 1 && day <= 31, 'day must be 1-31');

  /// Gregorian month, 1–12.
  final int month;

  /// Day of the month.
  final int day;

  @override
  List<DateTime> datesIn(int gregorianYear) {
    final date = DateTime(gregorianYear, month, day);
    // DateTime rolls overflow forward — 29 February in a common year becomes
    // 1 March — so a date that does not exist this year is dropped rather
    // than silently moved to the wrong day.
    if (date.month != month || date.day != day) return const [];
    return [date];
  }

  @override
  bool operator ==(Object other) =>
      other is FixedGregorian && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(month, day);
}

/// A fixed date in the Ethiopian calendar, e.g. Enkutatash on Meskerem 1.
///
/// Use this for the date a holiday is actually *observed* on in the Ethiopian
/// calendar — the liturgical or cultural reckoning. Because an Ethiopian year
/// opens around 11 September, its Gregorian date drifts by a day around
/// Ethiopian leap years, in two distinct patterns: dates before Gregorian
/// 29 February shift for two consecutive Ethiopian years, dates after it for
/// only one year in four.
class FixedEthiopian extends HolidayRule {
  /// Creates a rule for [month] (1–13, 13 = Pagumē) and [day] of the
  /// Ethiopian calendar.
  const FixedEthiopian(this.month, this.day)
      : assert(month >= 1 && month <= 13, 'month must be 1-13'),
        assert(day >= 1 && day <= 30, 'day must be 1-30');

  /// Ethiopian month, 1–13 (13 = Pagumē).
  final int month;

  /// Day of the month. Pagumē only has 5 days, or 6 in a leap year.
  final int day;

  @override
  List<DateTime> datesIn(int gregorianYear) {
    // An Ethiopian year straddles two Gregorian ones, so the Ethiopian years
    // that can put this date inside [gregorianYear] are year-8 and year-7.
    // Both are tried and only results actually landing in the year are kept.
    final dates = <DateTime>[];
    for (final ethiopianYear in [gregorianYear - 8, gregorianYear - 7]) {
      // Pagumē 6 exists only in an Ethiopian leap year.
      if (month == 13 && day > 5 && ethiopianYear % 4 != 3) continue;
      final date = EthiopianDate.toGregorian(ethiopianYear, month, day);
      if (date.year == gregorianYear) dates.add(date);
    }
    return dates;
  }

  @override
  bool operator ==(Object other) =>
      other is FixedEthiopian && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(month, day);
}

/// The [n]th [weekday] of a Gregorian [month] — e.g. the third Monday of
/// January. Negative [n] counts back from the end of the month, so `-1` is the
/// last one.
///
/// Not used by any Ethiopian holiday (the proclamation has no such rule), but
/// it is how much of the rest of the world defines holidays, so it is here for
/// country packs users add themselves.
class NthWeekdayOfMonth extends HolidayRule {
  /// Creates a rule for the [n]th [weekday] of [month].
  const NthWeekdayOfMonth(this.month, this.weekday, this.n)
      : assert(month >= 1 && month <= 12, 'month must be 1-12'),
        assert(weekday >= 1 && weekday <= 7, 'weekday must be 1-7'),
        assert(n != 0, 'n counts from 1, or from -1 for the last');

  /// Gregorian month, 1–12.
  final int month;

  /// Weekday, as [DateTime.weekday] numbers (Monday = 1 … Sunday = 7).
  final int weekday;

  /// Which occurrence: 1 = first, 2 = second …, or -1 = last, -2 = second to
  /// last.
  final int n;

  @override
  List<DateTime> datesIn(int gregorianYear) {
    if (n > 0) {
      final first = DateTime(gregorianYear, month, 1);
      final day = 1 + (weekday - first.weekday) % 7 + (n - 1) * 7;
      final date = DateTime(gregorianYear, month, day);
      // Ran past the end of the month — e.g. a fifth Monday that year has not.
      if (date.month != month) return const [];
      return [date];
    }
    // Day 0 of the next month is the last day of this one.
    final last = DateTime(gregorianYear, month + 1, 0);
    final day = last.day - (last.weekday - weekday) % 7 + (n + 1) * 7;
    if (day < 1) return const [];
    return [DateTime(gregorianYear, month, day)];
  }

  @override
  bool operator ==(Object other) =>
      other is NthWeekdayOfMonth &&
      other.month == month &&
      other.weekday == weekday &&
      other.n == n;

  @override
  int get hashCode => Object.hash(month, weekday, n);
}

/// A movable feast of the Ethiopian Orthodox church year, e.g. Fasika or
/// Siklet (Good Friday).
///
/// The date is derived from the Julian computus each year — see
/// [BahireHasab]. For a feast not in [MovableFeast], use a [CustomRule] over
/// [BahireHasab.fasika] rather than hardcoding a date.
class EthiopianMovableFeast extends HolidayRule {
  /// Creates a rule for [feast].
  const EthiopianMovableFeast(this.feast);

  /// Which feast.
  final MovableFeast feast;

  @override
  List<DateTime> datesIn(int gregorianYear) {
    final date = BahireHasab.dateOf(feast, gregorianYear);
    // Nineveh is in Jan/Feb and Pentecost as late as June, so a feast always
    // lands in the year its Fasika does. Guarded anyway, cheaply.
    return date.year == gregorianYear ? [date] : const [];
  }

  @override
  bool operator ==(Object other) =>
      other is EthiopianMovableFeast && other.feast == feast;

  @override
  int get hashCode => feast.hashCode;
}

/// A fixed date in the Hijri calendar, e.g. Eid al-Fitr on 1 Shawwal.
///
/// Resolution prefers [announced] — confirmed dates keyed by Gregorian year —
/// and falls back to tabular arithmetic ([HijriDate]) for years not in it,
/// marking those estimated. That ordering matters: Ethiopia's Islamic holidays
/// are set by crescent sighting, so no computation is authoritative, and the
/// tabular result is one day late about half the time.
///
/// A Hijri date can fall **twice** in one Gregorian year — the lunar year is
/// roughly 354 days — which is why rules return a list.
class FixedHijri extends HolidayRule {
  /// Creates a rule for [month] (1–12) and [day] of the Hijri calendar,
  /// optionally overridden by [announced] dates as `(month, day)` per
  /// Gregorian year.
  const FixedHijri(
    this.month,
    this.day, {
    this.announced = const {},
  })  : assert(month >= 1 && month <= 12, 'month must be 1-12'),
        assert(day >= 1 && day <= 30, 'day must be 1-30');

  /// Hijri month, 1–12.
  final int month;

  /// Day of the month.
  final int day;

  /// Confirmed Gregorian `(month, day)` by Gregorian year, taking precedence
  /// over computation.
  final Map<int, (int month, int day)> announced;

  @override
  List<DateTime> datesIn(int gregorianYear) {
    final confirmed = announced[gregorianYear];
    if (confirmed != null) {
      return [DateTime(gregorianYear, confirmed.$1, confirmed.$2)];
    }

    // Walk the Hijri years overlapping this Gregorian year, so an occurrence
    // at either end — or both — is found without assuming how many there are.
    final first = HijriDate.fromGregorian(DateTime(gregorianYear)).year;
    final last =
        HijriDate.fromGregorian(DateTime(gregorianYear, 12, 31)).year;

    final dates = <DateTime>[];
    for (var year = first; year <= last; year++) {
      final date = HijriDate.toGregorian(year, month, day);
      if (date.year == gregorianYear) dates.add(date);
    }
    return dates;
  }

  @override
  bool isEstimatedIn(int gregorianYear) =>
      !announced.containsKey(gregorianYear);

  @override
  bool operator ==(Object other) =>
      other is FixedHijri && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(month, day);
}

/// An arbitrary rule, for anything the built-in types do not express.
///
/// The escape hatch is first-class on purpose: it is what lets a host add a
/// holiday this package never anticipated without forking it. Dates returned
/// outside the requested year are discarded by the resolver, so a sloppy
/// implementation cannot corrupt the cache.
class CustomRule extends HolidayRule {
  /// Creates a rule from a function of the Gregorian year.
  const CustomRule(this.resolve);

  /// Returns the dates this rule falls on during the given Gregorian year.
  final List<DateTime> Function(int gregorianYear) resolve;

  @override
  List<DateTime> datesIn(int gregorianYear) => resolve(gregorianYear);
}
