/// A movable feast of the Ethiopian Orthodox church year, carrying its
/// *tewsak* — the number of days after Nineveh Monday on which it falls.
///
/// Offsets are stored from Nineveh rather than from Fasika because that is how
/// the source system (Bahre Hasab) frames them: every tewsak is then a small
/// positive number, and the sign confusion that makes [debreZeit] look like
/// Fasika − 41 (its tewsak) instead of Fasika − 28 (its actual offset) cannot
/// arise.
enum MovableFeast {
  /// Nineveh fast, the anchor of the whole cycle. Falls on a Monday.
  tsomeNenewe(0),

  /// Great Lent begins. A Monday — the Ethiopian Orthodox church has no Ash
  /// Wednesday, and Lent runs 55 days, not the Western 40 or 46.
  abiyTsome(14),

  /// Mid-Lent Sunday. Fasika − 28.
  debreZeit(41),

  /// Palm Sunday. Fasika − 7.
  hosanna(62),

  /// Good Friday. Fasika − 2, and an official public holiday.
  siklet(67),

  /// Easter. Also called Tinsae, and an official public holiday.
  fasika(69),

  /// Ascension. Fasika + 39 — the fortieth day counting Fasika itself as the
  /// first. Falls on a Thursday.
  erget(108),

  /// Pentecost. Fasika + 49, a Sunday.
  peraklitos(118),

  /// Apostles' fast begins, on the Monday after Pentecost.
  ///
  /// Only the start is movable: the fast ends on a *fixed* date (4 Hamlē), so
  /// its length varies year to year. Model the end separately rather than
  /// assuming a fixed span.
  tsomeHawaryat(119);

  const MovableFeast(this.tewsak);

  /// Days after Nineveh Monday.
  final int tewsak;

  /// Days relative to Fasika — negative before, positive after.
  int get offsetFromFasika => tewsak - MovableFeast.fasika.tewsak;
}

/// Dates of the Ethiopian Orthodox movable feasts.
///
/// Fasika is computed with the Julian (Alexandrian) computus, which the
/// Ethiopian, Coptic, Eritrean and Eastern Orthodox churches share — so any
/// Orthodox Easter table is a valid cross-reference. Verified against three
/// independent sources across 2015–2035 with no disagreements.
///
/// The church formally derives the date through Bahre Hasab rather than by
/// running the computus. The two agree across every year tested; if a native
/// Bahre Hasab implementation is ever added, regression-test it against these
/// results rather than assuming the equivalence holds.
abstract final class BahireHasab {
  /// Ethiopian Orthodox Easter for [gregorianYear], as a Gregorian date.
  static DateTime fasika(int gregorianYear) {
    // Meeus's Julian algorithm — yields a date in the *Julian* calendar.
    final a = gregorianYear % 4;
    final b = gregorianYear % 7;
    final c = gregorianYear % 19;
    final d = (19 * c + 15) % 30;
    final e = (2 * a + 4 * b - d + 34) % 7;
    final month = (d + e + 114) ~/ 31; // 3 = March, 4 = April
    final day = (d + e + 114) % 31 + 1;

    // Shift Julian to Gregorian: 13 days for all of 1900-2099, 14 for the
    // next century. Julian Easter always falls 22 March - 25 April, never
    // near a century's 1 March transition, so the century bucket is
    // unambiguous. DateTime normalizes the day overflow.
    final century = gregorianYear ~/ 100;
    return DateTime(gregorianYear, month, day + century - century ~/ 4 - 2);
  }

  /// Nineveh Monday for [gregorianYear] — the anchor the tewsak count from.
  static DateTime nineveh(int gregorianYear) =>
      _shift(fasika(gregorianYear), -MovableFeast.fasika.tewsak);

  /// The date [feast] falls on in [gregorianYear].
  static DateTime dateOf(MovableFeast feast, int gregorianYear) =>
      _shift(nineveh(gregorianYear), feast.tewsak);

  /// Adds [days], normalizing through [DateTime] rather than [Duration] so a
  /// daylight-saving transition cannot shift the result off its calendar day.
  static DateTime _shift(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);
}
