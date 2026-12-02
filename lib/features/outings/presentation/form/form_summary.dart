import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/outing_splitter.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../../domain/bill_draft.dart';

/// Message of the first [SplitIssue] the user can fix in the form.
String? splitIssueMessage(List<SplitIssue> issues) {
  for (final issue in issues) {
    final message = switch (issue) {
      SplitFixedExceedTotal() => OutingsStrings.fixedExceedTotal,
      SplitSharesMissing(:final amount) => OutingsStrings.sharesMissing(amount),
      SplitSharesSurplus(:final amount) => OutingsStrings.sharesSurplus(amount),
      SplitMarksExceedTotal(:final amount) => OutingsStrings.marksExceedTotal(
        amount,
      ),
      SplitTooFewParticipants() => OutingsStrings.tooFewParticipants,
      SplitPayersMismatch() => OutingsStrings.payersMismatch,
      SplitTotalRequired() => null,
    };
    if (message != null) return message;
  }
  return null;
}

/// The line above "Crear salida": what the user will be owed ("Te deberán
/// **$ 148.000** entre 5 personas · partes de $ 32.000") or owe, or what is
/// still missing. Cross-fades (150 ms) when it changes; problems are
/// announced by screen readers.
class FormSummary extends ConsumerWidget {
  const FormSummary({
    super.key,
    required this.draft,
    required this.split,
    required this.me,
    this.customLine,
  });

  final BillDraft draft;
  final OutingSplit split;
  final String me;

  /// The line to show instead of the default one when the bill is valid
  /// (a section says "6 partes de $ 55.000 · te toca $ 55.000"); `null`
  /// keeps the default.
  final List<InlineSpan>? Function(BillDraft draft, OutingSplit split)?
  customLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final total = draft.total ?? 0;

    final List<InlineSpan> spans;
    var problem = false;
    final issue = splitIssueMessage(split.issues);
    if (total <= 0 || draft.checked.isEmpty) {
      spans = [const TextSpan(text: OutingsStrings.summaryEmpty)];
    } else if (issue != null) {
      problem = true;
      spans = [TextSpan(text: issue)];
    } else if (customLine?.call(draft, split) case final custom?) {
      spans = custom;
    } else {
      final debts = OutingSplitter.debtsOf(
        total: total,
        payers: draft.payers,
        participants: split.participants,
      );
      final owedToMe = debts
          .where((d) => d.creditorUid == me)
          .fold(0, (sum, d) => sum + d.amount);
      final iOwe = debts.where((d) => d.debtorUid == me).toList();
      final owing = {
        for (final d in debts)
          if (d.creditorUid == me) d.debtorUid,
      };
      if (owedToMe > 0) {
        spans = [
          const TextSpan(text: OutingsStrings.owedToYouPrefix),
          TextSpan(
            text: MoneyFormat.format(owedToMe),
            style: styles.summary.copyWith(
              color: tokens.positive,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: OutingsStrings.owedToYouSuffix(
              owing.length,
              split.equalShare,
            ),
          ),
        ];
      } else if (iOwe.isNotEmpty) {
        final amount = iOwe.fold(0, (sum, d) => sum + d.amount);
        final creditors = {for (final d in iOwe) d.creditorUid};
        spans = [
          TextSpan(
            text: creditors.length == 1
                ? OutingsStrings.youWillOwe(
                    amount,
                    firstNameOf(ref, creditors.single, me: me),
                  )
                : OutingsStrings.youWillOweMany(amount, creditors.length),
          ),
        ];
      } else {
        final owed = debts.fold(0, (sum, d) => sum + d.amount);
        final payer = draft.singlePayer;
        spans = [
          TextSpan(
            text: payer == null
                ? OutingsStrings.summaryEmpty
                : OutingsStrings.othersWillOwe(
                    owed,
                    firstNameOf(ref, payer, me: me),
                  ),
          ),
        ];
      }
    }

    final marked = draft.markedTotal;
    if (marked > 0 && !problem && total > marked) {
      spans.insertAll(0, [
        TextSpan(text: OutingsStrings.markedSummary(marked)),
        const TextSpan(text: '\n'),
      ]);
    }
    final text = Text.rich(
      TextSpan(children: spans),
      key: ValueKey(spans.map((s) => s.toPlainText()).join()),
      style: styles.summary.copyWith(color: problem ? tokens.warning : null),
    );
    return Semantics(
      liveRegion: problem,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? OutingsMetrics.reducedFade
            : OutingsMetrics.summaryFade,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, ?current],
        ),
        child: text,
      ),
    );
  }
}
