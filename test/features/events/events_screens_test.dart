import 'package:financial_between_us/core/router/app_router.dart';
import 'package:financial_between_us/core/theme/app_theme.dart';
import 'package:financial_between_us/core/widgets/fbu_primary_button.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/balances/domain/movement_failure.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:financial_between_us/features/events/presentation/detail/event_detail_screen.dart';
import 'package:financial_between_us/features/events/presentation/form/event_form_screen.dart';
import 'package:financial_between_us/features/events/presentation/form/section_form_screen.dart';
import 'package:financial_between_us/features/events/presentation/widgets/events_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/events_fakes.dart';
import '../../support/movements_fakes.dart';
import '../balances/balances_harness.dart';

Future<BalancesHarness> _pump(
  WidgetTester tester, {
  String location = AppRoutes.events,
  bool empty = false,
  List<GroupEvent>? events,
  Size size = const Size(360, 800),
  double textScale = 1,
  bool reduceMotion = false,
}) => pumpBalances(
  tester,
  location: location,
  movements: FakeMovementsRepository([
    ...sampleMovements(),
    if (!empty) ...sampleEventMovements(),
  ]),
  events: empty ? const [] : events ?? sampleEvents(),
  eventSections: empty ? const [] : sampleEventSections(),
  size: size,
  textScale: textScale,
  reduceMotion: reduceMotion,
);

String _detail(String id) => AppRoutes.eventDetailFor(sampleGroupId, id);

FbuPrimaryButton _button(WidgetTester tester, String label) => tester
    .widget<FbuPrimaryButton>(find.widgetWithText(FbuPrimaryButton, label));

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  group('list', () {
    testWidgets('open, closed and settled, with the settled ones collapsed', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.text('Eventos'), findsWidgets);
      expect(
        find.text('Viajes, paseos y planes con varios gastos.'),
        findsOneWidget,
      );
      expect(find.text('ABIERTOS · 1'), findsOneWidget);
      expect(find.text('Viaje a Villa de Leyva'), findsOneWidget);
      expect(find.text(r'28 – 30 nov · $ 1.350.000'), findsOneWidget);
      expect(find.text('4 secciones'), findsOneWidget);
      expect(find.text('Abierto'), findsOneWidget);
      expect(find.text(r'Te deberán $ 375.000'), findsOneWidget);

      expect(find.text('CERRADOS · 2'), findsOneWidget);
      expect(find.text('Cumpleaños de Dani'), findsOneWidget);
      expect(find.text(r'Te deben $ 41.000'), findsOneWidget);
      expect(
        find.text(r'5 de 7 pagos hechos · $ 205.000 de $ 290.000'),
        findsOneWidget,
      );
      expect(find.text('Paseo a Melgar'), findsOneWidget);
      expect(find.text(r'Debes $ 64.000'), findsOneWidget);
      expect(
        find.text(r'3 de 5 pagos hechos · $ 196.000 de $ 326.000'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(find.text('Saldados · 2'), 200);
      expect(find.text('Cerrados y pagados por todos'), findsOneWidget);
      expect(find.text('Asado de grado'), findsNothing);
      await tapAndSettle(tester, find.text('Saldados · 2'));
      expect(find.text('Asado de grado'), findsOneWidget);
      expect(find.text('Ocultar'), findsOneWidget);
    });

    testWidgets('without events: the empty state opens the form', (
      tester,
    ) async {
      await _pump(tester, empty: true);
      expect(find.text('Aún no hay eventos'), findsOneWidget);
      expect(
        find.textContaining('Un evento junta varios gastos'),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Crear evento'));
      expect(find.byType(EventFormScreen), findsOneWidget);
    });

    testWidgets('an error offers to retry', (tester) async {
      final harness = await pumpBalances(
        tester,
        location: AppRoutes.events,
        eventsWatchError: const MovementNetworkFailure(),
      );
      expect(find.text('No pudimos cargar los eventos.'), findsOneWidget);

      harness.events.watchError = null;
      await tapAndSettle(tester, find.text('Reintentar'));
      expect(find.text('Aún no hay eventos'), findsOneWidget);
    });

    testWidgets('the skeleton says it is loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: EventsSkeleton()),
        ),
      );
      expect(find.bySemanticsLabel('Cargando eventos'), findsOneWidget);
    });

    testWidgets('a card opens its detail', (tester) async {
      await _pump(tester);
      await tapAndSettle(tester, find.text('Viaje a Villa de Leyva'));
      expect(find.byType(EventDetailScreen), findsOneWidget);
      expect(find.text('Total del evento'), findsOneWidget);
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      await _pump(tester, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide screens and reduced motion keep working', (tester) async {
      await _pump(tester, size: const Size(412, 915), reduceMotion: true);
      expect(tester.takeException(), isNull);
      expect(find.text('Viaje a Villa de Leyva'), findsOneWidget);
    });
  });

  group('new event', () {
    Future<void> fillName(WidgetTester tester, [String name = 'Paseo']) async {
      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Viaje a Villa de Leyva'),
        name,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('only the user takes part and "Crear evento" waits', (
      tester,
    ) async {
      await _pump(tester, location: AppRoutes.newEvent, empty: true);
      expect(find.text('Nuevo evento'), findsWidgets);
      expect(find.text('PARTICIPANTES · 1 DE 9'), findsOneWidget);
      expect(find.text('Agrega la primera sección'), findsOneWidget);
      expect(
        find.text('Agrega las secciones ahora o después, a medida que gasten.'),
        findsOneWidget,
      );
      await fillName(tester);
      // With one participant it stays disabled.
      expect(_button(tester, 'Crear evento').onPressed, isNull);

      await tapAndSettle(tester, find.text('Valentina'));
      expect(find.text('PARTICIPANTES · 2 DE 9'), findsOneWidget);
      expect(_button(tester, 'Crear evento').onPressed, isNotNull);
    });

    testWidgets('the user cannot leave their own event', (tester) async {
      await _pump(tester, location: AppRoutes.newEvent, empty: true);
      await tapAndSettle(tester, find.text('Tú'));
      expect(
        find.text('Tú siempre participas en los eventos que creas.'),
        findsOneWidget,
      );
      expect(find.text('PARTICIPANTES · 1 DE 9'), findsOneWidget);
    });

    testWidgets('creates an event without sections', (tester) async {
      final harness = await _pump(
        tester,
        location: AppRoutes.newEvent,
        empty: true,
      );
      await fillName(tester, 'Viaje a Melgar');
      await tapAndSettle(tester, find.text('Marcar todos'));
      expect(find.text('PARTICIPANTES · 9 DE 9'), findsOneWidget);
      await tapAndSettle(tester, find.text('Crear evento'));

      expect(harness.events.calls, ['create:ev1']);
      final event = harness.events.eventOf('ev1')!;
      expect(event.name, 'Viaje a Melgar');
      expect(event.participantUids, hasLength(9));
      expect(event.participantUids.first, sampleMe);
      expect(event.isOpen, isTrue);
      expect(harness.events.sectionsOf('ev1'), isEmpty);
      // The form is replaced by the detail.
      expect(find.byType(EventFormScreen), findsNothing);
      expect(find.byType(EventDetailScreen), findsOneWidget);
      expect(find.text('Viaje a Melgar'), findsWidgets);
    });

    testWidgets('a section drafted in memory is saved with the event', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        location: AppRoutes.newEvent,
        empty: true,
      );
      await fillName(tester, 'Viaje');
      await tapAndSettle(tester, find.text('Valentina'));
      await tapAndSettle(tester, find.text('+ Agregar sección'));

      // The section form lists only the people of the event.
      expect(find.byType(SectionDraftScreen), findsOneWidget);
      expect(find.text('Nueva sección'), findsWidgets);
      expect(find.text('PARTICIPANTES · 2 DE 2'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Hospedaje, Gasolina, Cena'),
        'Hospedaje',
      );
      await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '600000');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(r'2 partes de $ 300.000', findRichText: true),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Agregar sección'));

      expect(find.byType(SectionDraftScreen), findsNothing);
      expect(find.text('SECCIONES · 1'), findsOneWidget);
      expect(find.text(r'Total $ 600.000'), findsOneWidget);
      expect(find.text('Hospedaje'), findsOneWidget);
      expect(
        find.textContaining(r'Te deberán', findRichText: true),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Crear evento'));
      final sections = harness.events.sectionsOf('ev1');
      expect(sections.map((s) => s.name), ['Hospedaje']);
      expect(sections.single.total, 600000);
      expect(sections.single.order, 0);
    });

    testWidgets('a person who is in a section cannot be unchecked', (
      tester,
    ) async {
      await _pump(tester, location: AppRoutes.newEvent, empty: true);
      await fillName(tester);
      await tapAndSettle(tester, find.text('Valentina'));
      await tapAndSettle(tester, find.text('+ Agregar sección'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Hospedaje, Gasolina, Cena'),
        'Cena',
      );
      await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '100000');
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Agregar sección'));

      await tapAndSettle(tester, find.text('Valentina').first);
      expect(
        find.text(
          'Está en una sección. Quítalo de la sección para desmarcarlo.',
        ),
        findsOneWidget,
      );
      expect(find.text('PARTICIPANTES · 2 DE 9'), findsOneWidget);
    });

    testWidgets('a draft can be removed before saving', (tester) async {
      await _pump(tester, location: AppRoutes.newEvent, empty: true);
      await fillName(tester);
      await tapAndSettle(tester, find.text('Valentina'));
      await tapAndSettle(tester, find.text('+ Agregar sección'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Hospedaje, Gasolina, Cena'),
        'Cena',
      );
      await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '100000');
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Agregar sección'));
      await tapAndSettle(tester, find.byTooltip('Quitar sección'));
      expect(find.text('Agrega la primera sección'), findsOneWidget);
    });

    testWidgets('closing with changes asks first', (tester) async {
      await _pump(tester, location: AppRoutes.newEvent, empty: true);
      await fillName(tester);
      await tapAndSettle(tester, find.byTooltip('Cerrar').first);
      expect(find.text('¿Descartar el evento?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Seguir editando'));
      expect(find.byType(EventFormScreen), findsOneWidget);
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.newEvent,
        empty: true,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('edit event', () {
    testWidgets('the author edits name and people of an open event', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        location: AppRoutes.editEventFor(sampleGroupId, 'leyva'),
      );
      expect(find.text('Editar evento'), findsWidgets);
      expect(find.text('PARTICIPANTES · 6 DE 9'), findsOneWidget);
      // The saved sections are shown.
      expect(find.text('SECCIONES · 4'), findsOneWidget);
      expect(find.text(r'Total $ 1.350.000'), findsOneWidget);

      // Somebody in a section stays.
      await tapAndSettle(tester, find.text('Nicolás'));
      expect(find.text('PARTICIPANTES · 6 DE 9'), findsOneWidget);
      // Somebody who is not in any can come in.
      await tapAndSettle(tester, find.text('Laura'));
      expect(find.text('PARTICIPANTES · 7 DE 9'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Viaje a Villa de Leyva'),
        'Villa de Leyva 2',
      );
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Guardar cambios'));
      expect(harness.events.calls, contains('update:leyva'));
      final event = harness.events.eventOf('leyva')!;
      expect(event.name, 'Villa de Leyva 2');
      expect(event.participantUids, contains('laura'));
    });

    testWidgets('a closed event cannot be edited', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.editEventFor(sampleGroupId, 'grado'),
      );
      expect(
        find.text(
          'El evento está cerrado: nadie puede agregar ni editar secciones.',
        ),
        findsOneWidget,
      );
    });
  });

  group('section form', () {
    testWidgets('the candidates are the people of the event', (tester) async {
      final harness = await _pump(
        tester,
        location: AppRoutes.newSectionFor(sampleGroupId, 'leyva'),
      );
      expect(find.byType(SectionFormScreen), findsOneWidget);
      expect(find.text('Nueva sección'), findsWidgets);
      expect(find.text('PARTICIPANTES · 6 DE 6'), findsOneWidget);
      expect(find.text('Laura Méndez'), findsNothing);
      // The bar says which event and which section it is.
      expect(find.text('Pagaste tú todo'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Hospedaje, Gasolina, Cena'),
        'Entradas',
      );
      await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '60000');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(r'6 partes de $ 10.000', findRichText: true),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Agregar sección'));

      expect(harness.events.calls, contains('addSection:s1'));
      final section = harness.events.sectionsOf('leyva').last;
      expect(section.name, 'Entradas');
      expect(section.order, 4);
      expect(section.createdBy, sampleMe);
    });

    testWidgets('a closed event does not open it', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.newSectionFor(sampleGroupId, 'dani'),
      );
      expect(find.byType(SectionFormScreen), findsOneWidget);
      expect(
        find.text(
          'El evento está cerrado: nadie puede agregar ni editar secciones.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nueva sección'), findsNothing);
    });

    testWidgets('editing a section saves its changes', (tester) async {
      final harness = await _pump(
        tester,
        location: AppRoutes.editSectionFor(sampleGroupId, 'leyva', 's-mercado'),
      );
      expect(find.text('Editar sección'), findsWidgets);
      await tester.enterText(
        find.widgetWithText(TextField, 'Mercado'),
        'Supermercado',
      );
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Guardar cambios'));
      expect(harness.events.calls, contains('updateSection:s-mercado'));
      expect(
        harness.events.sectionsOf('leyva').map((s) => s.name),
        contains('Supermercado'),
      );
    });
  });

  group('detail', () {
    testWidgets('the summary and the sections tab (the example)', (
      tester,
    ) async {
      await _pump(tester, location: _detail('leyva'));

      expect(find.text('Viaje a Villa de Leyva'), findsOneWidget);
      expect(find.text('28 – 30 nov · 6 personas'), findsOneWidget);
      expect(find.text('Total del evento'), findsOneWidget);
      expect(find.text(r'$ 1.350.000'), findsOneWidget);
      expect(find.text(r'$ 225.000'), findsOneWidget);
      expect(find.text(r'$ 600.000'), findsWidgets);
      expect(find.text('Te deberán'), findsOneWidget);
      expect(find.text(r'$ 375.000'), findsOneWidget);
      expect(find.text('Abierto'), findsOneWidget);

      expect(find.text('Secciones'), findsOneWidget);
      expect(find.text('Personas'), findsOneWidget);
      expect(find.text('Liquidación'), findsOneWidget);
      expect(find.text('Hospedaje'), findsOneWidget);
      expect(find.text('Pagaste tú'), findsOneWidget);
      expect(find.text(r'tu parte $ 100.000'), findsOneWidget);
      expect(find.text('Carlos y Santiago'), findsOneWidget);
      expect(find.text('Pagó Juliana'), findsOneWidget);
      expect(find.text('Cena del sábado'), findsOneWidget);
      expect(find.text('Agregar sección'), findsOneWidget);
      expect(find.text('Ver liquidación'), findsOneWidget);
    });

    testWidgets('the people tab: balance, spent and put', (tester) async {
      await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Personas'));

      expect(
        find.textContaining('Lo que cada uno consumió frente a lo que puso'),
        findsOneWidget,
      );
      expect(find.text(r'+$ 375.000'), findsOneWidget);
      expect(find.text(r'+$ 105.000'), findsOneWidget);
      expect(find.text(r'+$ 15.000'), findsOneWidget);
      expect(find.text(r'−$ 105.000'), findsOneWidget);
      expect(find.text(r'−$ 170.000'), findsOneWidget);
      expect(find.text(r'−$ 220.000'), findsOneWidget);
      expect(find.text(r'Gastó $ 280.000 · puso $ 60.000'), findsOneWidget);
      expect(find.text('debe poner'), findsNWidgets(3));

      // A person opens their detail by section.
      await tapAndSettle(tester, find.text('Santiago Ruiz'));
      expect(find.text('Detalle de Santiago Ruiz'), findsOneWidget);
      expect(find.text('POR SECCIÓN'), findsOneWidget);
      expect(find.text(r'le tocó $ 110.000 · puso $ 0'), findsOneWidget);
    });

    testWidgets('the settlement tab: the minimal payments', (tester) async {
      await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Liquidación'));

      expect(find.text('4 PAGOS EN LUGAR DE 24'), findsOneWidget);
      expect(find.text(r'$ 495.000'), findsOneWidget);
      expect(find.text('Santiago te paga'), findsOneWidget);
      expect(find.text('Nicolás te paga'), findsOneWidget);
      expect(find.text('Carlos le paga a Valentina'), findsOneWidget);
      expect(find.text('Nicolás le paga a Juliana'), findsOneWidget);
      expect(find.text(r'$ 220.000'), findsWidgets);
      expect(
        find.textContaining('Es una vista previa. Al cerrar'),
        findsOneWidget,
      );
      // The author closes it from here.
      expect(find.text('Cerrar evento'), findsOneWidget);
      expect(find.text('Ver liquidación'), findsNothing);
    });

    testWidgets('"Ver liquidación" changes tab', (tester) async {
      await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Ver liquidación'));
      expect(find.text('4 PAGOS EN LUGAR DE 24'), findsOneWidget);
    });

    testWidgets('a section opens its sheet with the parts', (tester) async {
      await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Cena del sábado'));

      expect(find.text(r'PARTES · 6 PARTES DE $ 55.000'), findsOneWidget);
      expect(find.text('×2'), findsOneWidget);
      expect(find.text('no fue'), findsOneWidget);
      expect(find.text('pagó la sección · su parte'), findsOneWidget);
      expect(find.textContaining('Agregada por Valentina'), findsOneWidget);
      // The author of the event can edit and delete it.
      expect(find.text('Editar sección'), findsOneWidget);
      expect(find.text('Eliminar sección'), findsOneWidget);
      expect(find.text('Listo'), findsOneWidget);
    });

    testWidgets('a section can be deleted by the author', (tester) async {
      final harness = await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Mercado'));
      await tapAndSettle(tester, find.text('Eliminar sección'));
      expect(find.text('¿Eliminar la sección?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Eliminar'));
      expect(harness.events.calls, contains('deleteSection:s-mercado'));
      expect(find.text('Mercado'), findsNothing);
      expect(find.text(r'$ 1.110.000'), findsOneWidget);
    });

    testWidgets('closing: confirms, writes the payments and locks it', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.text('Liquidación'));
      await tapAndSettle(tester, find.text('Cerrar evento'));
      expect(find.text('¿Cerrar Viaje a Villa de Leyva?'), findsOneWidget);
      expect(
        find.text(
          'Se crearán 4 pagos en Saldos y nadie podrá agregar secciones hasta '
          'que lo reabras.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cerrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Evento cerrado · 4 pagos en Saldos'), findsOneWidget);
      await tester.pumpAndSettle();

      expect(harness.events.calls, ['close:leyva']);
      final debts = harness.movements
          .movementsOf(sampleGroupId)
          .where((m) => m.eventId == 'leyva');
      expect(debts, hasLength(4));
      expect(debts.every((m) => m.kind == DebtKind.event), isTrue);
      expect(debts.every((m) => m.createdBy == sampleMe), isTrue);
      expect(debts.map((m) => m.concept).toSet(), {
        'Evento · Viaje a Villa de Leyva',
      });
      expect(harness.events.eventOf('leyva')!.settlementVersion, 1);
      expect(find.text('Cerrado'), findsOneWidget);
      // Locked: nobody adds sections.
      expect(find.text('Agregar sección'), findsNothing);
      // Nobody has paid: 0 of 4.
      expect(find.textContaining('0 DE 4 PAGOS HECHOS'), findsOneWidget);
    });

    testWidgets('only the author sees "Cerrar evento"', (tester) async {
      await _pump(
        tester,
        location: _detail('leyva'),
        events: [
          leyvaEvent().copyWith(createdBy: 'carlosm'),
          ...sampleEvents().skip(1),
        ],
      );
      await tapAndSettle(tester, find.text('Liquidación'));
      expect(find.text('Cerrar evento'), findsNothing);
      expect(
        find.text('Carlos cerrará el evento cuando terminen'),
        findsOneWidget,
      );
      // Any participant still adds sections.
      expect(find.text('Agregar sección'), findsOneWidget);
    });

    testWidgets('closed: the payments with their state, and the actions', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('dani'));

      expect(find.text('Cerrado'), findsOneWidget);
      expect(find.text('Te deben'), findsOneWidget);
      expect(find.text(r'$ 41.000'), findsWidgets);
      expect(find.text('Agregar sección'), findsNothing);
      // The payment that is pending is the one to remind.
      expect(find.text('Recordarle a Santiago'), findsOneWidget);
      expect(find.text('Registrar pago'), findsOneWidget);

      await tapAndSettle(tester, find.text('Liquidación'));
      expect(
        find.text(r'5 DE 7 PAGOS HECHOS · $ 205.000 de $ 290.000'),
        findsOneWidget,
      );
      expect(find.text('pendiente'), findsNWidgets(2));
      expect(find.textContaining('✓ pagado'), findsNWidgets(5));

      await tapAndSettle(tester, find.text('Recordarle a Santiago'));
      expect(harness.share.shared.single, contains(r'$ 41.000'));
      expect(harness.share.shared.single, contains('Cumpleaños de Dani'));
    });

    testWidgets('"Registrar pago" preselects the debt of the event', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('dani'));
      await tapAndSettle(tester, find.text('Registrar pago'));
      expect(find.text('Santiago te pagó'), findsOneWidget);
      await tapAndSettle(tester, find.text(r'Registrar pago · $ 41.000'));
      final payment = harness.movements
          .movementsOf(sampleGroupId)
          .lastWhere((m) => m.isPayment);
      expect(payment.appliedTo.single.targetId, 'dani-d0');
    });

    testWidgets('who owes: "Pagar mi parte"', (tester) async {
      await _pump(tester, location: _detail('melgar'));
      expect(find.text('Debes'), findsOneWidget);
      expect(find.text(r'Pagar mi parte · $ 64.000'), findsOneWidget);
      await tapAndSettle(tester, find.text(r'Pagar mi parte · $ 64.000'));
      expect(find.text('Le pagaste a Valentina'), findsOneWidget);
    });

    testWidgets('settled: no actions and no pending payments', (tester) async {
      await _pump(tester, location: _detail('grado'));
      expect(find.text('Cerrado'), findsNothing);
      expect(find.text('Saldado'), findsOneWidget);
      expect(find.text('Registrar pago'), findsNothing);
      expect(find.text('Agregar sección'), findsNothing);
    });

    testWidgets('the author reopens a closed event', (tester) async {
      final harness = await _pump(tester, location: _detail('grado'));
      await tapAndSettle(tester, find.byTooltip('Más opciones'));
      await tapAndSettle(tester, find.text('Reabrir evento'));
      expect(find.text('¿Reabrir el evento?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Reabrir'));

      expect(harness.events.calls, ['reopen:grado']);
      expect(find.text('Abierto'), findsOneWidget);
      expect(find.text('Agregar sección'), findsOneWidget);
      // Its payments stay in Saldos while it is reopened.
      expect(
        harness.movements
            .movementsOf(sampleGroupId)
            .where((m) => m.eventId == 'grado' && m.isActive),
        hasLength(2),
      );
    });

    testWidgets('only the author reopens it', (tester) async {
      await _pump(tester, location: _detail('dani'));
      // Nothing to offer: no photos, and they did not create it.
      expect(find.byTooltip('Más opciones'), findsNothing);
    });

    testWidgets('closing again keeps what was paid and writes the rest', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('leyva'));
      // Close, someone pays Santiago's debt, reopen and close again.
      await tapAndSettle(tester, find.text('Liquidación'));
      await tapAndSettle(tester, find.text('Cerrar evento'));
      await tapAndSettle(tester, find.text('Cerrar'));
      final santi = harness.movements
          .movementsOf(sampleGroupId)
          .firstWhere((m) => m.eventId == 'leyva' && m.debtorUid == 'santi');
      await harness.movements.registerPayments([
        LedgerMovement(
          id: '',
          groupId: sampleGroupId,
          type: LedgerMovementType.payment,
          debtorUid: 'santi',
          creditorUid: sampleMe,
          amount: 100000,
          appliedTo: [PaymentApplication(targetId: santi.id, amount: 100000)],
          date: DateTime(2026, 12, 1),
          createdBy: 'santi',
        ),
      ]);
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byTooltip('Más opciones'));
      await tapAndSettle(tester, find.text('Reabrir evento'));
      await tapAndSettle(tester, find.text('Reabrir'));
      await tapAndSettle(tester, find.text('Liquidación'));
      expect(
        find.textContaining('Al cerrar otra vez se actualizan los pagos'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Cerrar evento'));
      await tapAndSettle(tester, find.text('Cerrar'));

      expect(harness.events.eventOf('leyva')!.settlementVersion, 2);
      final active = harness.movements
          .movementsOf(sampleGroupId)
          .where((m) => m.eventId == 'leyva' && m.isActive && m.isDebt)
          .toList();
      // Santiago's debt stays; the others are written again.
      expect(active.where((m) => m.id == santi.id), hasLength(1));
      expect(active, hasLength(4));
    });

    testWidgets('the author deletes an event nobody paid', (tester) async {
      final harness = await _pump(tester, location: _detail('leyva'));
      await tapAndSettle(tester, find.byTooltip('Más opciones'));
      await tapAndSettle(tester, find.text('Eliminar'));
      expect(find.text('¿Eliminar el evento?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Eliminar').last);
      expect(harness.events.calls, ['delete:leyva']);
      expect(find.byType(EventDetailScreen), findsNothing);
    });

    testWidgets('an event that does not exist', (tester) async {
      await _pump(tester, location: _detail('nada'));
      expect(find.text('No encontramos este evento.'), findsOneWidget);
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      for (final tab in ['Secciones', 'Personas', 'Liquidación']) {
        await _pump(
          tester,
          location: _detail('leyva'),
          size: const Size(360, 640),
          textScale: 1.3,
        );
        await tapAndSettle(tester, find.text(tab).first);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('with reduced motion it only fades', (tester) async {
      await _pump(tester, location: _detail('leyva'), reduceMotion: true);
      await tapAndSettle(tester, find.text('Personas'));
      await tapAndSettle(tester, find.text('Liquidación'));
      expect(tester.takeException(), isNull);
      expect(find.text('4 PAGOS EN LUGAR DE 24'), findsOneWidget);
    });
  });

  group('in Saldos', () {
    Future<BalancesHarness> pumpPerson(WidgetTester tester) => _pump(
      tester,
      location: AppRoutes.personBalanceFor('santi', sampleGroupId),
    );

    testWidgets('a payment of an event is a pending item of kind Evento', (
      tester,
    ) async {
      await pumpPerson(tester);
      expect(find.text('Cumpleaños de Dani'), findsWidgets);
      expect(find.text('Evento'), findsWidgets);
    });

    testWidgets('tapping it opens the event', (tester) async {
      await pumpPerson(tester);
      await tapAndSettle(tester, find.text('Cumpleaños de Dani').first);
      expect(find.byType(EventDetailScreen), findsOneWidget);
      expect(find.text('Total del evento'), findsOneWidget);
    });

    testWidgets('the history has a filter for events', (tester) async {
      await pumpPerson(tester);
      await tapAndSettle(tester, find.text('Ver todo'));
      await tapAndSettle(tester, find.text('Eventos').last);
      expect(find.text('Cumpleaños de Dani'), findsWidgets);
      // Only debts of events: no payments.
      expect(find.text('Santiago te abonó'), findsNothing);
    });
  });
}
