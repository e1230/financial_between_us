import 'package:financial_between_us/core/router/app_router.dart';
import 'package:financial_between_us/core/widgets/fbu_primary_button.dart';
import 'package:financial_between_us/features/balances/data/receipt_picker.dart';
import 'package:financial_between_us/features/outings/data/price_reader.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/outings/presentation/photos/outing_photos_viewer.dart';
import 'package:financial_between_us/features/outings/presentation/photos/price_editor_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/outings_fakes.dart';
import '../../support/movements_fakes.dart';
import '../balances/balances_harness.dart';

Future<BalancesHarness> _form(
  WidgetTester tester, {
  List<PriceReading> readings = const [],
  Size size = const Size(360, 800),
  double textScale = 1,
}) => pumpBalances(
  tester,
  location: AppRoutes.newOuting,
  movements: FakeMovementsRepository(),
  readings: readings,
  size: size,
  textScale: textScale,
);

/// Chooses [name] in the rail and draws a box in the middle of the photo.
Future<void> _mark(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
  final center =
      tester.getCenter(find.byType(PriceEditorScreen)) - const Offset(36, 0);
  await tester.dragFrom(center - const Offset(50, 15), const Offset(100, 30));
  await tester.pumpAndSettle();
}

FbuPrimaryButton _button(WidgetTester tester, String label) => tester
    .widget<FbuPrimaryButton>(find.widgetWithText(FbuPrimaryButton, label));

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  testWidgets('the camera opens the price editor; a box reads its price', (
    tester,
  ) async {
    final harness = await _form(
      tester,
      readings: const [PriceReading(amount: 32000)],
    );
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceEditorScreen), findsOneWidget);
    expect(
      find.text('Toca a una persona y encierra su precio'),
      findsOneWidget,
    );

    await _mark(tester, 'Juliana');
    expect(harness.photoProcessor.crops, hasLength(1));
    expect(harness.priceReader.paths, ['/tmp/crop-1.png']);
    expect(find.text(r'$ 32.000'), findsOneWidget);
    expect(find.text(r'Marcado $ 32.000'), findsOneWidget);

    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceEditorScreen), findsNothing);
    // Juliana takes part with her price; the camera became a thumbnail.
    expect(find.text(r'1 precio en la foto · $ 32.000'), findsOneWidget);
    expect(find.text('PARTICIPANTES · 2 DE 9'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Fotos de la salida: 1')),
      findsOneWidget,
    );
  });

  testWidgets('a photo can also come from the gallery', (tester) async {
    final harness = await _form(tester);
    await tester.tap(find.byTooltip('Elegir foto de la galería'));
    await tester.pumpAndSettle();
    expect(harness.picker.sources, [ReceiptSource.gallery]);
    expect(find.byType(PriceEditorScreen), findsOneWidget);
  });

  testWidgets('an unreadable number is announced and can be typed', (
    tester,
  ) async {
    await _form(tester);
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    await _mark(tester, 'Santiago');

    expect(
      find.text('No se pudo leer el número. Vuelve a marcarlo o escríbelo.'),
      findsOneWidget,
    );
    expect(find.text('Escribe los precios que no se leen.'), findsOneWidget);
    expect(_button(tester, 'Listo').onPressed, isNull);

    await tester.tap(
      find.bySemanticsLabel('Precio de Santiago Ruiz, no se lee'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Precio de Santiago Ruiz'), findsOneWidget);
    await tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .first,
      '15000',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(_button(tester, 'Listo').onPressed, isNotNull);
    expect(find.text(r'Marcado $ 15.000'), findsOneWidget);
  });

  testWidgets('marked prices drive the shares and the photo is uploaded', (
    tester,
  ) async {
    final harness = await _form(
      tester,
      readings: const [PriceReading(amount: 32000)],
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Ej. Asado donde Feli'),
      'Asado donde Feli',
    );
    await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '180000');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    await _mark(tester, 'Juliana');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    // Rest 148.000 between 2 people: 74.000 each; Juliana adds her 32.000.
    expect(find.text(r'$ 106.000'), findsOneWidget);
    expect(find.text(r'$ 74.000'), findsOneWidget);
    expect(
      find.textContaining('Marcado en fotos', findRichText: true),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.text('Crear salida'));
    expect(harness.photoUploader.uploads, ['/tmp/recibo.jpg']);
    final saved = harness.outings.outingOf('ev1')!;
    expect(saved.photos.single.url, contains('fbu/outings/low-iq'));
    expect(saved.photos.single.marks.single.uid, 'juliana');
    expect(saved.photos.single.marks.single.amount, 32000);
    expect(
      saved.participants.firstWhere((p) => p.uid == 'juliana').share,
      106000,
    );
  });

  testWidgets('the marked prices become the total until another is typed', (
    tester,
  ) async {
    await _form(
      tester,
      readings: const [
        PriceReading(amount: 32000),
        PriceReading(amount: 18000),
      ],
    );
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    await _mark(tester, 'Juliana');
    await _mark(tester, 'Santiago');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    final total = find.widgetWithText(TextField, r'$ 50.000');
    expect(total, findsOneWidget);
    expect(
      find.text(
        'Es la suma de los precios marcados en las fotos. Cámbialo si hubo '
        'propina u otros cargos.',
      ),
      findsOneWidget,
    );
    // Without a rest, each one pays what they marked.
    expect(find.text(r'$ 32.000'), findsWidgets);
    expect(find.text(r'$ 18.000'), findsWidgets);

    // A tip typed by hand is kept. The rest (5.000) is split in thirds:
    // the user (no boxes) pays 1.667 and the other two thirds follow what
    // Juliana (32.000) and Santiago (18.000) consumed.
    await tester.enterText(total, '55000');
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Es la suma de los precios marcados en las fotos. Cámbialo si hubo '
        'propina u otros cargos.',
      ),
      findsNothing,
    );
    expect(find.text(r'$ 34.133'), findsOneWidget);
    expect(find.text(r'$ 19.200'), findsOneWidget);
    expect(find.text(r'$ 1.667'), findsOneWidget);
  });

  testWidgets('a photo that cannot be uploaded does not stop the outing', (
    tester,
  ) async {
    final harness = await _form(
      tester,
      readings: const [PriceReading(amount: 32000)],
    );
    harness.photoUploader.failures = 2;
    await tester.enterText(
      find.widgetWithText(TextField, 'Ej. Asado donde Feli'),
      'Asado',
    );
    await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '100000');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    await _mark(tester, 'Juliana');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Crear salida'));

    expect(harness.photoUploader.uploads, hasLength(2));
    expect(harness.outings.outingOf('ev1')!.photos, isEmpty);
    expect(find.text('1 foto no se pudo subir'), findsOneWidget);
  });

  testWidgets('the photos sheet: up to 4, the first is the bill', (
    tester,
  ) async {
    await _form(tester);
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(RegExp('Fotos de la salida: 1')));
    await tester.pumpAndSettle();
    expect(find.text('1 foto · la primera se usa de portada'), findsOneWidget);
    expect(find.text('Factura'), findsOneWidget);
    expect(find.text('Tomar otra'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Listo').last);
      await tester.pumpAndSettle();
    }
    expect(find.text('4 fotos · la primera se usa de portada'), findsOneWidget);
    expect(find.text('Galería'), findsNothing);

    await tester.tap(find.byTooltip('Quitar foto').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitar'));
    await tester.pumpAndSettle();
    expect(find.text('3 fotos · la primera se usa de portada'), findsOneWidget);
  });

  testWidgets('the photos of an outing show who marked what', (tester) async {
    final outing = sampleOutings()
        .firstWhere((e) => e.id == 'crepes')
        .copyWith(
          photos: const [
            OutingPhoto(
              url: 'https://res.cloudinary.com/demo/factura.jpg',
              width: 1000,
              height: 1500,
              marks: [
                PriceMark(
                  uid: 'juliana',
                  left: 0.2,
                  top: 0.3,
                  width: 0.3,
                  height: 0.05,
                  amount: 32000,
                ),
              ],
            ),
          ],
        );
    await pumpBalances(
      tester,
      location: AppRoutes.outingDetailFor(sampleGroupId, 'crepes'),
      movements: FakeMovementsRepository(sampleOutingMovements()),
      outings: [outing, ...sampleOutings().where((e) => e.id != 'crepes')],
    );
    await tapAndSettle(tester, find.byTooltip('Más opciones'));
    await tapAndSettle(tester, find.text('Fotos'));
    expect(find.byType(OutingPhotosViewer), findsOneWidget);
    expect(find.text(r'Juliana Pardo · 1 precio · $ 32.000'), findsOneWidget);
    // The user created it: they can edit the photos and prices.
    expect(find.byTooltip('Editar fotos y precios'), findsOneWidget);
  });

  testWidgets('no overflow in the editor at 130 % text on 360×640', (
    tester,
  ) async {
    await _form(tester, size: const Size(360, 640), textScale: 1.3);
    await tester.tap(find.byTooltip('Tomar foto de la factura'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceEditorScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
