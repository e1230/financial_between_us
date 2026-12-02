import 'package:financial_between_us/features/outings/domain/price_text.dart';
import 'package:flutter_test/flutter_test.dart';

PriceParse _sure(int amount) => PriceParse(amount: amount, doubtful: false);

void main() {
  group('parsePrice', () {
    test('Colombian formats of one price', () {
      expect(parsePrice(r'$48.500'), _sure(48500));
      expect(parsePrice(r'$ 48.500'), _sure(48500));
      expect(parsePrice('48,500'), _sure(48500));
      expect(parsePrice('48500'), _sure(48500));
      expect(parsePrice('48.500,00'), _sure(48500));
      expect(parsePrice('48,500.00'), _sure(48500));
      expect(parsePrice(r'$ 1.234.567'), _sure(1234567));
      expect(parsePrice('32 000'), _sure(32000));
      expect(parsePrice('15.000 c/u'), _sure(15000));
      expect(parsePrice('TOTAL: 9.900'), _sure(9900));
    });

    test('an O read next to digits is a zero', () {
      expect(parsePrice('15.O00'), _sure(15000));
      expect(parsePrice('2O.5OO'), _sure(20500));
    });

    test('several numbers: the last price, doubtful', () {
      expect(
        parsePrice('2 Cerveza 15.000'),
        const PriceParse(amount: 15000, doubtful: true),
      );
      expect(
        parsePrice('12.000 24.000'),
        const PriceParse(amount: 24000, doubtful: true),
      );
      // The same price twice is not doubtful.
      expect(parsePrice(r'15.000 $15.000'), _sure(15000));
    });

    test('nothing readable', () {
      expect(parsePrice(''), isNull);
      expect(parsePrice('Cerveza'), isNull);
      expect(parsePrice(r'$ ---'), isNull);
      expect(parsePrice('0'), isNull);
      expect(parsePrice('12345678901'), isNull);
    });
  });
}
