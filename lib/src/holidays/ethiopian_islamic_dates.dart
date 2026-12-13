/// Confirmed Gregorian dates of Ethiopia's Islamic public holidays, keyed by
/// Gregorian year.
///
/// Ethiopia's Eids and Mawlid are fixed by crescent sighting and announced by
/// the Islamic Affairs Supreme Council; Proclamation 1334/2024 names the
/// holidays but is silent on how their dates are set. No algorithm is
/// therefore authoritative, and these observed dates take precedence over any
/// computation.
///
/// Sourced from Ethiopian primary reporting (ENA, EBC, Borkena). Two caveats
/// worth knowing:
///
/// - **Do not top this up from holiday aggregator sites.** `officeholidays.com`
///   and `holidays-info.com` are systematically a day late for Ethiopia,
///   apparently publishing tabular computations rather than observed dates.
/// - Ethiopia has matched the Umm al-Qura (Saudi) date in every verifiable
///   year, so where future estimates disagree, the **earlier** date is the
///   better guess. The widespread "local sighting means a day later"
///   assumption holds for South Asia and Morocco but not here.
///
/// Values are `(month, day)` — the year is already the key, so storing it
/// twice would only invite the two disagreeing. Years absent from these maps
/// fall back to tabular computation and are flagged estimated. Extend them as
/// dates are announced.
///
/// **Only past dates belong here.** A year is added once the holiday has
/// actually been observed and reported, never in advance from a predicted
/// calendar — a future "confirmed" date would clear `Holiday.isEstimated` on
/// what is still a guess.
abstract final class EthiopianIslamicDates {
  /// The day these tables were last checked against Ethiopian reporting.
  ///
  /// Every holiday that fell before this date is in the tables, and none after
  /// it is; a test enforces both. Review the tables and bump this as part of
  /// every release, so the test can catch a holiday that was never added.
  ///
  /// Hosts can use it too: a year after this date is estimated for every
  /// Islamic holiday, so a UI may want to say so.
  static final DateTime reviewedThrough = DateTime(2026, 12, 13);

  /// Eid al-Fitr (1 Shawwal).
  static const Map<int, (int month, int day)> eidAlFitr = {
    2020: (5, 24),
    2021: (5, 13),
    2022: (5, 2),
    2023: (4, 21),
    2024: (4, 10),
    2025: (3, 30),
    2026: (3, 20),
  };

  /// Eid al-Adha (10 Dhu al-Hijjah), known in Ethiopia as Arafa.
  ///
  /// The vernacular name points at the Day of Arafah, which is the 9th — but
  /// the holiday itself is the 10th. Ethiopian reporting for 2025 puts Arafah
  /// on 5 June and the holiday on 6 June, the day after.
  ///
  /// Religious observance runs four days; the dates here are day one, which is
  /// the statutory holiday.
  static const Map<int, (int month, int day)> eidAlAdha = {
    2020: (7, 31),
    2021: (7, 20),
    2022: (7, 9),
    2023: (6, 28),
    2024: (6, 16),
    2025: (6, 6),
    2026: (5, 27),
  };

  /// Mawlid (12 Rabiʿ al-Awwal), the Sunni reckoning Ethiopia uses.
  static const Map<int, (int month, int day)> mawlid = {
    2020: (10, 29),
    2021: (10, 18),
    2022: (10, 8), // Fana Broadcasting; ENA has no surviving report
    2023: (9, 27),
    2024: (9, 15),
    2025: (9, 4),
    2026: (8, 25), // Addis Media Network
  };
}
