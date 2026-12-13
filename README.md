# ethio_greg_dual_calendar

A Flutter dual-calendar package: render dates and full calendar UIs in either the
**Gregorian** or the **Ethiopian (Amete Mihret)** calendar, with month and weekday
names localized in **multiple languages** (English, Amharic, Afaan Oromoo — easily
extended).

This project is an extraction of the calendar system originally built for a church
app, where users can switch both their language and their calendar system at
runtime and every rendered date in the app follows along automatically.

## Why

Most Flutter calendar widgets assume the Gregorian calendar. In Ethiopia the
Ethiopian calendar is the everyday calendar: 13 months — twelve of 30 days plus
**Pagumē**, a short 13th month of 5 days (6 in a leap year) — with the year
running ~7–8 years behind the Gregorian year and starting on Meskerem 1
(≈ September 11). Wrapping a Gregorian grid in Ethiopian labels is not enough:
the month boundaries, day numbers, year arithmetic, and month count are all
different. This package makes the calendar system a first-class, switchable
setting.

## Features

### 1. Accurate Gregorian ↔ Ethiopian conversion (`EthiopianDate`)

- Pure-Dart conversion through the Julian Day Number (JDN) using the Amete
  Mihret epoch — no platform channels, no dependencies.
- `EthiopianDate.fromGregorian(DateTime)` and `EthiopianDate.toGregorian(year, month, day)`
  are exact inverses; verified with **zero mismatches across 1900–2100** against
  the reference `abushakir` package, including leap-year boundaries.
- Leap-year rule built in (`year % 4 == 3` → Pagumē has 6 days).
- Sample anchors: `2026-07-12 → 2018/11/05 (Hamle 5)`,
  `2024-09-11 → 2017/01/01 (Meskerem 1, Ethiopian New Year)`,
  `2000-01-01 → 1992/04/22 (Tahsas 22)`.

`EthiopianDate` is a value type, so it can be compared, sorted, stored and
used for day arithmetic without first converting it to a `DateTime`:

```dart
final today = EthiopianDate.fromGregorian(DateTime.now());
final newYear = EthiopianDate(today.year + 1, 1, 1);

today == EthiopianDate(2018, 11, 5); // equality by year, month and day
today.isBefore(newYear);            // also Comparable, so lists sort
today.add(30);                      // crosses months, Pagumē and years
today.weekday;                      // 1 = Monday … 7 = Sunday, as DateTime
today.dayOfYear;                    // 1–365 (366 in a leap year)
today.toDateTime();                 // back to Gregorian

today.toString();                       // "2018-11-05"
EthiopianDate.parse('2018-11-05');      // throws FormatException if invalid
EthiopianDate.tryParse('2018-13-06');   // null: no Pagumē 6 in 2018
```

`parse` checks that the day exists: month 1–13, day 1–30, and Pagumē 6 only
in a leap year. The `EthiopianDate(y, m, d)` constructor does not check, so use
`tryParse` for input you haven't validated.

### 2. Calendar- and locale-aware formatting (`AppDate`)

One static API the whole app uses for dates. It reads the **active calendar
system** and the **active locale**, so callers never branch on either:

```dart
AppDate.calendar = CalendarSystem.ethiopian; // kept in sync by settings

AppDate.mediumDate(date);        // "Aug 9, 2024"  /  "ነሐሴ 3, 2016"
AppDate.weekdayMonthDay(date);   // "Friday, Aug 9" (weekday is the same physical day)
AppDate.monthYear(date);         // "August 2024"   /  "ነሐሴ 2016"
AppDate.dayOfMonth(date);        // 9 (Gregorian)   /  3 (Ethiopian)
AppDate.relativeOrWeekdayMonthDay(date); // "Today" / "Yesterday" / "Tomorrow" / fallback
```

Plus calendar-aware **month arithmetic**, which is where the two systems really
diverge (12 vs 13 months per year):

```dart
AppDate.monthDays(date);          // all days of the month containing `date`,
                                  // as Gregorian DateTimes — 30 cells for an
                                  // Ethiopian month, 5–6 for Pagumē, 28–31 Gregorian
AppDate.monthStart(date, -1);     // first day of the previous month, crossing
                                  // year boundaries (Pagumē → Meskerem)
AppDate.previousMonthStart(date); // null at the calendar-year edge
AppDate.nextMonthStart(date);     // null in December / Pagumē
AppDate.isSameMonth(a, b);        // same month in the *active* calendar
```

Key design decision: **`DateTime` (Gregorian) stays the single storage and
transport type everywhere** — the Ethiopian calendar exists only at the
formatting/layout layer. This keeps persistence, APIs, and comparisons simple
and makes switching calendars a pure re-render.

### 3. Calendar widgets

- **`MonthCalendar`** — a month grid that is genuinely native to the active
  calendar: an Ethiopian month renders as 30 cells numbered 1–30 (or Pagumē's
  5–6), with Ethiopian month/year in the header — not a Gregorian month wearing
  Ethiopian labels. Weekday columns are shared since a given day falls on the
  same weekday in both calendars. Supports:
  - full-month and two-week (`twoWeeks`) formats, as swipeable pages,
  - `firstDate`/`lastDate` range clamping of swipes and the ◀ ▶ navigation,
  - per-day event markers (`eventCountForDay`, capped dots under each cell),
  - today highlight + selected-day outline,
  - `table_calendar`-style customization: `CalendarStyle`, `HeaderStyle`,
    `DaysOfWeekStyle` restyle the built-in pieces (per-state text styles and
    decorations, marker dots, chevrons, title/label formatters), and
    `CalendarBuilders` replaces any of them outright (`todayBuilder`,
    `selectedBuilder`, `markerBuilder`, `dowBuilder`, `headerTitleBuilder`, …).
    Style fields default to null = "derive from the app's `ThemeData`", so an
    unstyled calendar keeps the original theme-adaptive look. Plus
    `startingDayOfWeek` (any weekday, Sunday default) and `weekendDays`.
- **`WeekLongCalendar` / `DayButton`** — a horizontal, scrollable day strip over
  the active calendar's month, with auto-scroll to the selected day.
- **Month/year selector** widgets that step by *calendar* months (13 in an
  Ethiopian year).

### 4. Multi-language month & weekday names

All names live in `CalendarL10n`, a plain const value object — no codegen, and
hosts can supply their own strings by constructing one instance:

- `monthsLong` / `monthsShort` — Gregorian month names per locale
- `ethMonths` — the 13 Ethiopian month names per locale
  (Meskerem, Tikimt, Hidar, Tahsas, Tir, Yekatit, Megabit, Miyazia, Ginbot,
  Sene, Hamle, Nehase, Pagumē)
- `weekdaysLong` / `weekdaysShort`, plus `today` / `yesterday` / `tomorrow`
  and the calendar-setting labels used by `CalendarSelector`

Built-in locales: **English (`CalendarL10n.en`)**, **Amharic
(`CalendarL10n.am`)**, **Afaan Oromoo (`CalendarL10n.om`)**, and **Tigrinya
(`CalendarL10n.ti`** — pending native-speaker review**)**, also reachable by
code via `CalendarL10n.forLocale('am')`. Assign the active instance to
`AppDate.l10n` alongside the host's locale switching. Adding a language is
constructing one `CalendarL10n`.

Day numbers can optionally render in **Ge'ez numerals** (፩ ፲ ፴) via
`EthioCalendarConfig(geezDayNumbers: true)`. `GeezNumerals` is also usable on
its own, in both directions: `GeezNumerals.format(2016)` gives ፳፻፲፮, and
`GeezNumerals.parse('፳፻፲፮')` gives 2016. `parse` accepts the standard form,
plus an explicit leading one (፩፻), and throws a `FormatException` on anything
else. `tryParse` returns null instead.

### 5. Runtime switching

The calendar system is a user setting (`CalendarSystem.gregorian |
CalendarSystem.ethiopian`), persisted alongside language in the host app's
settings and exposed through a simple dropdown (`CalendarSelector` — a dumb
`value`/`onChanged` widget, so any state management works). Keep
`AppDate.calendar` / `AppDate.l10n` in sync with the settings and rebuild the
widget tree when they change, and **every rendered date in the app re-resolves
automatically** — no manual refresh plumbing.

### 6. Injectable configuration (`EthioCalendarConfig` / `EthioCalendarScope`)

All formatting and month arithmetic lives on an immutable
`EthioCalendarConfig` (calendar + strings + options); the static `AppDate` API
delegates to a global instance. For subtrees that need a different calendar or
language than the rest of the app — e.g. both systems side by side — wrap them
in an `EthioCalendarScope`; this package's widgets resolve the nearest scope
and fall back to the global config:

```dart
EthioCalendarScope(
  config: const EthioCalendarConfig(
    calendar: CalendarSystem.ethiopian,
    l10n: CalendarL10n.am,
  ),
  child: MonthCalendar(...),
)
```

**Which one to use.** `AppDate` is a convenience for app code: one global,
mutable setting that everything reads. `EthioCalendarScope` is the one that
composes. Prefer the scope in:

- **Library and package code**, which shouldn't depend on, or change, a global
  that the host app owns.
- **Screens that show both calendars at once.** One global can only hold one
  calendar.
- **Tests.** A test that sets `AppDate.config` and doesn't reset it changes
  the results of every test that runs after it.

### 7. Holidays (`HolidayCalendar` / `EthiopianHolidays`)

Ethiopia's holidays come as ready-made sets, each a `HolidayCalendar`:

| Set | What it holds |
|---|---|
| `EthiopianHolidays.statutory` | The public holidays of **Proclamation No. 1334/2024**: the non-working days plus the two memorial days, which the law names but keeps as working days |
| `EthiopianHolidays.observances` | Liturgical and cultural days with no legal standing, so none of them is a day off |
| `EthiopianHolidays.all` | Both of the above |
| `SharedObservances.all` | A few widely marked international days, all `isWorkFree: false`, because whether one is a day off depends on the country |

Ask a calendar about any `DateTime`:

```dart
final holidays = EthiopianHolidays.statutory;

holidays.on(day);          // List<Holiday> on that day (may be empty)
holidays.isHoliday(day);   // any holiday at all, working or not
holidays.isWorkFree(day);  // at least one of them is a day off
holidays.inRange(from, to); // Map<DateTime, List<Holiday>>

holiday.name('am');        // localized name, falling back to English
holiday.isEstimated;       // see "Islamic holidays" below
```

`isHoliday` and `isWorkFree` are deliberately separate. Ginbot 20 and the
memorial days are holidays, but they are not all days off.

Fasika and the movable feasts that depend on it are computed with Bahire Hasab
(`BahireHasab`), and Hijri dates with `HijriDate`. The rules behind every
holiday are public (`FixedGregorian`, `FixedEthiopian`, `EthiopianMovableFeast`,
`FixedHijri`, `NthWeekdayOfMonth`, and `CustomRule` for anything else), so you
can write your own.

**Make the set your own.** Every operation returns a new calendar and leaves
the shipped ones unchanged. Holidays are matched by a stable `id`
(`'et.adwa'`), not by display name, so an override still matches after you
translate or rename the holiday.

```dart
final calendar = EthiopianHolidays.all
    .merge(HolidayCalendar([
      const Holiday(
        id: 'acme.founding',
        rule: FixedGregorian(6, 14),
        names: {'en': 'Founding Day'},
      ),
    ]))                                   // add your own
    .override([myVersionOfEnkutatash])    // replace one by id
    .without({'et.ginbot_20'})            // drop one
    .where((h) => h.isWorkFree)           // keep only days off
    .forRegion('oromia');                 // nationwide + that region's own
```

**Show them in the grid.** Pass a calendar to `MonthCalendar(holidays: ...)`.
Holidays are not highlighted by default. Style them with
`CalendarStyle.holidayTextStyle` / `holidayDecoration`, or take over the cell
with `CalendarBuilders.holidayBuilder`. That builder receives the day's
holidays, so the cell can show their names without looking them up again.

**Islamic holidays.** In Ethiopia, Eid al-Fitr, Eid al-Adha and Mawlid are set
by moon sighting, so no formula is authoritative. `EthiopianIslamicDates` holds
the observed dates announced so far. For years it doesn't cover, the date falls
back to a tabular Hijri calculation, and the holiday is marked
`isEstimated: true` so your UI can show it as approximate (for example,
"≈ Eid al-Fitr").

**Known limitations**

- Amharic holiday names come from sources but have not yet been reviewed by a
  native speaker.
- Holidays carry no validity window, so years before 2024 show today's law, not
  the law in force at the time.
- Regional observances whose dates can't be computed reliably (Irreecha,
  Ashenda, Fichee-Chambalaalla) are left out on purpose. Add them with a
  `CustomRule` if you have authoritative dates.
- Ginbot 20 is included as a non-working national holiday, but the version of
  the proclamation text used to build this list doesn't contain it. Drop it
  with `.without({'et.ginbot_20'})` if you need to follow the text exactly.

## Architecture

```
lib/
├── ethio_greg_dual_calendar.dart  # everything: the four below
├── conversion.dart        # EthiopianDate, GeezNumerals, CalendarSystem
├── formatting.dart        # + AppDate, EthioCalendarConfig, CalendarL10n
├── holidays.dart          # holiday engine and Ethiopia's dataset
├── widgets.dart           # + widgets, styling, EthioCalendarScope
└── src/
    ├── ethiopian_date.dart    # pure conversion math (JDN ↔ Ethiopian)
    ├── julian_day.dart        # Julian Day Number helpers
    ├── config.dart            # EthioCalendarConfig: formatting & month arithmetic
    ├── app_date.dart          # static facade over the global config
    ├── scope.dart             # EthioCalendarScope (per-subtree override)
    ├── geez_numerals.dart     # ፩ ፲ ፴ … formatting
    ├── types.dart             # CalendarSystem enum
    ├── l10n/
    │   └── calendar_l10n.dart # months, ethMonths, weekdays, relative words (en/am/om/ti)
    ├── holidays/              # pure Dart — no Flutter
    │   ├── holiday.dart            # Holiday model, HolidayCategory
    │   ├── holiday_rule.dart       # sealed HolidayRule hierarchy
    │   ├── holiday_calendar.dart   # cached resolver + merge/override/without/where
    │   ├── ethiopian_holidays.dart # Proclamation 1334/2024 dataset
    │   ├── shared_observances.dart # international observances
    │   ├── bahire_hasab.dart       # Fasika and the movable feasts
    │   ├── hijri_date.dart         # tabular Hijri conversion
    │   └── ethiopian_islamic_dates.dart # observed Eid / Mawlid dates
    ├── customization/         # CalendarStyle, HeaderStyle, DaysOfWeekStyle, CalendarBuilders
    └── widgets/
        ├── month_calendar.dart     # month grid (full / two-week)
        ├── week_long_calendar.dart # horizontal day strip
        ├── day_button.dart         # one day in the strip
        ├── month_selector.dart     # ◀ month ▶ stepper (13 months/yr in Ethiopian)
        └── calendar_selector.dart  # settings dropdown
```

Layering rule: **conversion math → formatting API → widgets**, with holidays
alongside. Each layer is its own import:

```dart
import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart'; // all
import 'package:ethio_greg_dual_calendar/conversion.dart'; // dates, numerals
import 'package:ethio_greg_dual_calendar/formatting.dart'; // + AppDate, l10n
import 'package:ethio_greg_dual_calendar/holidays.dart';   // holidays
import 'package:ethio_greg_dual_calendar/widgets.dart';    // + widgets
```

`conversion`, `formatting` and `holidays` are pure Dart: nothing in them
imports Flutter, and a test enforces that. That makes it clear what a layer
depends on, and keeps business logic that only needs dates free of UI code.

Two things these imports don't do:

- **They don't make the app smaller.** Release builds already drop any class
  your code doesn't use, whichever file you import.
- **They don't remove the Flutter dependency.** The package as a whole still
  depends on Flutter, so a server or command-line program written in pure Dart
  can't add it yet.

## Quick start

```dart
// 1. Pick the calendar and language (e.g. from user settings)
AppDate.calendar = CalendarSystem.ethiopian;
AppDate.l10n = CalendarL10n.am;

// 2. Format any DateTime
Text(AppDate.mediumDate(DateTime.now())); // "ሐምሌ 6, 2018"

// 3. Show a month grid
MonthCalendar(
  focusedDate: focused,
  selectedDate: selected,
  firstDate: DateTime(2020),
  lastDate: DateTime(2030),
  onDaySelected: (day) => setState(() => selected = day),
  onFocusedDateChanged: (month) => setState(() => focused = month),
  eventCountForDay: (day) => eventsOn(day).length,
)
```


## License

MIT — see [LICENSE](LICENSE).
