import 'package:financial_between_us/features/events/domain/event_dates.dart';
import 'package:financial_between_us/features/events/domain/section_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sectionIconFor', () {
    test('picks the icon by the words of the name', () {
      expect(sectionIconFor('Hospedaje'), SectionIconKind.lodging);
      expect(sectionIconFor('Casa de Camilo'), SectionIconKind.lodging);
      expect(sectionIconFor('Gasolina y peajes'), SectionIconKind.transport);
      expect(sectionIconFor('Taxi al aeropuerto'), SectionIconKind.transport);
      expect(sectionIconFor('Mercado'), SectionIconKind.market);
      expect(sectionIconFor('Super y licor'), SectionIconKind.market);
      expect(sectionIconFor('Cena del sábado'), SectionIconKind.food);
      expect(sectionIconFor('Almuerzo'), SectionIconKind.food);
    });

    test('ignores case and accents', () {
      expect(sectionIconFor('HOSPEDAJE'), SectionIconKind.lodging);
      expect(sectionIconFor('Cabaña'), SectionIconKind.lodging);
      expect(sectionIconFor('CAFÉ'), SectionIconKind.food);
    });

    test('a generic one when nothing matches', () {
      expect(sectionIconFor('Entradas al museo'), SectionIconKind.generic);
      expect(sectionIconFor(''), SectionIconKind.generic);
    });
  });

  group('sectionDefaultDate', () {
    final from = DateTime(2026, 11, 28);
    final to = DateTime(2026, 11, 30);

    test('today when it falls inside the event', () {
      final now = DateTime(2026, 11, 29, 15, 30);
      expect(sectionDefaultDate(dateFrom: from, dateTo: to, now: now), now);
    });

    test('the first day when today is outside', () {
      expect(
        sectionDefaultDate(
          dateFrom: from,
          dateTo: to,
          now: DateTime(2026, 12, 5, 9),
        ),
        from,
      );
      expect(
        sectionDefaultDate(dateFrom: from, now: DateTime(2026, 11, 20)),
        from,
      );
    });

    test('a one-day event counts that day only', () {
      final now = DateTime(2026, 11, 28, 22);
      expect(sectionDefaultDate(dateFrom: from, now: now), now);
    });
  });
}
