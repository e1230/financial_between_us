/// The kind of icon a section gets, chosen from the words of its name.
enum SectionIconKind { lodging, transport, market, food, generic }

/// Picks the icon of a section by the words in its [name] (accents and case
/// are ignored); a generic one when nothing matches.
// DECISIÓN: the icon is guessed from the name (the handoff leaves it open),
// so sections need no extra field and old ones get an icon too.
SectionIconKind sectionIconFor(String name) {
  final text = _plain(name);
  bool has(List<String> words) => words.any(text.contains);
  if (has(_lodging)) return SectionIconKind.lodging;
  if (has(_transport)) return SectionIconKind.transport;
  if (has(_market)) return SectionIconKind.market;
  if (has(_food)) return SectionIconKind.food;
  return SectionIconKind.generic;
}

const _lodging = [
  'hospedaje',
  'hotel',
  'hostal',
  'hostel',
  'casa',
  'cabana',
  'finca',
  'airbnb',
  'alojamiento',
  'apartamento',
];
const _transport = [
  'gasolina',
  'peaje',
  'carro',
  'taxi',
  'uber',
  'bus',
  'transporte',
  'parqueadero',
  'vuelo',
  'tiquete',
  'moto',
];
const _market = ['mercado', 'super', 'tienda', 'compras', 'licor', 'trago'];
const _food = [
  'comida',
  'cena',
  'almuerzo',
  'desayuno',
  'restaurante',
  'pizza',
  'asado',
  'cafe',
  'brunch',
  'postre',
];

const _accents = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

String _plain(String value) {
  final lower = value.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    out.write(_accents[char] ?? char);
  }
  return out.toString();
}
