/// What [parsePrice] found in a piece of text.
final class PriceParse {
  const PriceParse({required this.amount, required this.doubtful});

  /// Whole pesos.
  final int amount;

  /// More than one number was there; the one taken may be wrong.
  final bool doubtful;

  @override
  bool operator ==(Object other) =>
      other is PriceParse &&
      other.amount == amount &&
      other.doubtful == doubtful;

  @override
  int get hashCode => Object.hash(amount, doubtful);

  @override
  String toString() => 'PriceParse($amount${doubtful ? ', doubtful' : ''})';
}

/// A number as printed on a bill: groups of three digits separated by `.`,
/// `,` or a space ("48.500", "1.234.567", "32 000"), or plain digits, with
/// optional cents at the end (",00").
final RegExp _number = RegExp(
  r'\d{1,3}(?:[.,  ]\d{3})+(?:[.,]\d{1,2})?(?!\d)|\d+(?:[.,]\d{1,2})?(?!\d)',
);

/// An "O" read next to a digit is a zero ("15.O00").
final RegExp _letterO = RegExp(r'(?<=[\d.,])[Oo]|[Oo](?=[\d.,])');

/// Cents at the end of a number.
final RegExp _cents = RegExp(r'[.,]\d{1,2}$');

/// Prices are at least this many pesos; smaller numbers are quantities.
const int _minPrice = 100;

/// Reads the price in [text], as printed on a Colombian bill: `$48.500`,
/// `48,500`, `48.500,00`, `$ 1.234.567`, `32 000`, `15.000 c/u`.
///
/// - `.`, `,` or a space followed by three digits separate thousands; cents
///   at the end (`,00`) are dropped.
/// - With several numbers, it takes the last one that looks like a price
///   (at least 100) and says it is doubtful.
/// - `null` without a number or when the amount is zero.
// DECISIÓN: a bill line usually ends with its price ("2 Cerveza 15.000"),
// so the last price-like number wins; the editor asks to check it.
PriceParse? parsePrice(String text) {
  // Repeated, so a run of O's next to a digit ("5OO") becomes zeros.
  var cleaned = text;
  for (var previous = ''; previous != cleaned;) {
    previous = cleaned;
    cleaned = cleaned.replaceAll(_letterO, '0');
  }
  final amounts = [
    for (final m in _number.allMatches(cleaned)) ?_amountOf(m.group(0)!),
  ].where((v) => v > 0).toList();
  if (amounts.isEmpty) return null;
  final prices = amounts.where((v) => v >= _minPrice).toList();
  final pick = prices.isNotEmpty ? prices.last : amounts.last;
  return PriceParse(amount: pick, doubtful: amounts.toSet().length > 1);
}

/// Whole pesos of one number token, or `null` when it is too long.
int? _amountOf(String token) {
  final whole = token.replaceAll(RegExp(r'[  ]'), '').replaceFirst(_cents, '');
  final digits = whole.replaceAll(RegExp('[.,]'), '');
  if (digits.isEmpty || digits.length > 9) return null;
  return int.tryParse(digits);
}
