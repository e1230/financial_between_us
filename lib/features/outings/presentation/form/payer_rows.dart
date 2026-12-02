import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_checkbox.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// One person of "Una persona": a radio, the avatar and the name.
class PayerRadioRow extends ConsumerWidget {
  const PayerRadioRow({
    super.key,
    required this.uid,
    required this.me,
    required this.selected,
    required this.onTap,
  });

  final String uid;
  final String me;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final profile = ref.watch(userProfileProvider(uid)).value;
    final name = uid == me ? OutingsStrings.you : fullNameOf(profile);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: SizedBox(
          height: OutingsMetrics.payerOptionHeight,
          child: Row(
            children: [
              SizedBox(width: tokens.space1),
              Container(
                width: OutingsMetrics.radio,
                height: OutingsMetrics.radio,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? tokens.accent : tokens.switchOffBorder,
                    width: OutingsMetrics.focusBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? Container(
                        width: OutingsMetrics.radioDot,
                        height: OutingsMetrics.radioDot,
                        decoration: BoxDecoration(
                          color: tokens.accent,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: tokens.space2),
              PersonAvatar(
                profile: profile,
                size: OutingsMetrics.participantAvatar,
              ),
              const SizedBox(width: OutingsMetrics.personRowGap),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.rowTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One person of "Varias personas": a checkbox, the avatar, the name and,
/// when checked, what they put (112 × 40, right aligned, green border while
/// focused).
class PayerAmountRow extends ConsumerWidget {
  const PayerAmountRow({
    super.key,
    required this.uid,
    required this.me,
    required this.checked,
    required this.controller,
    required this.focusNode,
    required this.onToggle,
    required this.onChanged,
  });

  final String uid;
  final String me;
  final bool checked;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onToggle;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final profile = ref.watch(userProfileProvider(uid)).value;
    final name = uid == me ? OutingsStrings.you : fullNameOf(profile);
    return SizedBox(
      height: OutingsMetrics.payerOptionHeight,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              checked: checked,
              label: name,
              excludeSemantics: true,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.space2),
                  child: Row(
                    children: [
                      FbuCheckbox(
                        checked: checked,
                        duration: OutingsMetrics.checkboxFill,
                        uncheckedBorder: tokens.switchOffBorder,
                        uncheckedFill: tokens.surfaceVariant,
                        borderWidth: OutingsMetrics.focusBorder,
                      ),
                      SizedBox(width: tokens.space2),
                      PersonAvatar(
                        profile: profile,
                        size: OutingsMetrics.participantAvatar,
                      ),
                      const SizedBox(width: OutingsMetrics.personRowGap),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowTitle.copyWith(
                            color: checked
                                ? tokens.textPrimary
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (checked)
            Padding(
              padding: EdgeInsets.only(right: tokens.space2),
              child: ListenableBuilder(
                listenable: focusNode,
                builder: (context, _) => Container(
                  width: OutingsMetrics.payerAmountWidth,
                  height: OutingsMetrics.payerAmountHeight,
                  padding: EdgeInsets.symmetric(horizontal: tokens.space2),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: tokens.background,
                    borderRadius: BorderRadius.circular(tokens.radiusCard),
                    border: Border.all(
                      color: focusNode.hasFocus
                          ? tokens.accent
                          : Colors.transparent,
                      width: OutingsMetrics.focusBorder,
                    ),
                  ),
                  child: Semantics(
                    label: OutingsStrings.amountOf(name),
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.right,
                      inputFormatters: const [PesosInputFormatter()],
                      style: styles.rowAmount,
                      cursorColor: tokens.accent,
                      onChanged: (text) =>
                          onChanged(PesosInputFormatter.parse(text)),
                      decoration: InputDecoration.collapsed(
                        hintText: PesosInputFormatter.format(0),
                        hintStyle: styles.rowAmount.copyWith(
                          color: tokens.textDisabled,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
