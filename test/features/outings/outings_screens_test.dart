import 'package:financial_between_us/core/router/app_router.dart';
import 'package:financial_between_us/core/widgets/fbu_primary_button.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:financial_between_us/features/outings/presentation/form/outing_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/contacts_fakes.dart';
import '../../support/outings_fakes.dart';
import '../../support/movements_fakes.dart';
import '../balances/balances_harness.dart';

Future<BalancesHarness> _pump(
  WidgetTester tester, {
  String location = AppRoutes.outings,
  bool empty = false,
  Size size = const Size(360, 800),
  double textScale = 1,
}) => pumpBalances(
  tester,
  location: location,
  movements: FakeMovementsRepository(
    empty ? const [] : sampleOutingMovements(),
  ),
  outings: empty ? const [] : sampleOutings(),
  size: size,
  textScale: textScale,
);

String _detail(String id) => AppRoutes.outingDetailFor(sampleGroupId, id);

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  group('list', () {
    testWidgets('open outings first with their standing, closed collapsed', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.text('Salidas'), findsWidgets);
      expect(find.text('Low IQ Group · 4 abiertas'), findsOneWidget);
      expect(find.text('ABIERTAS · 4'), findsOneWidget);
      expect(find.text('Crepes & Waffles'), findsOneWidget);
      expect(find.text(r'Te deben $ 32.000'), findsOneWidget);
      expect(find.text(r'$ 64.000 de $ 96.000'), findsOneWidget);
      expect(find.text('25 nov · pagaste tú · 4 personas'), findsOneWidget);
      expect(find.text(r'Te deben $ 41.000'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Cerradas · 2'), 200);
      expect(find.text(r'Debes $ 41.500'), findsOneWidget);
      expect(find.text(r'Te deben $ 16.000'), findsOneWidget);
      expect(find.text('Pizza del viernes'), findsNothing);

      await tapAndSettle(tester, find.text('Cerradas · 2'));
      expect(find.text('Pizza del viernes'), findsOneWidget);
      expect(find.text('Ocultar'), findsOneWidget);
    });

    testWidgets('without outings: the empty state opens the form', (
      tester,
    ) async {
      await _pump(tester, empty: true);
      expect(find.text('Aún no hay salidas'), findsOneWidget);

      await tapAndSettle(tester, find.text('Crear salida'));
      expect(find.byType(OutingFormScreen), findsOneWidget);
      expect(find.text('Nueva salida'), findsWidgets);
    });

    testWidgets('a card opens its detail', (tester) async {
      await _pump(tester);
      await tapAndSettle(tester, find.text('Andrés Carne de Res'));
      expect(find.text('PENDIENTES · 1'), findsOneWidget);
      expect(find.text('Santiago Ruiz'), findsOneWidget);
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      await _pump(tester, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  });

  group('detail', () {
    testWidgets('the user paid: pending, paid and "Recordarle"', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('carne'));

      expect(find.text('Andrés Carne de Res'), findsOneWidget);
      expect(find.text('22 nov · Low IQ Group'), findsOneWidget);
      expect(find.text(r'$ 246.000'), findsOneWidget);
      expect(find.text(r'Pagaste tú · tu parte $ 41.000'), findsOneWidget);
      expect(
        find.text(r'Recogido $ 164.000 de $ 205.000 · 4 de 5'),
        findsOneWidget,
      );
      expect(find.text('PENDIENTES · 1'), findsOneWidget);
      expect(find.text(r'@santi · su parte $ 41.000'), findsOneWidget);
      expect(find.text('te debe'), findsOneWidget);
      expect(find.text('PAGARON · 4'), findsOneWidget);

      await tapAndSettle(tester, find.text('Recordarle'));
      expect(harness.share.shared.single, contains(r'$ 41.000'));
      expect(harness.share.shared.single, contains('Andrés Carne de Res'));
    });

    testWidgets('"Registrar pago" preselects the debt of the outing', (
      tester,
    ) async {
      final harness = await _pump(tester, location: _detail('carne'));
      await tapAndSettle(tester, find.text('Registrar pago'));
      expect(find.text('Santiago te pagó'), findsOneWidget);
      await tapAndSettle(tester, find.text(r'Registrar pago · $ 41.000'));
      final payment = harness.movements
          .movementsOf(sampleGroupId)
          .lastWhere((m) => m.isPayment);
      expect(payment.appliedTo.single.targetId, 'carne-santi');
    });

    testWidgets('someone else paid: "Pagar mi parte"', (tester) async {
      await _pump(tester, location: _detail('beer'));
      expect(find.text(r'Debes $ 41.500'), findsOneWidget);
      expect(
        find.text(r'Carlos lleva $ 41.500 de $ 124.500 · 1 de 3'),
        findsOneWidget,
      );
      expect(find.text('tu parte · le debes a Carlos'), findsOneWidget);
      expect(find.text(r'Pagar mi parte · $ 41.500'), findsOneWidget);

      await tapAndSettle(tester, find.text(r'Pagar mi parte · $ 41.500'));
      expect(find.text('Le pagaste a Carlos'), findsOneWidget);
    });

    testWidgets('closed: no actions, the footnote', (tester) async {
      await _pump(tester, location: _detail('crepes-oct'));
      expect(find.text('Cerrada'), findsOneWidget);
      expect(find.text('PAGARON · 3'), findsOneWidget);
      expect(
        find.text(
          'Todos pagaron su parte. La salida se cerró sola y ya no suma en '
          'Saldos.',
        ),
        findsOneWidget,
      );
      expect(find.text('Recordarle'), findsNothing);
    });

    testWidgets('the author deletes it while nobody paid', (tester) async {
      final harness = await _pump(tester, location: _detail('crepes'));
      // Santi and Nico already paid: it cannot be deleted.
      await tapAndSettle(tester, find.byTooltip('Más opciones'));
      await tapAndSettle(tester, find.text('Eliminar'));
      expect(harness.outings.calls, isEmpty);
      expect(find.text('¿Eliminar la salida?'), findsNothing);
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      await _pump(
        tester,
        location: _detail('beer'),
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row of type Salida in Saldos opens the outing', (
      tester,
    ) async {
      await _pump(
        tester,
        location: AppRoutes.personBalanceFor('santi', sampleGroupId),
      );
      await tapAndSettle(tester, find.text('Andrés Carne de Res').first);
      expect(find.text(r'$ 246.000'), findsOneWidget);
    });
  });

  group('form', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(
        find.widgetWithText(TextField, 'Ej. Asado donde Feli'),
        'Asado donde Feli',
      );
      await tester.enterText(find.widgetWithText(TextField, r'$ 0'), '180000');
      await tester.pumpAndSettle();
    }

    testWidgets('only the user is checked; "Crear salida" waits', (
      tester,
    ) async {
      await _pump(tester, location: AppRoutes.newOuting);
      expect(find.text('PARTICIPANTES · 1 DE 9'), findsOneWidget);
      expect(find.text('Pagaste tú todo'), findsOneWidget);
      expect(
        find.text('Escribe el total y marca quiénes fueron.'),
        findsOneWidget,
      );
      await fill(tester);
      // One participant who is also the only payer: nobody owes anything.
      expect(
        tester
            .widget<FbuPrimaryButton>(
              find.widgetWithText(FbuPrimaryButton, 'Crear salida'),
            )
            .onPressed,
        isNull,
      );
      expect(
        find.text('Marca al menos a otra persona además de quien pagó.'),
        findsOneWidget,
      );
    });

    testWidgets('creates the outing, its debts and opens the detail', (
      tester,
    ) async {
      final harness = await _pump(tester, location: AppRoutes.newOuting);
      await fill(tester);
      await tapAndSettle(tester, find.text('Marcar todos'));
      expect(find.text('PARTICIPANTES · 9 DE 9'), findsOneWidget);
      expect(
        find.textContaining(r'$ 160.000', findRichText: true),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Crear salida'));
      expect(harness.outings.calls, ['create:ev1']);
      final debts = harness.outings.written['ev1']!;
      expect(debts, hasLength(8));
      expect(debts.fold(0, (sum, d) => sum + d.amount), 160000);
      final created = harness.movements
          .movementsOf(sampleGroupId)
          .where((m) => m.outingId == 'ev1');
      expect(created, hasLength(8));
      expect(created.every((m) => m.kind == DebtKind.outing), isTrue);
      // The form is replaced by the detail.
      expect(find.byType(OutingFormScreen), findsNothing);
      expect(find.text('Asado donde Feli'), findsOneWidget);
    });

    testWidgets('a guest takes part, owes nothing and the author records it', (
      tester,
    ) async {
      final harness = await pumpBalances(
        tester,
        location: AppRoutes.newOuting,
        movements: FakeMovementsRepository(sampleOutingMovements()),
        outings: sampleOutings(),
        contacts: const [sampleCarlos],
      );
      await fill(tester);
      await tapAndSettle(tester, find.text('Agregar persona externa').first);
      await tapAndSettle(tester, find.text('Tío Carlos'));
      expect(find.text('PARTICIPANTES · 2 DE 10'), findsOneWidget);
      expect(find.text('Persona externa'), findsOneWidget);
      expect(find.textContaining('no genera deudas'), findsOneWidget);

      await tapAndSettle(tester, find.text('Crear salida'));
      // The user paid and only the guest took part with them: no debts.
      expect(harness.outings.calls, ['create:ev1']);
      expect(harness.outings.written['ev1'], isEmpty);
      final carlos = ContactParty.idOf(sampleCarlos.id);
      final outing = harness.outings.outingOf('ev1')!;
      expect(outing.memberUids, [sampleMe]);
      expect(outing.guests.single.uid, carlos);
      expect(outing.guests.single.name, 'Tío Carlos');
      expect(outing.shareOf(carlos), 90000);

      // The detail shows the guest; the author registers their debt.
      expect(find.text('PERSONAS EXTERNAS · 1'), findsOneWidget);
      await tapAndSettle(tester, find.text('Tío Carlos'));
      expect(find.text('Registrar deuda'), findsWidgets);
      await tapAndSettle(
        tester,
        find.widgetWithText(FbuPrimaryButton, 'Registrar deuda'),
      );
      final debt = harness.contactMovements.movements.single;
      expect(debt.debtorUid, carlos);
      expect(debt.amount, 90000);
      expect(debt.outingId, 'ev1');
      expect(debt.concept, 'Asado donde Feli');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('a share set by hand and "Partes iguales"', (tester) async {
      await _pump(tester, location: AppRoutes.newOuting);
      await fill(tester);
      await tapAndSettle(tester, find.text('Marcar todos'));
      await tapAndSettle(
        tester,
        find.bySemanticsLabel('Editar la parte de Juliana Pardo'),
      );
      expect(find.text('Parte de Juliana'), findsOneWidget);
      await tester.enterText(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(TextField),
            )
            .first,
        '20000',
      );
      await tapAndSettle(tester, find.text('Guardar'));
      expect(find.text('Editado'), findsOneWidget);
      expect(find.text('Partes iguales'), findsOneWidget);
      // 160.000 / 8 others = 20.000 each.
      expect(find.text(r'$ 20.000'), findsNWidgets(9));

      await tapAndSettle(tester, find.text('Partes iguales'));
      expect(find.text('Editado'), findsNothing);
    });

    testWidgets('"+" gives a person a second part', (tester) async {
      await _pump(tester, location: AppRoutes.newOuting);
      await fill(tester);
      await tapAndSettle(tester, find.text('Marcar todos'));
      // 180.000 / 9 people = 20.000 each.
      expect(find.text(r'$ 20.000'), findsNWidgets(9));
      expect(find.byIcon(Icons.add), findsNWidgets(9));

      await tapAndSettle(tester, find.byIcon(Icons.add).at(1));
      // 10 parts of 18.000: one person with 36.000, the other 8 with 18.000.
      expect(find.text('×2'), findsOneWidget);
      expect(find.text(r'$ 36.000'), findsOneWidget);
      expect(find.text(r'$ 18.000'), findsNWidgets(8));
      expect(find.text('Partes iguales'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.remove).at(1));
      expect(find.text(r'$ 20.000'), findsNWidgets(9));

      await tapAndSettle(tester, find.byIcon(Icons.add).at(1));
      await tapAndSettle(tester, find.text('Partes iguales'));
      expect(find.text('×2'), findsNothing);
      expect(find.text(r'$ 20.000'), findsNWidgets(9));
    });

    testWidgets('a share set by hand has no stepper', (tester) async {
      await _pump(tester, location: AppRoutes.newOuting);
      await fill(tester);
      await tapAndSettle(tester, find.text('Marcar todos'));
      await tapAndSettle(
        tester,
        find.bySemanticsLabel('Editar la parte de Juliana Pardo'),
      );
      await tester.enterText(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(TextField),
            )
            .first,
        '20000',
      );
      await tapAndSettle(tester, find.text('Guardar'));
      expect(find.byIcon(Icons.add), findsNWidgets(8));
      expect(find.byIcon(Icons.remove), findsNWidgets(8));
    });

    testWidgets('no overflow at 130 % text on 360×640', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.newOuting,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
