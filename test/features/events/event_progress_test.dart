import 'package:financial_between_us/features/balances/domain/debt.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/events/domain/event_progress.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/events_fakes.dart';
import '../../support/movements_fakes.dart';

EventProgress _of(
  GroupEvent event, {
  String me = sampleMe,
  List<LedgerMovement> movements = const [],
  Iterable<LedgerMovement>? eventDebts,
}) => EventProgress.of(
  event: event,
  sections: [
    for (final s in sampleEventSections())
      if (s.eventId == event.id) s,
  ],
  movements: movements,
  me: me,
  eventDebts: eventDebts,
);

void main() {
  group('an open event', () {
    final progress = _of(leyvaEvent());

    test('is open and shows the preview of the settlement', () {
      expect(progress.phase, EventPhase.open);
      expect(progress.isOpen, isTrue);
      expect(progress.transferCount, 4);
      expect(progress.transferTotal, 495000);
      expect(progress.naivePairs, 24);
      expect(
        [for (final r in progress.rows) r.state],
        [for (var i = 0; i < 4; i++) TransferState.preview],
      );
      expect(progress.rows.first.from, 'santi');
      expect(progress.rows.first.to, sampleMe);
    });

    test('the standing of the user is projected', () {
      expect(progress.standing?.kind, EventStandingKind.owedProjected);
      expect(progress.standing?.amount, 375000);
      final nico = _of(leyvaEvent(), me: 'nico');
      expect(nico.standing?.kind, EventStandingKind.oweProjected);
      expect(nico.standing?.amount, 170000);
    });

    test('someone who is not in it has no standing to show', () {
      final outsider = _of(leyvaEvent(), me: 'laura');
      expect(outsider.standing?.kind, EventStandingKind.notParticipant);
    });

    test('the total and the sections', () {
      expect(progress.ledger.total, 1350000);
      expect(progress.sections.map((s) => s.name), [
        'Hospedaje',
        'Gasolina y peajes',
        'Mercado',
        'Cena del sábado',
      ]);
    });

    test('permissions: who adds, edits, closes and reopens', () {
      expect(progress.canAddSection(sampleMe), isTrue);
      expect(progress.canAddSection('nico'), isTrue);
      expect(progress.canAddSection('laura'), isFalse);
      // Who added a section, or the author, edits it.
      final cena = progress.sections.last;
      expect(progress.canEditSection('valen', cena), isTrue);
      expect(progress.canEditSection(sampleMe, cena), isTrue);
      expect(progress.canEditSection('nico', cena), isFalse);
      expect(progress.canEdit, isTrue);
      expect(progress.canClose, isTrue);
      expect(progress.canReopen, isFalse);
      final other = _of(leyvaEvent(), me: 'nico');
      expect(other.canEdit, isFalse);
      expect(other.canClose, isFalse);
    });

    test('it can be deleted: nothing was paid', () {
      expect(progress.canDelete, isTrue);
    });
  });

  group('a closed event', () {
    final movements = sampleEventMovements();

    test('Dani: closed with payments pending, 5 of 7 paid', () {
      final progress = _of(daniEvent().event, movements: movements);
      expect(progress.phase, EventPhase.closed);
      expect(progress.transferCount, 7);
      expect(progress.paidCount, 5);
      expect(progress.transferTotal, 290000);
      expect(progress.transferPaid, 205000);
      expect(progress.fraction, closeTo(205000 / 290000, 1e-9));
      expect(progress.standing?.kind, EventStandingKind.owed);
      expect(progress.standing?.amount, 41000);
      expect(progress.ledger.total, 486000);
    });

    test('Melgar: the user owes what is pending', () {
      final progress = _of(melgarEvent().event, movements: movements);
      expect(progress.phase, EventPhase.closed);
      expect(progress.paidCount, 3);
      expect(progress.transferCount, 5);
      expect(progress.transferPaid, 196000);
      expect(progress.transferTotal, 326000);
      expect(progress.standing?.kind, EventStandingKind.owe);
      expect(progress.standing?.amount, 64000);
      expect(progress.pendingFor(sampleMe), -64000);
    });

    test('a closed event is locked', () {
      final progress = _of(daniEvent().event, movements: movements);
      expect(progress.canAddSection(sampleMe), isFalse);
      expect(
        progress.canEditSection(sampleMe, progress.sections.first),
        isFalse,
      );
      expect(progress.canEdit, isFalse);
      expect(progress.canClose, isFalse);
      // Only its author reopens it.
      expect(progress.canReopen, isFalse);
      final author = _of(daniEvent().event, me: 'dani', movements: movements);
      expect(author.canReopen, isTrue);
    });

    test('with payments it cannot be deleted', () {
      expect(_of(daniEvent().event, movements: movements).canDelete, isFalse);
    });

    test('closed without payments it can be deleted', () {
      final event = daniEvent().event;
      final onlyDebts = [
        for (final m in movements)
          if (m.isDebt) m,
      ];
      expect(_of(event, movements: onlyDebts).canDelete, isTrue);
    });
  });

  group('a settled event', () {
    test('every payment paid: settled', () {
      final settled = settledEvents().first;
      final progress = _of(settled.event, movements: settled.movements);
      expect(progress.phase, EventPhase.settled);
      expect(progress.isSettled, isTrue);
      expect(progress.paidCount, progress.transferCount);
      expect(progress.fraction, 1);
      expect(progress.standing, isNull);
    });

    test('a closed event with nothing to pay is settled', () {
      final event = leyvaEvent().copyWith(
        status: EventStatus.closed,
        settlementVersion: 1,
      );
      final progress = _of(event);
      expect(progress.phase, EventPhase.settled);
      expect(progress.rows, isEmpty);
      expect(progress.fraction, 1);
    });
  });

  group('rejections and reopening', () {
    test('a rejected payment keeps it closed and is flagged', () {
      final dani = daniEvent();
      final rejected = [
        for (final m in dani.movements)
          if (m.id == 'dani-d1')
            m.copyWith(status: MovementStatus.rejected)
          else
            m,
      ];
      final active = [
        for (final m in rejected)
          if (m.isActive) m,
      ];
      final progress = _of(dani.event, movements: active, eventDebts: rejected);
      expect(progress.hasRejected, isTrue);
      expect(progress.phase, EventPhase.closed);
      expect(
        progress.rows.where((r) => r.state == TransferState.rejected),
        hasLength(1),
      );
    });

    test(
      'with only the active movements a missing payment counts as pending',
      () {
        final dani = daniEvent();
        final active = [
          for (final m in dani.movements)
            if (m.id != 'dani-d1') m,
        ];
        final progress = _of(dani.event, movements: active);
        expect(progress.phase, EventPhase.closed);
        expect(progress.hasRejected, isFalse);
      },
    );

    test('reopened: the preview respects what was paid', () {
      final dani = daniEvent();
      final reopened = dani.event.copyWith(status: EventStatus.open);
      final progress = _of(reopened, movements: dani.movements);
      expect(progress.phase, EventPhase.open);
      // Paid debts stay (kept) and the rest is worked out again.
      expect(
        progress.rows.where((r) => r.state == TransferState.paid),
        hasLength(5),
      );
      expect(progress.plan.kept, hasLength(5));
      expect(progress.event.hasBeenClosed, isTrue);
    });
  });

  test('the transfers as plain debts', () {
    final progress = _of(leyvaEvent());
    expect(
      progress.transfers.first,
      const Debt(fromUid: 'santi', toUid: sampleMe, amount: 220000),
    );
  });
}
