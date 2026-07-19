import 'package:ethio_greg_dual_calendar/src/holidays/holiday_rule.dart';

/// What kind of day a [Holiday] is.
///
/// A holiday can carry more than one — a day is often both religious and
/// nationally recognized — so these are held in a set rather than picked one
/// of. None of them implies a day off: see [Holiday.isWorkFree].
enum HolidayCategory {
  /// Recognized nationally by statute, e.g. Adwa Victory Day.
  national,

  /// Religious in origin, e.g. Meskel, Eid al-Fitr.
  religious,

  /// Named in law but observed as a working day, e.g. Ethiopian Martyrs' Day.
  memorial,

  /// Culturally observed without statutory backing, e.g. Demera, Irreecha.
  observance,
}

/// One holiday: a stable identity, a [HolidayRule] saying when it falls, and
/// the metadata a UI needs to render it.
///
/// Identity is the non-localized [id], never the display name. Overriding or
/// suppressing a built-in holiday therefore keeps working when a translation
/// is added or a name is reworded — matching on display strings is the
/// best-known fragility in libraries of this kind.
class Holiday {
  /// Creates a holiday.
  const Holiday({
    required this.id,
    required this.rule,
    required this.names,
    this.categories = const {HolidayCategory.national},
    this.isWorkFree = true,
    this.isEstimated = false,
    this.regions,
    this.validFrom,
    this.validTo,
  });

  /// Stable, non-localized identifier, e.g. `et.enkutatash`. This is what
  /// overrides and suppressions match on.
  final String id;

  /// When the holiday falls.
  final HolidayRule rule;

  /// Display names by language code, e.g. `{'en': 'Meskel', 'am': 'መስቀል'}`.
  /// Resolved through [name], which falls back to English then to [id], so a
  /// partial translation degrades instead of failing.
  final Map<String, String> names;

  /// What kind of day this is. Does not determine [isWorkFree].
  final Set<HolidayCategory> categories;

  /// Whether institutions close — i.e. whether it is actually a day off.
  ///
  /// Deliberately independent of [categories]. Ethiopia's Proclamation
  /// 1334/2024 names memorial holidays (Martyrs' Day, National Unity Day) on
  /// which institutions stay **open**, so "is a holiday" and "is a day off"
  /// are genuinely different questions. Collapsing them is a documented bug in
  /// other holiday libraries.
  final bool isWorkFree;

  /// Whether the date is computed rather than confirmed.
  ///
  /// Set for dates that are announced rather than derived — the Islamic
  /// holidays are fixed by moon sighting, so any computed date is provisional
  /// and a UI should be free to mark it as such.
  final bool isEstimated;

  /// Regions observing this holiday, or null for nationwide.
  ///
  /// Ethiopia's proclamation delegates no holiday-declaring power to regional
  /// states, so its statutory holidays are all nationwide; this exists for
  /// regional *observances* (Irreecha, Ashenda, Fichee-Chambalaalla) and for
  /// country packs where subdivisions matter.
  final Set<String>? regions;

  /// First Gregorian year the holiday applies to, or null for unbounded.
  ///
  /// Holiday lists change: 1334/2024 superseded the previous proclamation and
  /// dropped a holiday outright, so a model without validity windows cannot
  /// state history correctly.
  final int? validFrom;

  /// Last Gregorian year the holiday applies to, or null for unbounded.
  final int? validTo;

  /// The display name for [languageCode], falling back to English, then [id].
  String name([String languageCode = 'en']) =>
      names[languageCode] ?? names['en'] ?? id;

  /// Whether this holiday applies in [gregorianYear] at all.
  bool appliesIn(int gregorianYear) =>
      (validFrom == null || gregorianYear >= validFrom!) &&
      (validTo == null || gregorianYear <= validTo!);

  /// Whether this holiday is observed in [region]; nationwide holidays are
  /// observed everywhere, including when [region] is null.
  bool appliesInRegion(String? region) =>
      regions == null || (region != null && regions!.contains(region));

  /// Every Gregorian date this holiday falls on during [gregorianYear],
  /// empty outside its validity window.
  List<DateTime> datesIn(int gregorianYear) =>
      appliesIn(gregorianYear) ? rule.datesIn(gregorianYear) : const [];

  /// A copy with the given fields replaced.
  Holiday copyWith({
    String? id,
    HolidayRule? rule,
    Map<String, String>? names,
    Set<HolidayCategory>? categories,
    bool? isWorkFree,
    bool? isEstimated,
    Set<String>? regions,
    int? validFrom,
    int? validTo,
  }) {
    return Holiday(
      id: id ?? this.id,
      rule: rule ?? this.rule,
      names: names ?? this.names,
      categories: categories ?? this.categories,
      isWorkFree: isWorkFree ?? this.isWorkFree,
      isEstimated: isEstimated ?? this.isEstimated,
      regions: regions ?? this.regions,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
    );
  }

  @override
  String toString() => 'Holiday($id)';
}
