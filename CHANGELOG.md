# Changelog

## Unreleased

**Translations**

- **Afaan Oromoo:** Gregorian months now use the Oromo month names, the same
  ones as the Ethiopian months (Amajjii … Muddee) instead of English loanwords
  such as "Diseembera". Thursday is spelled "Kamisa".
- **Amharic:** the Gregorian calendar option reads "ጎርጎሮሳውያን".
- **Tigrinya:** Gregorian months use the Tigrinya month names (ጥሪ … ታሕሳስ)
  instead of English loanwords.

## 0.2.0

Nothing was removed or renamed, so code written against 0.1.x keeps
compiling. One behavior changed: `EthiopianDate` now compares by value and
prints as `yyyy-MM-dd`. In 0.1.x two equal dates were different objects, so a
`Set` or `Map` that held them will now treat equal dates as one.

**Dates and numerals**

- **`EthiopianDate` is now a full value type:** `==` / `hashCode`,
  `Comparable` with `isBefore` / `isAfter`, `add` / `subtract` in days,
  `weekday` (numbered as `DateTime.weekday`), `dayOfYear`, `toDateTime()`,
  and a `yyyy-MM-dd` `toString()`.
- `EthiopianDate.parse` / `tryParse` read `yyyy-MM-dd` and reject days that
  don't exist, such as Pagumē 6 in a common year.
- `GeezNumerals.parse` / `tryParse`, the inverse of `format`.

**Imports by layer**

- Four focused imports alongside the existing one: `conversion.dart`,
  `formatting.dart`, `holidays.dart` and `widgets.dart`. The first three are
  pure Dart, and a test keeps them free of Flutter. `ethio_greg_dual_calendar.dart`
  still exports everything, so existing imports are unaffected. These imports
  make dependencies clearer. They don't change app size, which tree-shaking
  already handles.

**Holiday data**

- Mawlid 2026 (25 August) is now an observed date rather than an estimate.
  The four entries that rested only on aggregator sites (Eid al-Adha 2020,
  Mawlid 2020–2022) are now backed by Ethiopian reporting (ENA, Fana), with
  no date changes.
- `EthiopianIslamicDates.reviewedThrough`: the date the observed tables were
  last checked. Years after it are estimated for every Islamic holiday. A test
  now fails if a holiday before that date is missing from the tables, or if a
  date after it was entered as observed.

**Docs and tooling**

- README: a Holidays section, usage for the new date and numeral API, when to
  use `AppDate` and when to use `EthioCalendarScope`, and a corrected file
  tree (it named a non-existent `ethio_calendar.dart`).
- pubspec: `topics`, `issue_tracker` and `platforms`.
- CI: format, analyze, tests and a publish dry run on Flutter 3.24.0 (the
  supported minimum) and the latest stable. Tests grew from 130 to 205,
  covering `WeekLongCalendar`, `DayButton`, `MonthSelector`, every built-in
  locale, and config equality.

## 0.1.1

- **Holidays.** An extensible rule engine (`HolidayRule` sealed hierarchy:
  `FixedGregorian`, `FixedEthiopian`, `EthiopianMovableFeast`, `FixedHijri`,
  `NthWeekdayOfMonth`, and `CustomRule` as an escape hatch) with a per-year
  cached resolver (`HolidayCalendar`), plus Ethiopia's dataset as set by
  Proclamation No. 1334/2024 (`EthiopianHolidays.statutory` /
  `.observances` / `.all`). Rules resolve to a *list* of dates per Gregorian
  year, which is what handles an Ethiopian year straddling two Gregorian ones
  and a Hijri date falling twice in one. `Holiday.isWorkFree` is separate from
  `HolidayCategory`, because the proclamation names memorial holidays that
  institutions stay open on — Ginbot 20 ships as a non-working national
  holiday. Holiday identity is a stable non-localized id, so overriding or
  suppressing one survives translation.
- `BahireHasab` computes Fasika and the Ethiopian Orthodox movable feasts
  (`MovableFeast`); `HijriDate` does tabular Hijri conversion.
  `EthiopianIslamicDates` ships observed Eid dates for 2020–2026 and falls
  back to a flagged tabular estimate outside that range, since Ethiopia's Eids
  are set by crescent sighting.
- `SharedObservances.all`: non-statutory days observed across the region, for
  hosts that want them alongside or instead of the statutory set.
- `MonthCalendar` renders holidays via `CalendarStyle.holidayTextStyle` /
  `holidayDecoration` and a `CalendarBuilders.holidayBuilder` that receives the
  holidays themselves (`HolidayDayBuilder`), so a cell can show their names
  without a second lookup. All of it is opt-in and unstyled by default.
  Amharic holiday names are sourced but not yet native-reviewed.
- `CalendarL10n.languageCode`: holiday names are keyed by language on each
  `Holiday` rather than held on `CalendarL10n`, so adding a holiday does not
  force every custom locale to be updated. Defaults to `en`, so an existing
  custom locale keeps working and falls back to English holiday names until it
  declares its code.
- Fix: `CalendarSelector` overflowed its row in Afaan Oromoo. The label is now
  `Expanded`, taking what the dropdown (which sizes to its widest option)
  leaves rather than its natural width.
- Docs: README screenshots and a pub.dev screenshot gallery.

## 0.1.0

Initial extraction from the church app.

- `EthiopianDate`: pure-Dart Gregorian ↔ Ethiopian (Amete Mihret) conversion
  via the Julian Day Number. **Fixes a one-day offset present in the original
  app code** (epoch 1723857 → 1723856): the extracted conversion now matches
  the reference `abushakir` package with zero mismatches across 1900–2100
  (e.g. 2024-09-11 is Meskerem 1, 2017 — Ethiopian New Year — not Pagumē 5,
  2016).
- `AppDate`: calendar- and locale-aware formatting plus month arithmetic
  (13 months per Ethiopian year), driven by `AppDate.calendar` and
  `AppDate.l10n`.
- `CalendarL10n`: const month/weekday/relative-word strings with built-in
  English, Amharic, and Afaan Oromoo; hosts can construct their own.
- Widgets, decoupled from the original app's state management:
  `MonthCalendar` (see below), `WeekLongCalendar` + `DayButton` (horizontal
  day strip with auto-scroll), `MonthSelector` (◀ month ▶ stepper), and
  `CalendarSelector` (calendar-system dropdown).
- `MonthCalendar` is customizable following `table_calendar`'s model (same
  class names and priority semantics): `CalendarStyle` / `HeaderStyle` /
  `DaysOfWeekStyle` for styling, `CalendarBuilders` for replacing pieces
  outright, `startingDayOfWeek`, and `weekendDays`. Unlike `table_calendar`,
  style fields default to null meaning "derive from `ThemeData`", so the
  original theme-adaptive look is preserved when unstyled.
- `MonthCalendar` pages are swipeable (ported from the church app's redesign):
  a page is a month when expanded and a two-week slice when collapsed, pages
  follow the finger with page-view physics, ◀ / ▶ animate through the same
  pages, and the grid height eases between five- and six-week months. Also
  fixes a bug still present in the church app's version: feeding the page
  turn back in as `focusedDate` mid-drag no longer starts an animation that
  snatches the page out from under the finger.
- `EthioCalendarConfig` + `EthioCalendarScope`: the configuration is
  injectable per subtree via an `InheritedWidget`; widgets fall back to the
  global `AppDate.config`, so the static `AppDate` API is unchanged.
- `GeezNumerals.format` and the `geezDayNumbers` config option: day numbers
  in the widgets can render as ፩ ፲ ፴ instead of Arabic digits.
- Tigrinya locale (`CalendarL10n.ti`) — pending native-speaker review.
- `example/`: app demonstrating live calendar/language switching, the Ge'ez
  option, and side-by-side scopes.
