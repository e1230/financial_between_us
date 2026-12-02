import 'package:financial_between_us/core/router/app_router.dart';
import 'package:financial_between_us/core/widgets/fbu_primary_button.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/contacts_fakes.dart';
import '../../support/movements_fakes.dart';
import '../balances/balances_harness.dart';

final String _carlos = ContactParty.idOf(sampleCarlos.id);

/// Tío Carlos owes the user $ 50.000; Laura is even.
List<LedgerMovement> _carlosOwes() => [
  contactMovement(
    id: 'cd1',
    type: LedgerMovementType.debt,
    debtor: _carlos,
    creditor: sampleMe,
    amount: 50000,
    me: sampleMe,
    concept: 'Préstamo',
  ),
];

Finder _primary(String label) =>
    find.widgetWithText(FbuPrimaryButton, label).last;

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  group('Saldos › Externos', () {
    testWidgets('without contacts it invites to add the first one', (
      tester,
    ) async {
      final h = await pumpBalances(tester);
      await tapAndSettle(tester, find.text('Externos'));
      expect(find.text('Sin personas externas'), findsOneWidget);

      await tapAndSettle(tester, _primary('Agregar persona'));
      expect(find.text('Nueva persona'), findsOneWidget);
      // The name is required.
      await tapAndSettle(tester, _primary('Agregar persona'));
      expect(find.text('Escribe un nombre.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Ej.: Tío Carlos'),
        'Tío Carlos',
      );
      await tapAndSettle(tester, _primary('Agregar persona'));
      expect(h.contacts.calls, ['create:Tío Carlos']);
      expect(find.text('Persona agregada'), findsOneWidget);
      // Even with the user: "A paz y salvo" (collapsed).
      expect(find.text('A PAZ Y SALVO · 1'), findsOneWidget);
      expect(find.text('Sin personas externas'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('their balances, apart from the groups', (tester) async {
      await pumpBalances(
        tester,
        contacts: const [sampleCarlos, sampleLaura],
        contactMovements: _carlosOwes(),
      );
      await tapAndSettle(tester, find.text('Externos'));
      expect(find.text('TE DEBEN · 1'), findsOneWidget);
      expect(find.text('Tío Carlos'), findsOneWidget);
      expect(find.text(r'$ 50.000'), findsWidgets);
      expect(find.text('A tu favor en personas externas'), findsOneWidget);
      // The groups are not part of it.
      expect(find.text('Santiago Ruiz'), findsNothing);
    });
  });

  group('the balance with a contact', () {
    testWidgets('a payment goes to the private ledger only', (tester) async {
      final h = await pumpBalances(
        tester,
        location: AppRoutes.contactBalanceFor(sampleCarlos.id),
        contacts: const [sampleCarlos],
        contactMovements: _carlosOwes(),
      );
      expect(find.text('Tío Carlos'), findsWidgets);
      expect(find.text('Persona externa'), findsOneWidget);
      final groupCalls = [...h.movements.calls];

      await tapAndSettle(tester, find.text('Registrar pago'));
      expect(
        find.text('Solo tú ves este registro. No se le avisa a nadie.'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text(r'Registrar pago · $ 50.000'));
      expect(h.contactMovements.calls, ['register:payment:cm1']);
      final payment = h.contactMovements.movements.last;
      expect(payment.debtorUid, _carlos);
      expect(payment.creditorUid, sampleMe);
      expect(payment.appliedTo.single.targetId, 'cd1');
      expect(h.movements.calls, groupCalls);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('a debt with an image uploads it to the user\'s folder', (
      tester,
    ) async {
      final h = await pumpBalances(
        tester,
        location: AppRoutes.contactBalanceFor(sampleLaura.id),
        contacts: const [sampleLaura],
      );
      await tapAndSettle(tester, find.text('Registrar deuda'));
      // No groups nor outings to choose.
      expect(find.text('Salida (opcional)'), findsNothing);
      await tester.enterText(find.byType(TextField).first, '15000');
      await tester.enterText(find.byType(TextField).last, 'Taxi');
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Adjuntar imagen'));
      await tapAndSettle(tester, find.text('Elegir de la galería'));
      await tapAndSettle(tester, _primary('Registrar deuda'));

      expect(h.uploader.uploads, ['contacts/$sampleMe:/tmp/recibo.jpg']);
      final debt = h.contactMovements.movements.single;
      expect(debt.groupId, ContactLedger.id);
      expect(debt.debtorUid, ContactParty.idOf(sampleLaura.id));
      expect(debt.amount, 15000);
      expect(debt.kind, DebtKind.direct);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('it cannot be deleted while something is pending', (
      tester,
    ) async {
      final h = await pumpBalances(
        tester,
        location: AppRoutes.contactBalanceFor(sampleCarlos.id),
        contacts: const [sampleCarlos],
        contactMovements: _carlosOwes(),
      );
      await tapAndSettle(tester, find.byTooltip('Opciones'));
      await tapAndSettle(tester, find.text('Eliminar'));
      expect(find.textContaining('Aún hay'), findsOneWidget);
      await tapAndSettle(tester, find.text('Entendido'));
      expect(h.contacts.calls, isEmpty);
    });

    testWidgets('an even contact is deleted and the screen closes', (
      tester,
    ) async {
      final h = await pumpBalances(
        tester,
        location: AppRoutes.contacts,
        contacts: const [sampleLaura],
      );
      await tapAndSettle(tester, find.text('Laura Gómez'));
      await tapAndSettle(tester, find.byTooltip('Opciones'));
      await tapAndSettle(tester, find.text('Eliminar'));
      expect(find.text('¿Eliminar a Laura Gómez?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Eliminar').last);
      expect(h.contacts.calls, ['delete:laura']);
      expect(find.text('Sin personas externas'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('the Home picker offers the contacts too', (tester) async {
    final h = await pumpBalances(
      tester,
      location: AppRoutes.home,
      contacts: const [sampleCarlos],
      contactMovements: _carlosOwes(),
    );
    await tapAndSettle(tester, find.text('Agregar ingreso'));
    expect(find.text('PERSONAS EXTERNAS'), findsOneWidget);
    await tapAndSettle(tester, find.text('Tío Carlos'));
    await tapAndSettle(tester, find.text(r'Registrar pago · $ 50.000'));
    expect(h.contactMovements.calls, ['register:payment:cm1']);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('no overflow at 130 % text on 360×640', (tester) async {
    await pumpBalances(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
      contacts: const [sampleCarlos, sampleLaura],
      contactMovements: _carlosOwes(),
    );
    await tapAndSettle(tester, find.text('Externos'));
    expect(tester.takeException(), isNull);
  });
}
