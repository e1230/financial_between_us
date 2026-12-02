import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../groups/data/groups_providers.dart';
import '../../data/outings_providers.dart';
import '../../domain/bill_draft.dart';
import '../../domain/outing_progress.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import 'bill_form.dart';

/// "Nueva salida" (or "Editar salida" with [outingId]): full screen over the
/// shell, without the arc (it is a form). It loads who can take part and the
/// outing being edited, and saves it with `OutingActions`; the form itself is
/// the [BillForm].
///
/// [groupId] is the group of the outing; the active group when `null`.
class OutingFormScreen extends ConsumerWidget {
  const OutingFormScreen({super.key, this.groupId, this.outingId});

  final String? groupId;
  final String? outingId;

  bool get _isEdit => outingId != null;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required BillDraft draft,
    required String groupId,
    required List<String> members,
    required String me,
    required OutingProgress? editing,
  }) async {
    final actions = ref.read(outingActionsProvider);
    final original = editing?.outing;
    final outing = draft.toOuting(
      id: original?.id ?? '',
      groupId: groupId,
      createdBy: original?.createdBy ?? me,
      members: members,
    );
    if (editing != null) {
      final failed = await actions.update(
        progress: editing,
        outing: outing,
        me: me,
        photos: draft.photos,
      );
      if (!context.mounted) return;
      unawaited(HapticFeedback.lightImpact());
      FbuToast.show(
        context,
        failed > 0
            ? OutingsStrings.photosNotUploaded(failed)
            : OutingsStrings.changesSaved,
        position: FbuToastPosition.aboveActions,
      );
      Navigator.of(context).pop();
      return;
    }
    final saved = await actions.create(outing, photos: draft.photos);
    if (!context.mounted) return;
    unawaited(HapticFeedback.lightImpact());
    FbuToast.show(
      context,
      saved.failedPhotos > 0
          ? OutingsStrings.photosNotUploaded(saved.failedPhotos)
          : OutingsStrings.created(
              outing.memberUids.where((u) => u != me).length,
            ),
      position: FbuToastPosition.aboveActions,
    );
    context.pushReplacement(AppRoutes.outingDetailFor(groupId, saved.id));
  }

  /// People who left the group keep their place in an edited outing.
  static List<String> _membersOf(
    List<String> groupMembers,
    OutingProgress? editing,
  ) => [
    ...groupMembers,
    for (final uid in editing?.outing.memberUids ?? const <String>[])
      if (!groupMembers.contains(uid)) uid,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final gid = groupId ?? ref.watch(activeGroupProvider).value?.id;
    final id = outingId;
    final editing = gid == null || id == null
        ? null
        : ref.watch(outingDetailProvider(gid, id)).value;
    final groupMembers = gid == null
        ? null
        : ref.watch(outingMemberUidsProvider(gid)).value;

    if (gid == null ||
        me.isEmpty ||
        groupMembers == null ||
        (_isEdit && editing == null)) {
      return const BillFormLoading();
    }
    final members = _membersOf(groupMembers, editing);
    return BillForm(
      initialDraft: editing != null
          ? BillDraft.of(editing.outing)
          : BillDraft.newFor(payer: me, checked: [me], date: DateTime.now()),
      members: members,
      me: me,
      isEdit: _isEdit,
      heading: _isEdit ? OutingsStrings.editOuting : OutingsStrings.newOuting,
      barTitle: _isEdit ? OutingsStrings.editOuting : OutingsStrings.newOuting,
      nameLabel: OutingsStrings.name,
      nameHint: OutingsStrings.nameHint,
      totalLabel: OutingsStrings.total,
      submitLabel: _isEdit
          ? OutingsStrings.saveChanges
          : OutingsStrings.createOuting,
      loadingLabel: _isEdit ? OutingsStrings.saving : OutingsStrings.creating,
      discardTitle: OutingsStrings.discardTitle,
      onSubmit: (draft) => _save(
        context,
        ref,
        draft: draft,
        groupId: gid,
        members: members,
        me: me,
        editing: editing,
      ),
    );
  }
}

/// The form while what it needs loads: a spinner and the × to leave.
class BillFormLoading extends StatelessWidget {
  const BillFormLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: [
          const Center(child: CircularProgressIndicator()),
          Positioned(
            top: top + tokens.space1,
            right: tokens.space1,
            child: IconButton(
              tooltip: OutingsStrings.close,
              constraints: const BoxConstraints.tightFor(
                width: OutingsMetrics.closeButton,
                height: OutingsMetrics.closeButton,
              ),
              color: tokens.textPrimary,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}
