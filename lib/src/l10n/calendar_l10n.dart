/// Month and weekday names (plus a few relative-date words) for one locale.
///
/// In the original app these strings came from slang translation files; in
/// this package they are plain const data so hosts can supply their own —
/// adding a language is constructing one instance. Built-in locales:
/// [CalendarL10n.en], [CalendarL10n.am] (Amharic), [CalendarL10n.om]
/// (Afaan Oromoo), also reachable by code via [CalendarL10n.forLocale].
///
/// Assign the active instance to `AppDate.l10n` (typically alongside the
/// host's locale switching) and every rendered date follows along.
class CalendarL10n {
  /// Creates a locale's calendar strings. All lists are indexed from month /
  /// weekday 1 at index 0; the month lists must have 12 entries ([ethMonths]:
  /// 13) and the weekday lists 7.
  const CalendarL10n({
    required this.monthsLong,
    required this.monthsShort,
    required this.ethMonths,
    required this.weekdaysLong,
    required this.weekdaysShort,
    required this.today,
    required this.yesterday,
    required this.tomorrow,
    required this.calendar,
    required this.calendarGregorian,
    required this.calendarEthiopian,
    this.languageCode = 'en',
  });

  /// Long Gregorian month names, January first.
  final List<String> monthsLong;

  /// Short Gregorian month names, January first.
  final List<String> monthsShort;

  /// The 13 Ethiopian month names, Meskerem first (index 12 = Pagumē).
  final List<String> ethMonths;

  /// Long weekday names, Monday first (matching [DateTime.weekday]).
  final List<String> weekdaysLong;

  /// Short weekday names, Monday first.
  final List<String> weekdaysShort;

  /// The word for "today".
  final String today;

  /// The word for "yesterday".
  final String yesterday;

  /// The word for "tomorrow".
  final String tomorrow;

  /// Label for a calendar-system setting, e.g. "Calendar".
  final String calendar;

  /// Display name of the Gregorian calendar option.
  final String calendarGregorian;

  /// Display name of the Ethiopian calendar option.
  final String calendarEthiopian;

  /// ISO 639-1 code for these strings, e.g. `am`.
  ///
  /// Used to resolve strings that are keyed by language rather than held on
  /// this class — holiday names, which live on each `Holiday` so that adding a
  /// holiday does not force every custom locale to be updated. Defaults to
  /// `en`, so an existing custom locale keeps working and simply falls back to
  /// English holiday names until it declares its code.
  final String languageCode;

  /// English.
  static const CalendarL10n en = CalendarL10n(
    monthsLong: [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    monthsShort: [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
    ethMonths: [
      'Meskerem',
      'Tikimt',
      'Hidar',
      'Tahsas',
      'Tir',
      'Yekatit',
      'Megabit',
      'Miyazia',
      'Ginbot',
      'Sene',
      'Hamle',
      'Nehase',
      'Pagume',
    ],
    weekdaysLong: [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    weekdaysShort: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    today: 'Today',
    yesterday: 'Yesterday',
    tomorrow: 'Tomorrow',
    calendar: 'Calendar',
    calendarGregorian: 'Gregorian',
    calendarEthiopian: 'Ethiopian',
    languageCode: 'en',
  );

  /// Amharic (አማርኛ).
  static const CalendarL10n am = CalendarL10n(
    monthsLong: [
      'ጃንዩወሪ',
      'ፌብሩወሪ',
      'ማርች',
      'ኤፕሪል',
      'ሜይ',
      'ጁን',
      'ጁላይ',
      'ኦገስት',
      'ሴፕቴምበር',
      'ኦክቶበር',
      'ኖቬምበር',
      'ዲሴምበር',
    ],
    monthsShort: [
      'ጃን',
      'ፌብ',
      'ማር',
      'ኤፕ',
      'ሜይ',
      'ጁን',
      'ጁላ',
      'ኦገ',
      'ሴፕ',
      'ኦክ',
      'ኖቬ',
      'ዲሴ',
    ],
    ethMonths: [
      'መስከረም',
      'ጥቅምት',
      'ኅዳር',
      'ታኅሳስ',
      'ጥር',
      'የካቲት',
      'መጋቢት',
      'ሚያዝያ',
      'ግንቦት',
      'ሰኔ',
      'ሐምሌ',
      'ነሐሴ',
      'ጳጉሜን',
    ],
    weekdaysLong: ['ሰኞ', 'ማክሰኞ', 'ረቡዕ', 'ሐሙስ', 'ዓርብ', 'ቅዳሜ', 'እሁድ'],
    weekdaysShort: ['ሰኞ', 'ማክ', 'ረቡ', 'ሐሙ', 'ዓር', 'ቅዳ', 'እሁ'],
    today: 'ዛሬ',
    yesterday: 'ትናንት',
    tomorrow: 'ነገ',
    calendar: 'የቀን መቁጠሪያ',
    calendarGregorian: 'ግሪጎሪያን',
    calendarEthiopian: 'ኢትዮጵያዊ',
    languageCode: 'am',
  );

  /// Afaan Oromoo.
  static const CalendarL10n om = CalendarL10n(
    monthsLong: [
      'Jaanawaarii',
      'Febraawaarii',
      'Maarchii',
      'Eeprilii',
      'Meey',
      'Juunii',
      'Julaayii',
      'Awugistii',
      'Seeptembera',
      'Oktoberii',
      'Novembera',
      'Diseembera',
    ],
    monthsShort: [
      'Jaa',
      'Feb',
      'Maa',
      'Eep',
      'Mee',
      'Juu',
      'Jul',
      'Awu',
      'Sep',
      'Okt',
      'Nov',
      'Dis',
    ],
    ethMonths: [
      'Fuulbana',
      'Onkololeessa',
      'Sadaasa',
      'Muddee',
      'Amajjii',
      'Guraandhala',
      'Bitooteessa',
      'Elba',
      'Caamsa',
      'Waxabajjii',
      'Adooleessa',
      'Hagayya',
      'Qaammee',
    ],
    weekdaysLong: [
      'Wiixata',
      'Kibxata',
      'Roobii',
      'Kamiisa',
      'Jimaata',
      'Sanbata',
      'Dilbata',
    ],
    weekdaysShort: ['Wix', 'Kib', 'Roo', 'Kam', 'Jim', 'San', 'Dil'],
    today: "Har'a",
    yesterday: 'Kaleessa',
    tomorrow: 'Boru',
    calendar: 'Kaalandarii',
    calendarGregorian: 'Giriigooriyaan',
    calendarEthiopian: 'Itoophiyaa',
    languageCode: 'om',
  );

  /// Tigrinya (ትግርኛ).
  ///
  /// NOTE: unlike `en`/`am`/`om` (carried over from the production church
  /// app), these strings have not been reviewed by a native speaker yet.
  static const CalendarL10n ti = CalendarL10n(
    monthsLong: [
      'ጃንዋሪ',
      'ፌብሩዋሪ',
      'ማርች',
      'ኤፕሪል',
      'ሜይ',
      'ጁን',
      'ጁላይ',
      'ኦገስት',
      'ሴፕቴምበር',
      'ኦክቶበር',
      'ኖቬምበር',
      'ዲሴምበር',
    ],
    monthsShort: [
      'ጃን',
      'ፌብ',
      'ማር',
      'ኤፕ',
      'ሜይ',
      'ጁን',
      'ጁላ',
      'ኦገ',
      'ሴፕ',
      'ኦክ',
      'ኖቬ',
      'ዲሴ',
    ],
    ethMonths: [
      'መስከረም',
      'ጥቅምቲ',
      'ሕዳር',
      'ታሕሳስ',
      'ጥሪ',
      'ለካቲት',
      'መጋቢት',
      'ሚያዝያ',
      'ግንቦት',
      'ሰነ',
      'ሓምለ',
      'ነሓሰ',
      'ጳጉሜን',
    ],
    weekdaysLong: ['ሰኑይ', 'ሰሉስ', 'ረቡዕ', 'ሓሙስ', 'ዓርቢ', 'ቀዳም', 'ሰንበት'],
    weekdaysShort: ['ሰኑ', 'ሰሉ', 'ረቡ', 'ሓሙ', 'ዓር', 'ቀዳ', 'ሰን'],
    today: 'ሎሚ',
    yesterday: 'ትማሊ',
    tomorrow: 'ጽባሕ',
    calendar: 'ዓውደ ኣዋርሕ',
    calendarGregorian: 'ጎርጎርዮሳዊ',
    calendarEthiopian: 'ኢትዮጵያዊ',
    languageCode: 'ti',
  );

  /// The built-in locales by language code.
  static const Map<String, CalendarL10n> builtIn = {
    'en': en,
    'am': am,
    'om': om,
    'ti': ti,
  };

  /// The built-in strings for [languageCode], falling back to English.
  static CalendarL10n forLocale(String languageCode) =>
      builtIn[languageCode] ?? en;
}
