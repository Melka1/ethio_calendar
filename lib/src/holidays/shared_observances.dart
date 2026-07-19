import 'package:ethio_greg_dual_calendar/src/holidays/holiday.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday_calendar.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday_rule.dart';

/// A small set of widely observed international days, for composing alongside
/// a country's own holidays.
///
/// Named *observances* rather than "international holidays" on purpose. In
/// commercial holiday APIs that phrase means multi-country coverage — hundreds
/// of jurisdictions — and this is not that. It is the handful of days that are
/// marked in many places, offered so a host does not have to retype them.
///
/// **Every entry has `isWorkFree: false`, including New Year's Day.** Whether
/// a day is a day off is a jurisdictional fact this package cannot know: 1
/// January is a public holiday in much of the world and an ordinary working
/// day in parts of it. Claiming otherwise would be asserting something false
/// for some users. Mark the ones your jurisdiction actually observes:
///
/// ```dart
/// SharedObservances.all.override([
///   SharedObservances.all.holidays
///       .firstWhere((h) => h.id == 'shared.new_year')
///       .copyWith(isWorkFree: true),
/// ]);
/// ```
///
/// Note that Ethiopia's own Labour Day (1 May) is already in
/// `EthiopianHolidays.statutory` as a statutory day off; merging both sets
/// gives that date two entries, one work-free and one not. Suppress
/// `shared.labour_day` if you are using the Ethiopian set.
abstract final class SharedObservances {
  /// The observances, none of them marked as a day off.
  static final HolidayCalendar all = HolidayCalendar(const [
    Holiday(
      id: 'shared.new_year',
      rule: FixedGregorian(1, 1),
      names: {'en': "New Year's Day"},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'shared.womens_day',
      rule: FixedGregorian(3, 8),
      names: {'en': "International Women's Day"},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'shared.labour_day',
      rule: FixedGregorian(5, 1),
      names: {'en': 'International Workers\' Day'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'shared.peace_day',
      rule: FixedGregorian(9, 21),
      names: {'en': 'International Day of Peace'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'shared.human_rights_day',
      rule: FixedGregorian(12, 10),
      names: {'en': 'Human Rights Day'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'shared.christmas',
      // 25 December — the Gregorian date. Ethiopian Christmas is Genna, a
      // separate holiday on 7 January; see `EthiopianHolidays`.
      rule: FixedGregorian(12, 25),
      names: {'en': 'Christmas Day'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
  ]);
}
