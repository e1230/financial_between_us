import '../../contacts/data/contact_movements_repository.dart';
import '../../contacts/domain/contact_party.dart';
import '../../outings/domain/group_outing.dart';
import '../domain/ledger_movement.dart';
import '../domain/payment_allocation.dart';
import 'movements_repository.dart';
import 'receipt_picker.dart';
import 'receipt_uploader.dart';

/// What the balances screens do with movements: upload the attached image
/// first (if it fails, nothing is saved) and then write.
///
/// Movements of the [ContactLedger] (with people without an account) go to
/// the private [contacts] ledger, which notifies nobody; the rest go to
/// their group.
class MovementActions {
  MovementActions({
    required this.repository,
    required this.contacts,
    required this.uploader,
  });

  final MovementsRepository repository;
  final ContactMovementsRepository contacts;
  final ReceiptUploader uploader;

  Future<MovementAttachment> _upload(
    PickedReceipt receipt, {
    required String groupId,
    required String me,
  }) => ContactLedger.isContacts(groupId)
      ? uploader.uploadForContacts(receipt.path, uid: me)
      : uploader.upload(receipt.path, groupId: groupId);

  /// [payerUid] paid [receiverUid] what [allocations] say; [me] is one of
  /// them. Allocations of different groups become one payment per group,
  /// with the same account, note, date and image. Returns their ids.
  Future<List<String>> registerPayment({
    required String me,
    required String payerUid,
    required String receiverUid,
    required List<Allocation> allocations,
    required DateTime date,
    AccountSnapshot? account,
    String? note,
    PickedReceipt? receipt,
  }) async {
    if (allocations.isEmpty) {
      throw ArgumentError.value(allocations, 'allocations', 'empty');
    }
    final byGroup = <String, List<Allocation>>{};
    for (final a in allocations) {
      byGroup.putIfAbsent(a.item.groupId, () => []).add(a);
    }
    final attachment = receipt == null
        ? null
        : await _upload(receipt, groupId: byGroup.keys.first, me: me);
    final payments = [
      for (final MapEntry(key: groupId, value: parts) in byGroup.entries)
        LedgerMovement(
          id: '',
          groupId: groupId,
          type: LedgerMovementType.payment,
          debtorUid: payerUid,
          creditorUid: receiverUid,
          amount: parts.fold(0, (sum, a) => sum + a.amount),
          appliedTo: [for (final a in parts) a.toApplication()],
          account: account,
          note: _clean(note),
          attachment: attachment,
          date: date,
          createdBy: me,
        ),
    ];
    // A contact is never in a group, so a payment to one is a single
    // movement of the contacts ledger.
    if (payments.any((p) => ContactLedger.isContacts(p.groupId))) {
      return [for (final p in payments) await contacts.register(p)];
    }
    return repository.registerPayments(payments);
  }

  /// [me] registers that [debtorUid] owes [creditorUid] [amount] in
  /// [groupId]: of [outing], or direct without one. Returns its id.
  ///
  /// In the [ContactLedger] the debt is always direct: [outing] (the outing
  /// the contact went to) is only kept as its name and id.
  Future<String> registerDebt({
    required String me,
    required String groupId,
    required String debtorUid,
    required String creditorUid,
    required int amount,
    required String concept,
    required DateTime date,
    GroupOuting? outing,
    PickedReceipt? receipt,
  }) async {
    final attachment = receipt == null
        ? null
        : await _upload(receipt, groupId: groupId, me: me);
    final isContacts = ContactLedger.isContacts(groupId);
    // DECISIÓN: "Registrar deuda" only links outings, never events: the debts
    // of an event come from its settlement (closing it), so a hand-written
    // one cannot add to what the event says.
    final debt = LedgerMovement(
      id: '',
      groupId: groupId,
      type: LedgerMovementType.debt,
      debtorUid: debtorUid,
      creditorUid: creditorUid,
      amount: amount,
      kind: outing == null || isContacts ? DebtKind.direct : DebtKind.outing,
      outingId: outing?.id,
      outingName: outing?.name,
      concept: concept.trim(),
      attachment: attachment,
      date: date,
      createdBy: me,
    );
    return isContacts ? contacts.register(debt) : repository.registerDebt(debt);
  }

  Future<void> reject({
    required LedgerMovement movement,
    required String me,
    required RejectReason reason,
    String? note,
  }) => repository.reject(
    movement: movement,
    uid: me,
    reason: reason,
    note: _clean(note),
  );

  Future<void> delete({required LedgerMovement movement, required String me}) =>
      ContactLedger.isContacts(movement.groupId)
      ? contacts.delete(movement: movement, uid: me)
      : repository.delete(movement: movement, uid: me);

  /// Contact movements are only ever seen by their author: nothing to mark.
  Future<void> markSeen({
    required LedgerMovement movement,
    required String me,
  }) async {
    if (ContactLedger.isContacts(movement.groupId)) return;
    await repository.markSeen(movement: movement, uid: me);
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
