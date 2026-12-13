/// Formatting and parsing of integers as Ge'ez (Ethiopic) numerals — ፩, ፲, ፴,
/// ፻ ….
///
/// Ge'ez numerals have digits for 1–9 (፩–፱) and the tens 10–90 (፲–፺), plus
/// ፻ (100) and ፼ (10,000) as positional multipliers; there is no zero.
class GeezNumerals {
  const GeezNumerals._();

  static const List<String> _ones = [
    '', '፩', '፪', '፫', '፬', '፭', '፮', '፯', '፰', '፱', //
  ];
  static const List<String> _tens = [
    '', '፲', '፳', '፴', '፵', '፶', '፷', '፸', '፹', '፺', //
  ];

  /// [n] (1 – 99,999,999) as Ge'ez numerals, e.g. 5 → ፭, 15 → ፲፭, 30 → ፴,
  /// 2016 → ፳፻፲፮. A multiplier's coefficient of one is omitted (100 → ፻,
  /// not ፩፻), following convention.
  static String format(int n) {
    if (n <= 0) {
      throw ArgumentError.value(n, 'n', 'Ge\'ez numerals have no zero');
    }
    if (n >= 100000000) {
      throw ArgumentError.value(n, 'n', 'Value too large to format');
    }
    if (n >= 10000) {
      return _multiplied(n ~/ 10000, '፼') +
          (n % 10000 == 0 ? '' : format(n % 10000));
    }
    if (n >= 100) {
      return _multiplied(n ~/ 100, '፻') + (n % 100 == 0 ? '' : format(n % 100));
    }
    return _tens[n ~/ 10] + _ones[n % 10];
  }

  /// Reads Ge'ez numerals back into an integer: the inverse of [format].
  ///
  /// Accepts exactly what [format] produces (፳፻፲፮ → 2016), plus an explicit
  /// leading one before ፻ or ፼ (፩፻ → 100), which some writers use. Anything
  /// else — an empty string, other characters, or glyphs in an order [format]
  /// would never produce, such as ፭፲ — throws a [FormatException].
  static int parse(String source) {
    final value = _read(source);
    if (value == null) {
      throw FormatException("Not a Ge'ez numeral", source);
    }
    final canonical = source
        .replaceFirst(RegExp('^፩(?=[፻፼])'), '')
        .replaceFirst(RegExp('(?<=፼)፩(?=፻)'), '');
    if (value <= 0 || value >= 100000000 || format(value) != canonical) {
      throw FormatException("Not a Ge'ez numeral in standard form", source);
    }
    return value;
  }

  /// Like [parse], but returns null instead of throwing.
  static int? tryParse(String source) {
    try {
      return parse(source);
    } on FormatException {
      return null;
    }
  }

  /// The value [source] spells, read leniently, or null if it contains
  /// anything but Ge'ez numerals. [parse] then rejects non-standard forms by
  /// formatting the value back and comparing.
  static int? _read(String source) {
    if (source.isEmpty) return null;
    var total = 0; // completed ፼ groups
    var group = 0; // hundreds within the current ፼ group
    var current = 0; // the 1–99 being built
    for (final glyph in source.runes.map(String.fromCharCode)) {
      final one = _ones.indexOf(glyph);
      final ten = _tens.indexOf(glyph);
      if (one > 0) {
        current += one;
      } else if (ten > 0) {
        current += 10 * ten;
      } else if (glyph == '፻') {
        group += (current == 0 ? 1 : current) * 100;
        current = 0;
      } else if (glyph == '፼') {
        final below = group + current;
        total += (below == 0 ? 1 : below) * 10000;
        group = 0;
        current = 0;
      } else {
        return null;
      }
    }
    return total + group + current;
  }

  /// [coefficient] × the [multiplier] glyph, omitting a coefficient of one.
  static String _multiplied(int coefficient, String multiplier) =>
      (coefficient == 1 ? '' : format(coefficient)) + multiplier;
}
