/// Formatting of integers as Ge'ez (Ethiopic) numerals — ፩, ፲, ፴, ፻ ….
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

  /// [coefficient] × the [multiplier] glyph, omitting a coefficient of one.
  static String _multiplied(int coefficient, String multiplier) =>
      (coefficient == 1 ? '' : format(coefficient)) + multiplier;
}
