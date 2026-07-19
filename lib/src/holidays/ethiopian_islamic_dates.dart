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
abstract final class EthiopianIslamicDates {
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
    2020: (7, 31), // corroborated only by an aggregator
    2021: (7, 20),
    2022: (7, 9),
    2023: (6, 28),
    2024: (6, 16),
    2025: (6, 6),
    2026: (5, 27),
  };

  /// Mawlid (12 Rabiʿ al-Awwal), the Sunni reckoning Ethiopia uses.
  static const Map<int, (int month, int day)> mawlid = {
    2020: (10, 29), // corroborated only by an aggregator
    2021: (10, 18), // ditto
    2022: (10, 8), // ditto
    2023: (9, 27),
    2024: (9, 15),
    2025: (9, 4),
    // 2026 is deliberately absent: it falls in late August 2026 and had not
    // been announced when this table was written, so it is left to
    // computation and flagged estimated rather than guessed at here.
  };
}
