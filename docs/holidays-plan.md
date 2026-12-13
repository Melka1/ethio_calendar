# Holidays — implementation plan

Status: **complete.** All phases implemented and tested. The one outstanding item is
native-speaker review of the Amharic holiday names, which should happen before a
release advertising holiday support.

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

### 2. The statutory date and the liturgical date are not the same thing

This is the subtlest part of the domain, and getting it backwards is easy.

Verified by running the repo's own converter ([ethiopian_date.dart](../lib/src/ethiopian_date.dart),
epoch `1723856`): Ethiopian-fixed dates drift against Gregorian in **two distinct
patterns** — dates **before** Gregorian Feb 29 (Meskerem–Tir) shift to the later
Gregorian day for **two consecutive** EC years, while dates **after** Feb 29
(Yekatit–Ginbot) shift for only **one year in four**, because the Gregorian leap day
absorbs the offset.

The tempting conclusion is "so store Genna as Tahsas 29, never as Jan 7." **That is
wrong for the public holiday.** Proclamation 1334/2024 Art. 6 fixes Christmas to
January 7 *"notwithstanding a change of date in a leap year"* — the statute anticipates
the drift and explicitly overrides it. Every statutory holiday in the proclamation is
enumerated as a **fixed Gregorian date**. Offices close on Jan 7 whatever the Ethiopian
calendar says.

So the package needs **both rule types, for different things**:

| | Rule | Example |
|---|---|---|
| Statutory public holiday — when offices close | `FixedGregorian` | Genna = Jan 7, always |
| Liturgical / cultural observance — when it is actually celebrated | `FixedEthiopian` | Tahsas 29; Demera = Meskerem 16 |

These **diverge in roughly one year in four**, and that divergence is real, not a bug to
paper over. A holiday model that can only express one of them is wrong for the other.
Note also the independent confirmation from the other direction: Miyazia 23 lands on
May 2 in EC2016 and EC2020 while Labour Day is universally May 1 — so Labour Day is
`FixedGregorian` too, provable by arithmetic alone.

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

### Fasika — implementable spec

Ethiopian, Coptic, Eritrean and Eastern Orthodox Easter all share the Julian
(Alexandrian) computus, so any Orthodox Easter table is a valid cross-reference.

**Step 1 — Meeus's Julian algorithm.** Input Gregorian year `Y`, output a *Julian* date:

```
a = Y mod 4;  b = Y mod 7;  c = Y mod 19
d = (19c + 15) mod 30
e = (2a + 4b - d + 34) mod 7
month = (d + e + 114) ~/ 31        // 3 = March, 4 = April
day   = ((d + e + 114) % 31) + 1
```

**Step 2 — shift Julian to Gregorian** by `offset = C - C~/4 - 2` where `C = Y ~/ 100`.
That is **13 for all of 1900–2099**; the formula costs nothing and stays century-correct.
The usual leap-boundary caveat does not bite — Julian Easter always falls 22 Mar–25 Apr,
never near a century's 1 March transition.

Verified against three independent sources across 2015–2035 with zero disagreements.
Test vectors: 2023 Apr 16, 2024 May 5, 2025 Apr 20, 2026 Apr 12, 2027 May 2, 2028 Apr 16,
2029 **Apr 8**, 2030 Apr 28.

> **Trap:** several sources list 2029 as April 6 — that is a **Friday** and therefore
> impossible. Assert every computed Fasika is a Sunday in tests; it catches bad seed data
> for free.

Caveat: the church formally derives Fasika via **Bahire Hasab**, not by running the
Julian computus. They agree across the tested range, but if Bahire Hasab is ever
implemented natively, regression-test it against the table rather than assuming
equivalence.

Two counting notes: **Erget is +39** (the 40th day counting Fasika itself as day 1), and
**Tsome Hawaryat has variable length** — it starts at +50 but ends on a *fixed* date
(4 Hamle / 5 Jul), so model it as start-offset plus fixed end, not a fixed span.
**Tsome Dihnet is not Easter-relative** at all (it is the year-round Wednesday/Friday
fast, suspended for 50 days after Fasika) — keep it out of the movable table.

### Hijri — implementable spec

Tabular ("Kuwaiti", type IIa) civil calendar. Leap years are cycle positions
2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29; odd months 30 days, even 29, plus a 30th day in
month 12 in leap years. 30-year cycle = 10,631 days.

```
// Hijri -> JDN
JDN = d + ((59*(m-1) + 1) ~/ 2) + (y-1)*354 + ((3 + 11*y) ~/ 30) + 1948439
```

Use integer arithmetic throughout — `(59*(m-1)+1) ~/ 2` replaces `ceil(29.5*(m-1))` and
avoids float drift. **Epoch matters:** JDN 1948440 is the *civil* epoch (1 Muharram 1 AH
= 19 Jul 622 Gregorian); the *astronomical* epoch 1948439 shifts every date by one day.
Round-tripping JDN→Hijri→JDN over ~1,100 years showed zero mismatches.

### Proclamation No. 1334/2024 — the authoritative list

Passed 11 Jun 2024, in force 14 Aug 2024. Art. 19 repeals Proc. 16/1975 as amended
(the statutory text cites **29/1995**; secondary commentary says 29/1996 — an E.C./G.C.
artifact, prefer the statute). Any list built on the older proclamations is out of date.

**12 non-working public holidays.** National (Art. 4): Enkutatash Sep 11, Adwa Mar 2,
Workers' Day May 1, Patriots' Day May 5. Religious (Art. 6): Meskel Sep 27, Genna Jan 7,
Timkat Jan 19, Siklet, Fasika, Eid al-Fitr, Eid al-Adha, Mawlid. Institutions close and
these are salaried; essential services (health, utilities, security, transport) continue.

**Memorial holidays — institutions stay OPEN (Art. 5):** Martyrs' Day Feb 20, and
Ethiopian National Unity Day Dec 9 (the renamed Nations & Nationalities Day). This is
the trap: legally named holidays that are not days off. It is why `isWorkFree` must be
its own field.

**Ginbot 20 / Downfall of the Derg (28 May):** not found in the transcription of
1334/2024, and pre-2024 commentary called it "celebrated unofficially but lacks legal
proclamation." It nonetheless **ships as a non-working national holiday**, on the
maintainer's authority — the transcription could not be verified against the primary
Amharic gazette, and lived practice is evidence the sourcing could not reach. Hosts
needing strict statute conformance drop it by id.

**No regional delegation.** The proclamation applies throughout Ethiopia and contains no
article empowering regional states to declare holidays. So Irreecha (Oromia),
Ashenda/Shadey (Tigray/Amhara), and Fichee-Chambalaalla (Sidama, UNESCO-inscribed) have
no federal statutory basis — ship them as regionally-scoped observances with
`isWorkFree: false`, which is exactly what the `regions` field is for. Demera, Ketera and
Buhe likewise: culturally major, not statutory.

> Sourcing caveat: the Negarit Gazeta scan is glyph-encoded Amharic with no ToUnicode
> map, so article text could not be checked against the primary PDF. The detail above
> rests on the metaappz English transcription corroborated by two independent law-firm
> summaries. **ethiopianlaw.com is unreliable** — it contradicts the statute on three
> points (Patriots' Day as Apr 6, includes Derg Downfall, calls Dec 8 "Constitution
> Day"). Do not use it.

### Islamic holidays — do not compute them

Three are official (Mawlid, Eid al-Fitr, Eid al-Adha), each one day, and Art. 6(9)
closes institutions for **everyone**, not only Muslims — the text is institution-scoped
with no adherent carve-out.

Hijri rules: **Eid al-Fitr = 1 Shawwal**, **Mawlid = 12 Rabi' al-Awwal** (Sunni
reckoning; Ethiopia does not use the Shia 17th), **Eid al-Adha = 10 Dhu al-Hijja**. That
last one settles the Arafa question: the holiday is *called* "Arafa"/"Arefa" locally but
falls on the **10th, not the 9th** — ENA's 2025 coverage puts the Day of Arafah on Jun 5
and the Ethiopian holiday on Jun 6, the day after. The name is vernacular, not a rule.

Tabular (Kuwaiti civil) arithmetic was computed and checked against 20 confirmed
Ethiopian observed dates, 2020-2026:

| delta (tabular − observed) | count |
|---|---|
| 0 days | 10 / 20 |
| **+1 day (tabular late)** | 10 / 20 |
| −1, or ±2 | **0** |

**Tabular is never early and never off by more than one day** against Ethiopia — exactly
right half the time, one day late the other half. Subtracting a constant will not fix it:
the bias is +0.5 d and the error is genuinely bimodal. (Two research passes described
this in opposite directions; their underlying tables agreed, one had simply inverted its
sign convention. The direction above is the one both tables actually support.)

Observed Ethiopian dates, from ENA / Fana / EBC / Borkena:

| Year | Eid al-Fitr | Eid al-Adha | Mawlid |
|---|---|---|---|
| 2020 | May 24 | Jul 31 ⚠ | Oct 29 ⚠ |
| 2021 | May 13 | Jul 20 | Oct 18 ⚠ |
| 2022 | May 2 | Jul 9 | Oct 8 ⚠ |
| 2023 | Apr 21 | Jun 28 | Sep 27 |
| 2024 | Apr 10 | Jun 16 | Sep 15 |
| 2025 | Mar 30 | Jun 6 | Sep 4 |
| 2026 | Mar 20 | May 27 | Aug 26 (est.) |

⚠ = corroborated only by calendarific, not an Ethiopian outlet.

So: ship the **observed table as the source of truth**, fall back to tabular outside its
range, and flag computed dates `isEstimated: true`. Given the measured error, a computed
date is honestly presented as "this date or the day before." Ethiopia has matched
Umm al-Qura in every verifiable year — so **when sources disagree, take the earlier
date**. Note the common "local sighting means +1 day" assumption is true for South Asia
and Morocco but does **not** describe Ethiopia.

Eid al-Adha is a four-day observance; the tabulated date is day 1, which is the holiday.

The announcing authority is the Ethiopian Islamic Affairs Supreme Council (EIASC /
Majlis). The proclamation names the holidays but is **silent on how dates are set** — no
sighting authority, no computational rule. That legal gap is precisely why a library
must not present a computed Islamic date as authoritative.

> **Do not seed from holiday aggregator sites.** `officeholidays.com` and
> `holidays-info.com` are systematically one day late for Ethiopia — they appear to
> publish tabular computations rather than observed dates. `calendarific.com` matched
> Ethiopian primary sources on every checkable date. `timeanddate.com` blocks automated
> fetching and is unverified. Seed from ENA / EBC / Borkena.

---

## Open questions

**Resolved during research** — all four original blockers are now answered:

- **Statutory holidays are Gregorian-fixed.** Art. 6 pins Jan 7 *"notwithstanding a
  change of date in a leap year."* The "Tahsas 28 or 29?" question is moot for the public
  holiday; it matters only for the liturgical date, modeled separately (§2).
- **Ginbot 20** was not found in 1334/2024 — but it **ships as a non-working national
  holiday** on the maintainer's authority, since the transcription could not be checked
  against the primary Amharic gazette. Suppressible via `without({'et.ginbot_20'})`.
- **Arafa is 10 Dhu al-Hijja, not 9.** The name is vernacular, not a date rule.
- **Nations & Nationalities Day** is renamed National Unity Day, statutory date **Dec 9**,
  and is a **working** day. The "Nov 29" figure was simply wrong.

### Still open — none of these block Phase 1

1. ~~**Dec 8 vs Dec 9.**~~ **Decided: ship the observed Dec 8.** The statute says Dec 9,
   but the House of Federation and ENA consistently celebrate on the 8th. Hosts needing
   the statutory date override `et.national_unity_day`, which is tested.
2. **Amharic / Ge'ez strings — sourced, not native-reviewed.** Candidates now exist from
   am.wikipedia, EOTC diocese sites and ENA, which beats writing them from memory, but
   they need a native speaker before shipping — the same caveat the repo already carries
   for Tigrinya. Known orthographic risk areas, all variants in circulation: ታኅሣሥ, ጳጉሜ,
   ሚያዝያ, ትንሣኤ, ሆሣዕና, and the Arabic-derived Eid names (ዒድ vs ኢድ). Policy: prefer the
   liturgically/officially standard form, accept alternates as aliases. Note the repo's
   existing month names came from a production app — **do not** rewrite them from this
   research.
3. **Mawlid 2025 seed row.** EBC (state media) gives Thu Sep 4; Office Holidays gives Fri
   Sep 5. EBC is weighted higher and fits the Umm al-Qura pattern, but this single row is
   less certain than the rest of the table.

---

## Phasing

| Phase | Work | Gate |
|---|---|---|
| 0 | ~~Close blockers~~ **done** — 1334/2024 sourced, rule types settled | Cleared |
| 1 | ~~Core model, sealed rules, `FixedGregorian` + `FixedEthiopian`, resolver + cache~~ **done** | Property tests over 1950-2100 |
| 2 | ~~Fasika via Meeus-Julian + movable feasts~~ **done** | 21 vectors; Sunday invariant 1900-2100 |
| 3 | ~~Hijri: announced-date table + tabular fallback + `isEstimated`~~ **done** | Deviation vs observed pinned at 0 or +1 |
| 4 | ~~Ethiopian dataset per 1334/2024~~ **done** (`SharedObservances` landed in Phase 7) | Counts and dates pinned |
| 5 | ~~Localization~~ **done differently** — names live inline on `Holiday`; `CalendarL10n.languageCode` added to resolve them | — |
| 6 | ~~Widget: styles, builder, resolution order~~ **done** | Holidays opt-in; defaults unchanged |
| 7 | ~~Shared observances, README, CHANGELOG~~ **done** | Publish dry-run clean |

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
- [Date of Easter / Meeus Julian algorithm](https://en.wikipedia.org/wiki/Date_of_Easter) ·
  [List of dates for Easter](https://en.wikipedia.org/wiki/List_of_dates_for_Easter) ·
  [Orthodox Easter tables](https://www.qppstudio.net/global-holidays-observances/orthodox-easter.htm) ·
  [betekristian.org church calendar](https://www.betekristian.org/en/bealat)
- [Tabular Islamic calendar](https://en.wikipedia.org/wiki/Tabular_Islamic_calendar)
  (Dershowitz & Reingold, *Calendrical Calculations* 3rd ed., pp. 82–87) ·
  [EOTC Order of Fasts](https://www.eotc-ma.com/the-order-of-fasts)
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
  (**lists Ginbot 20 — wrong, not in 1334/2024**)
- [Ministry of Justice — Proclamation 1334/2024](https://justice.gov.et/en/law/proclamation-to-determine-public-holidays-and-celebration-of-public-holidays/) ·
  [Negarit Gazeta stamped PDF](https://lawethiopiacomment.wordpress.com/wp-content/uploads/2024/08/public-holiday-stamped.pdf) ·
  [Chilot on Ginbot 20's lack of legal basis](https://chilot.wordpress.com/2021/07/08/public-holidays-entitlement-and-pay/)
- Amharic names: [ከተራ — EOTC Mahibere Kidusan](https://eotcmk.org/a/%E1%8A%A8%E1%89%B0%E1%88%AB-%E1%88%9D%E1%8A%95%E1%8B%B5%E1%8A%95-%E1%8A%90%E1%8B%8D/) ·
  [በዓለ ሆሣዕና — EOTC Addis Ababa Diocese](https://addisababa.eotc.org.et/am/%E1%89%A0%E1%8B%93%E1%88%88-%E1%88%86%E1%88%A3%E1%8B%95%E1%8A%93-3/) ·
  [ENA National Unity Day](https://www.ena.et/web/eng/w/eng_5589621)
- Prior art: [python-holidays](https://github.com/vacanza/holidays/) ·
  [date-holidays](https://github.com/commenthol/date-holidays) ·
  [Nager.Date](https://github.com/nager/Nager.Date) ·
  [table_calendar](https://pub.dev/packages/table_calendar) ·
  [abushakir](https://github.com/Nabute/Abushakir)
</content>
</invoke>
