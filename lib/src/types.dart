/// Which calendar the UI uses to render dates.
///
/// Persist it however the host app likes (the string forms below round-trip)
/// and assign it to `AppDate.calendar` so every rendered date follows along.
enum CalendarSystem {
  /// The Gregorian calendar (12 months, 28–31 days each).
  gregorian,

  /// The Ethiopian (Amete Mihret) calendar (13 months: twelve of 30 days plus
  /// Pagumē with 5–6 days).
  ethiopian;

  /// Parses the value produced by [toString] ('gregorian' / 'ethiopian').
  static CalendarSystem fromString(String value) {
    switch (value) {
      case 'gregorian':
        return CalendarSystem.gregorian;
      case 'ethiopian':
        return CalendarSystem.ethiopian;
      default:
        throw ArgumentError.value(value, 'value', 'Unknown calendar system');
    }
  }

  @override
  String toString() {
    switch (this) {
      case CalendarSystem.gregorian:
        return 'gregorian';
      case CalendarSystem.ethiopian:
        return 'ethiopian';
    }
  }
}
