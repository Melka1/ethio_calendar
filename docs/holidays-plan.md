# Holidays — implementation plan

Status: **design, not yet implemented.** Phase 0 (open questions) must close before
any code lands, because the unresolved items change stored data, not just plumbing.

## Goal

Add holidays to `ethio_greg_dual_calendar`: a complete, sourced Ethiopian set plus a
small shared set, resolved through an extensible rule engine, surfaced both as a data
API and as native `MonthCalendar` rendering.

Scope decisions already taken:

- **Ethiopia + a small shared set.** Not multi-country. The rule engine is built so a
  country pack can be added later, by us or by a user, without forking.
- **Native widget rendering + data API.** Consistent with how the package already
  handles today / selected / weekend / outside days.

## Why not just use an existing package

Nothing on pub.dev fills this. `world_holidays` is a static dataset (10 countries, no
Ethiopia, hard-expires after 2026). `holiday_event_api` needs network + an API key.
`abushakir` does compute Bahre Hasab, but as a closed function list — no user
extension, no override, no region scoping, no dual-calendar holiday model. There is a
real gap here.

---

## Architecture

### 1. Rule engine — sealed classes

Dart 3 sealed classes are the main advantage over the prior art: python-holidays uses
magic method names (`_add_holiday_3rd_mon_of_jan`), date-holidays parses English-like
strings. Both lose compile-time safety. We get exhaustive `switch` instead.

```dart
sealed class HolidayRule {
  /// Every Gregorian date this rule falls on during [gregorianYear].
  List<DateTime> datesIn(int gregorianYear);
}
```

Subtypes: `FixedGregorian`, `FixedEthiopian`, `NthWeekdayOfMonth`, `BahireHasab`
(tewsak offset), `HijriDate`, `CustomRule(List<DateTime> Function(int year))`.

**Returning a list, not a single date, is the load-bearing decision.** It handles three
awkward cases with no special-casing:

| Case | Why a single date fails |
|---|---|
| Fixed Ethiopian date | An EC year straddles two Gregorian years; you test candidates from both and keep those landing in the target year. |
| Hijri date | The lunar year is ~354 days, so a Hijri date can legitimately occur **twice** in one Gregorian year. |
| Validity windows | A rule returns **zero** dates outside its `validFrom`/`validTo`. |

`CustomRule` is the escape hatch, and it is first-class rather than an afterthought —
it is what lets a user express anything we did not anticipate without forking.

### 2. Why `FixedEthiopian` is not optional

Verified by running the repo's own converter ([ethiopian_date.dart](../lib/src/ethiopian_date.dart),
epoch `1723856`). Ethiopian-fixed dates drift against Gregorian in **two distinct
patterns**:

- Dates **before** Gregorian Feb 29 (Meskerem–Tir) shift to the later Gregorian day for
  **two consecutive** EC years — the leap year and the one after.
- Dates **after** Feb 29 (Yekatit–Ginbot) shift for only **one year in four**, because
  the Gregorian leap day absorbs the offset.

So storing "Genna = January 7" is wrong in a substantial fraction of years; storing
`Tahsas 29` is always right. Conversely, Miyazia 23 lands on May 2 in EC2016 and EC2020,
while Labour Day is universally May 1 — proving Labour Day **must** be `FixedGregorian`.
Rule type is therefore a real modeling decision per holiday, not a formality.

### 3. Holiday model

```dart
class Holiday {
  final String id;                  // stable, non-localized: 'et.enkutatash'
  final HolidayRule rule;
  final Map<String, String> names;  // {'en': ..., 'am': ..., 'om': ..., 'ti': ...}
  final Set<HolidayCategory> categories;
  final bool isWorkFree;            // NOT derivable from category — see below
  final bool isEstimated;           // moon-sighting dates
  final Set<String>? regions;       // null = nationwide
  final int? validFrom, validTo;
}
```

Four points, each fixing a documented failure in the prior art:

1. **Stable `id`, not display name.** python-holidays' override story is
   `pop_named("New Year's Day")` — string matching against a *localized* name. It is
   their most-complained-about fragility. Overriding by ID fixes it outright.
2. **`isWorkFree` separate from `categories`.** Proclamation 1334/2024 has memorial
   holidays (Martyrs' Day, Nations & Nationalities Day) where institutions stay
   **open**. Nager.Date conflated these and filed it as a bug (#263). Do not repeat it.
3. **`categories` is a set.** A day can be both religious and public.
4. **`validFrom`/`validTo`.** Non-negotiable: 1334/2024 *superseded* 29/1996, so the
   official list demonstrably changes over time.

### 4. Observance shift as a decorator

"If it falls on a Sunday, observe Monday" wraps a rule rather than being a flag on every
rule type — it composes, a bool does not. **Ethiopia needs none of this** (1334/2024
contains no weekend-substitution or bridge-day provision), but other country packs will,
and retrofitting it later would be breaking.

### 5. Resolver and caching

`MonthCalendar` will call the lookup per day cell per rebuild — ~42 calls, re-run on
every page swipe. Cold resolution there would jank the swipe animation we just tuned.

- Lazy **per-year** populate into `Map<DateTime, List<Holiday>>`, then O(1) reads.
- Normalize keys to date-only; mismatched `DateTime`s are the classic `table_calendar`
  bug (it is why `isSameDay` exists).
- Prefetch year ±1 so month-boundary scrolling never hits a cold populate.
- Immutable and `const`-constructible so users hoist it out of `build()`.

### 6. Localization — separate from `CalendarL10n`

Holiday names will **not** go into [`CalendarL10n`](../lib/src/l10n/calendar_l10n.dart).
It is a const class hosts construct themselves; adding required holiday fields is a
breaking change and would force anyone with a custom locale to supply dozens of strings.

Instead, inline `Map<String, String>` on each `Holiday` (date-holidays' approach) with an
English fallback chain. Translations sit next to the rule — one PR adds a language — and
a partial translation degrades gracefully instead of failing to compile.

### 7. Widget integration

- `CalendarStyle`: `holidayTextStyle`, `holidayDecoration`.
- `CalendarBuilders`: `holidayBuilder`.
- Resolution order: `outside` → `prioritized` → `today` → `selected` → `holiday` →
  `weekend` → `default`.
- Expose `holidaysOn(day) → List<Holiday>` as well as a predicate. `table_calendar`'s
  `holidayPredicate` carries no payload, so showing a holiday's *name* forces a second
  lookup inside a builder. Ship both.

### 8. Naming: avoid "international holidays"

In library prior art that phrase means a *reusable mixin* of globally shared days; in
commercial APIs it means 200-country coverage. Users will read the second and be
disappointed. Name it `SharedObservances` and say what it is.

---

## Verified data

**Tewsak — offsets from Nineveh Monday** (Bahre Hasab). Every one lands on its required
weekday, and mod-30 forms from a second source agree.

| Feast | From Nineveh | From Fasika | Weekday |
|---|---|---|---|
| Tsome Nenewe | 0 | −69 | Mon |
| Abiy Tsom (Great Lent) | 14 | −55 | Mon |
| Debre Zeit | 41 | **−28** | Sun |
| Hosanna | 62 | −7 | Sun |
| Siklet (Good Friday) | 67 | −2 | Fri |
| Fasika | 69 | 0 | Sun |
| Erget (Ascension) | 108 | +39 | Thu |
| Peraklitos (Pentecost) | 118 | +49 | Sun |

Store offsets **from Nineveh** (all small positive ints) — that is the source system's
own framing and it is what prevents the −28/−41 sign error. Derive Fasika = Nineveh + 69.
Great Lent is **55 days** (not 40/46), and the EOTC has **no Ash Wednesday**.

**Fasika** matches Eastern Orthodox Pascha for 2023–27 (Apr 16, May 5, Apr 20, Apr 12,
May 2). Both derive from the Julian Paschalion. Absence of observed divergence is not
proof of identity — cross-check a Bahre Hasab implementation against Meeus's Julian
algorithm across 1900–2100 before asserting equivalence in code. 2025 (Western and
Orthodox Easter coincide on Apr 20) is a good edge case.

**Proclamation 1334/2024** — religious, institutions closed: Meskel, Genna, Timkat,
Siklet, Fasika, Mawlid, Eid al-Fitr, Eid al-Adha. National, closed: Enkutatash, Adwa,
Workers' Day, Patriots' Day. Memorial, institutions **open**: Martyrs' Day (Feb 20),
Nations & Nationalities Day (Dec 9). Demera and Ketera are culturally major but are
**not** statutory — carry as observances with `isWorkFree: false`.

### Islamic holidays — do not compute them

Three are official (Mawlid, Eid al-Fitr, Eid al-Adha), each one day, and Art. 6(9)
closes institutions for **everyone**, not only Muslims — the text is institution-scoped
with no adherent carve-out.

Hijri rules: **Eid al-Fitr = 1 Shawwal**, **Mawlid = 12 Rabi' al-Awwal** (Sunni
reckoning; Ethiopia does not use the Shia 17th), **Eid al-Adha = 10 Dhu al-Hijja**. That
last one settles the Arafa question: the holiday is *called* "Arafa"/"Arefa" locally but
falls on the **10th, not the 9th** — ENA's 2025 coverage puts the Day of Arafah on Jun 5
and the Ethiopian holiday on Jun 6, the day after. The name is vernacular, not a rule.

Tabular (Kuwaiti civil) arithmetic was computed and checked against Ethiopian primary
reporting:

| Holiday | Year | Observed in Ethiopia | Tabular | Δ |
|---|---|---|---|---|
| Eid al-Fitr | 2023 | Apr 21 | Apr 22 | −1 |
| Eid al-Fitr | 2024 | Apr 10 | Apr 10 | 0 |
| Eid al-Fitr | 2025 | Mar 30 | Mar 31 | −1 |
| Eid al-Fitr | 2026 | Mar 20 | Mar 20 | 0 |
| Eid al-Adha | 2023 | Jun 28 | Jun 29 | −1 |
| Eid al-Adha | 2024 | Jun 16 | Jun 17 | −1 |
| Eid al-Adha | 2025 | Jun 6 | Jun 7 | −1 |
| Eid al-Adha | 2026 | May 27 | May 27 | 0 |
| Mawlid | 2024 | Sep 15 | Sep 16 | −1 |
| Mawlid | 2025 | Sep 4 | Sep 5 | −1 |

**Deviation is 0 or −1, never +1** — tabular systematically runs early-or-equal, and is
wrong roughly 70% of the time. So: ship the **observed table as the source of truth**,
fall back to computation only outside its range, and always flag computed dates
`isEstimated: true`. Ethiopia's observed dates matched Umm al-Qura in all 11 checked
observations, so Umm al-Qura is the better fallback than tabular arithmetic.

The announcing authority is the Ethiopian Islamic Affairs Supreme Council (EIASC /
Majlis). The proclamation names the holidays but is **silent on how dates are set** — no
sighting authority, no computational rule. That legal gap is precisely why a library
must not present a computed Islamic date as authoritative.

> **Do not seed from holiday aggregator sites.** Office Holidays disagrees with Ethiopian
> primary reporting in **5 of 8** Eid entries, always one day late — it appears to publish
> tabular computations rather than observed dates. Seed from ENA / EBC / Borkena reporting.

---

## Open questions — must close before coding

These change stored data, so they gate Phase 1.

1. **Genna: Tahsas 28 or 29?** Drives Jan 7 vs Jan 8. Our converter puts Tahsas 29 in
   EC2016 at Jan 8, yet the proclamation and common practice say Jan 7 — which suggests
   Genna may be Tahsas 28. Unresolved and directly user-visible.
2. **Are the civil holidays Ethiopian-fixed or Gregorian-fixed?** 1334/2024 enumerates
   *Gregorian* dates (Adwa = Mar 2), but Yekatit 23 is Mar 3 in ~1 year in 4. Which does
   the government actually observe in those years? Highest-value open question.
3. **Is Ginbot 20 (Downfall of the Derg) still official?** It does not appear in the
   1334/2024 list we recovered. Needs confirming against the primary text.
4. **Amharic / Ge'ez holiday strings.** None are written yet — deliberately. Unverified
   Ge'ez rendered in a UI is worse than an English fallback. Needs a native speaker,
   same caveat the repo already carries for Tigrinya.
5. *(Minor, does not gate Phase 1.)* **Mawlid 2025** — EBC (state media) gives Thu Sep 4;
   Office Holidays gives Fri Sep 5. EBC is weighted higher and fits the Umm al-Qura
   pattern, but this single row of the seed table is less certain than the rest.

**Resolved during research:** Arafa is 10 Dhu al-Hijja, not 9 — see above.

---

## Phasing

| Phase | Work | Gate |
|---|---|---|
| 0 | Close open questions above; primary-source the proclamation text | Blocks all coding |
| 1 | Core model, sealed rules, `FixedGregorian` + `FixedEthiopian`, resolver + cache | Golden tests incl. leap-year drift |
| 2 | Bahre Hasab (Nineveh anchor) + movable feasts | Cross-check vs `abushakir` 1900–2100 |
| 3 | Hijri: **announced-date table as source of truth** (2023–26 seeded), Umm al-Qura fallback, `isEstimated` on computed dates | Table rows cite primary reporting |
| 4 | Ethiopian dataset per 1334/2024; `SharedObservances` | Every entry cites the proclamation |
| 5 | `HolidayL10n`, en first; am/om/ti behind native review | — |
| 6 | Widget: styles, builder, resolution order, `holidaysOn` | Swipe stays smooth |
| 7 | Docs, example app, CHANGELOG | — |

## Risks

- **Wrong dates shipped.** The dominant risk — a plausible-looking wrong date is worse
  than a missing feature. Mitigated by golden tests, primary sourcing, and Phase 0.
- **Jank.** Per-cell lookup during swipes; mitigated by the warm-cache design.
- **API growth.** Holidays stay opt-in — the default config carries an empty set, so
  existing users see no behavior change.

## Sources

- [Proclamation No. 1334/2024 (full text)](https://www.metaappz.com/References/ethiopian_laws/federal/pr_1334_2024/en/txt) ·
  [commentary](https://dmethiolawyers.com/the-new-public-holidays-proclamation/)
- [Bahre Hasab](https://en.wikipedia.org/wiki/Bahre_Hasab) ·
  [EOTC Bahire Hasab](https://www.eotc-ma.com/post/bahire-hasab-the-ethiopian-calendar) ·
  [Debre Zeit](https://eotcmk.org/e/debre-zeit-the-5th-sunday-of-the-great-lent/)
- [Fasika dates](https://www.timeanddate.com/holidays/ethiopia/easter-sunday)
- Islamic observed dates (primary reporting): ENA
  [2024 Fitr](https://www.ena.et/web/eng/w/eng_4279624) ·
  [2025 Fitr](https://www.ena.et/web/eng/w/eng_6283620) ·
  [2023 Adha](https://www.ena.et/web/eng/w/eng_2984114) ·
  [2024 Adha](https://www.ena.et/web/eng/w/eng_4612059) ·
  [2025 Adha](https://www.ena.et/web/eng/w/eng_6725427) ·
  [2026 Adha](https://www.ena.et/web/eng/w/eng_8925608) ·
  [EBC 2025 Mawlid](https://www.ebc.et/english/Home/NewsDetails?NewsId=1187) ·
  [Borkena 2026 Fitr](https://borkena.com/2026/03/20/ethiopia-eid-al-fitr-the-1447th-eid-al-fitr-celebrated-across-ethiopia/)
- [Public holidays in Ethiopia](https://en.wikipedia.org/wiki/Public_holidays_in_Ethiopia)
- Prior art: [python-holidays](https://github.com/vacanza/holidays/) ·
  [date-holidays](https://github.com/commenthol/date-holidays) ·
  [Nager.Date](https://github.com/nager/Nager.Date) ·
  [table_calendar](https://pub.dev/packages/table_calendar) ·
  [abushakir](https://github.com/Nabute/Abushakir)
</content>
</invoke>
