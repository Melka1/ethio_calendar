import 'package:ethio_greg_dual_calendar/src/holidays/bahire_hasab.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/ethiopian_islamic_dates.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday_calendar.dart';
import 'package:ethio_greg_dual_calendar/src/holidays/holiday_rule.dart';

/// Ethiopia's holidays, as set by **Proclamation No. 1334/2024**.
///
/// Passed 11 June 2024 and in force from 14 August 2024, it repealed the
/// previous proclamation and its amendments, so any list built on the older
/// law is out of date.
///
/// **One entry goes beyond the researched statute text.** Ginbot 20 (Downfall
/// of the Derg, 28 May) is included as a non-working national holiday on the
/// authority of the package maintainer. It was *not* found in the English
/// transcription of 1334/2024 used to build this list — but that transcription
/// could not be checked against the primary Amharic gazette, which is a
/// glyph-encoded scan. Drop it with
/// `EthiopianHolidays.statutory.without({'et.ginbot_20'})` if you need to
/// match the proclamation text exactly.
///
/// Statutory holidays are modelled as fixed **Gregorian** dates because that
/// is how the proclamation enumerates them, and Art. 6 pins Christmas to
/// 7 January *"notwithstanding a change of date in a leap year"* — the statute
/// anticipates the Ethiopian leap-year drift and overrides it. The liturgical
/// dates, which do drift, appear among the [observances] instead.
///
/// **Historical limitation:** these entries carry no validity window, so they
/// resolve for any year. The composition of the list has changed over time
/// (Adwa was replaced by 5 May in a 1996 amendment and later restored), so
/// results before 2024 reflect today's law rather than the law then in force.
///
/// Nothing here is fixed: use [HolidayCalendar.override] to change a rule,
/// [HolidayCalendar.without] to drop one, and [HolidayCalendar.merge] to add
/// your own.
///
/// Amharic names are sourced from am.wikipedia, Ethiopian Orthodox diocese
/// publications and ENA, but like the package's Tigrinya strings they have not
/// been reviewed by a native speaker. Where no sourced name was available the
/// entry carries English only, which [Holiday.name] falls back to.
abstract final class EthiopianHolidays {
  /// The twelve non-working public holidays of Art. 4 and Art. 6, plus the two
  /// memorial holidays of Art. 5 — which are named in law but are **working**
  /// days, and so carry `isWorkFree: false`.
  static final HolidayCalendar statutory = HolidayCalendar(const [
    // ---- National holidays, Art. 4 ------------------------------------
    Holiday(
      id: 'et.enkutatash',
      rule: FixedGregorian(9, 11),
      names: {'en': 'Ethiopian New Year', 'am': 'እንቁጣጣሽ'},
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.adwa',
      rule: FixedGregorian(3, 2),
      names: {'en': 'Adwa Victory Day', 'am': 'የዓድዋ ድል በዓል'},
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.labour_day',
      rule: FixedGregorian(5, 1),
      names: {
        'en': 'International Workers\' Day',
        'am': 'ዓለም አቀፍ የሠራተኞች ቀን',
      },
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.patriots_day',
      rule: FixedGregorian(5, 5),
      names: {'en': 'Patriots\' Victory Day', 'am': 'የአርበኞች ቀን'},
      categories: {HolidayCategory.national},
    ),
    Holiday(
      id: 'et.ginbot_20',
      // Commemorates 28 May 1991, so it is a Gregorian anniversary — "Ginbot
      // 20" is the Ethiopian date of the event, used as its name the way
      // "the Fourth of July" is, rather than a rule that should drift.
      rule: FixedGregorian(5, 28),
      names: {
        'en': 'Downfall of the Derg',
        'am': 'ደርግ የወደቀበት ቀን',
      },
      categories: {HolidayCategory.national},
    ),

    // ---- Religious holidays, Art. 6 -----------------------------------
    Holiday(
      id: 'et.meskel',
      rule: FixedGregorian(9, 27),
      names: {'en': 'Meskel', 'am': 'መስቀል'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.genna',
      rule: FixedGregorian(1, 7),
      names: {'en': 'Genna', 'am': 'ገና'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.timkat',
      rule: FixedGregorian(1, 19),
      names: {'en': 'Timkat', 'am': 'ጥምቀት'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.siklet',
      rule: EthiopianMovableFeast(MovableFeast.siklet),
      names: {'en': 'Good Friday', 'am': 'ስቅለት'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.fasika',
      rule: EthiopianMovableFeast(MovableFeast.fasika),
      names: {'en': 'Fasika', 'am': 'ፋሲካ'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.eid_al_fitr',
      rule: FixedHijri(10, 1, announced: EthiopianIslamicDates.eidAlFitr),
      names: {'en': 'Eid al-Fitr', 'am': 'ዒድ አል ፈጥር'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.eid_al_adha',
      rule: FixedHijri(12, 10, announced: EthiopianIslamicDates.eidAlAdha),
      names: {'en': 'Eid al-Adha', 'am': 'አረፋ'},
      categories: {HolidayCategory.religious},
    ),
    Holiday(
      id: 'et.mawlid',
      rule: FixedHijri(3, 12, announced: EthiopianIslamicDates.mawlid),
      names: {'en': 'Mawlid', 'am': 'መውሊድ'},
      categories: {HolidayCategory.religious},
    ),

    // ---- Memorial holidays, Art. 5 — institutions stay OPEN -----------
    Holiday(
      id: 'et.martyrs_day',
      rule: FixedGregorian(2, 20),
      names: {'en': 'Ethiopian Martyrs\' Day'},
      categories: {HolidayCategory.memorial},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.national_unity_day',
      // The statute dates this 9 December, but the House of Federation and
      // ENA consistently celebrate it on the 8th, so the observed date is
      // what ships. Override this one if you need the statutory date.
      rule: FixedGregorian(12, 8),
      names: {
        'en': 'Ethiopian National Unity Day',
        'am': 'የብሔሮች፣ ብሔረሰቦችና ሕዝቦች ቀን',
      },
      categories: {HolidayCategory.memorial},
      isWorkFree: false,
    ),
  ]);

  /// Culturally and liturgically observed days that carry no statutory
  /// backing, so none of them is a day off.
  ///
  /// The fixed entries use Ethiopian dates, because unlike the statutory
  /// holidays these follow the Ethiopian calendar and their Gregorian date
  /// drifts by a day around Ethiopian leap years.
  ///
  /// Deliberately **not** included, because their dates cannot be stated
  /// reliably enough to compute: Irreecha (Oromia), Ashenda / Shadey
  /// (Tigray and Amhara) and Fichee-Chambalaalla (Sidama, which is set by
  /// astronomers each year rather than falling on a fixed date). They are
  /// major observances; they are omitted rather than guessed at. Add them
  /// with a [CustomRule] if you have authoritative dates.
  static final HolidayCalendar observances = HolidayCalendar(const [
    Holiday(
      id: 'et.demera',
      // Meskel eve — the bonfire ceremony, and when most of the public
      // celebration actually happens.
      rule: FixedEthiopian(1, 16),
      names: {'en': 'Demera', 'am': 'ደመራ'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.ketera',
      rule: FixedEthiopian(5, 10), // Timkat eve
      names: {'en': 'Ketera', 'am': 'ከተራ'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.buhe',
      rule: FixedEthiopian(12, 13),
      names: {'en': 'Buhe', 'am': 'ቡሄ'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),

    // ---- Movable feasts of the Orthodox church year -------------------
    Holiday(
      id: 'et.tsome_nenewe',
      rule: EthiopianMovableFeast(MovableFeast.tsomeNenewe),
      names: {'en': 'Nineveh Fast'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.abiy_tsome',
      rule: EthiopianMovableFeast(MovableFeast.abiyTsome),
      names: {'en': 'Great Lent begins'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.debre_zeit',
      rule: EthiopianMovableFeast(MovableFeast.debreZeit),
      names: {'en': 'Debre Zeit'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.hosanna',
      rule: EthiopianMovableFeast(MovableFeast.hosanna),
      names: {'en': 'Hosanna', 'am': 'ሆሣዕና'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.erget',
      rule: EthiopianMovableFeast(MovableFeast.erget),
      names: {'en': 'Ascension'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
    Holiday(
      id: 'et.peraklitos',
      rule: EthiopianMovableFeast(MovableFeast.peraklitos),
      names: {'en': 'Pentecost'},
      categories: {HolidayCategory.observance},
      isWorkFree: false,
    ),
  ]);

  /// [statutory] and [observances] together.
  static final HolidayCalendar all = statutory.merge(observances);
}
