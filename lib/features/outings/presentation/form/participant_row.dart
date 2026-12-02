import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_checkbox.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../contacts/domain/contact_party.dart';
import '../outing_guests.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import 'participant_sub.dart';
import 'share_button.dart';
import 'units_stepper.dart';

/// A member in "PARTICIPANTES": the checkbox, the avatar, the name ("Tú"),
/// "@usuario" (or "tu parte", or "Editado" and the note) and their share,
/// which counts to its new value and opens the sheet to set it by hand.
/// Checked and without a share set by hand, a [UnitsStepper] under the name
/// sets how many parts of the bill are theirs.
/// Unchecked, the row is dimmed and shows "—". A guest (a person without
/// an account, from `OutingGuestsScope`) says "Persona externa"; unchecking
/// them removes them.
class ParticipantRow extends ConsumerWidget {
  const ParticipantRow({
    super.key,
    required this.uid,
    required this.me,
    required this.checked,
    required this.share,
    required this.fixed,
    required this.note,
    required this.onToggle,
    required this.onEditShare,
    this.units = 1,
    this.onUnitsChanged,
    this.marks = 0,
    this.consumed = 0,
  });

  /// Prices marked for them on the photos, and their sum.
  final int marks;
  final int consumed;

  final String uid;
  final String me;
  final bool checked;
  final int share;
  final bool fixed;
  final String? note;
  final VoidCallback? onToggle;
  final VoidCallback? onEditShare;

  /// Parts of the bill that are theirs, and how to change them (the stepper
  /// shows only while checked and without a share set by hand).
  final int units;
  final ValueChanged<int>? onUnitsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final fade = reduceMotion
        ? OutingsMetrics.reducedFade
        : OutingsMetrics.editedFade;
    final profile = outingPersonOf(context, ref, uid);
    final isGuest = ContactParty.isContact(uid);
    final isMe = uid == me;
    final name = isMe ? OutingsStrings.you : PersonNames.full(profile);
    final nickname = PersonNames.nickname(profile);
    final edited = checked && fixed;

    final Widget amount = checked
        ? ShareButton(
            share: share,
            edited: edited,
            semanticsLabel: OutingsStrings.editShareOf(name),
            onTap: onEditShare,
          )
        : SizedBox(
            height: OutingsMetrics.amountButtonHeight,
            child: Center(
              child: Text(OutingsStrings.noShare, style: styles.rowAmount),
            ),
          );

    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: OutingsMetrics.participantMinHeight,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              checked: checked,
              label: [
                OutingsStrings.participantLabel(
                  name: name,
                  checked: checked,
                  share: checked ? share : null,
                  edited: edited,
                  units: edited ? 1 : units,
                ),
                if (isGuest) OutingsStrings.guest,
              ].join(', '),
              excludeSemantics: true,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.space2,
                    tokens.space1,
                    tokens.space1,
                    tokens.space1,
                  ),
                  child: AnimatedOpacity(
                    duration: fade,
                    opacity: checked ? 1 : OutingsMetrics.uncheckedOpacity,
                    child: Row(
                      children: [
                        FbuCheckbox(
                          checked: checked,
                          duration: OutingsMetrics.checkboxFill,
                          uncheckedBorder: tokens.switchOffBorder,
                          uncheckedFill: tokens.surface,
                          borderWidth: OutingsMetrics.checkboxBorder,
                        ),
                        SizedBox(width: tokens.space2),
                        PersonAvatar(
                          profile: profile,
                          size: OutingsMetrics.participantAvatar,
                        ),
                        const SizedBox(width: OutingsMetrics.personRowGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: styles.rowTitle,
                              ),
                              AnimatedSwitcher(
                                duration: fade,
                                child: ParticipantSub(
                                  key: ValueKey(edited),
                                  edited: edited,
                                  note: note,
                                  marks: marks,
                                  consumed: consumed,
                                  isMe: isMe,
                                  isGuest: isGuest,
                                  nickname: nickname,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            duration: fade,
            opacity: checked ? 1 : OutingsMetrics.uncheckedOpacity,
            child: amount,
          ),
          SizedBox(width: tokens.space2),
        ],
      ),
    );

    // The stepper goes under the name: beside the share there is no room at
    // 360 dp. Aligned with the name and the divider.
    return AnimatedSize(
      duration: reduceMotion ? Duration.zero : OutingsMetrics.editedFade,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row,
          if (checked && !fixed)
            Padding(
              padding: EdgeInsets.only(
                left: OutingsMetrics.unitsInset,
                bottom: tokens.space1,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: UnitsStepper(
                  units: units,
                  name: name,
                  onChanged: onUnitsChanged,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
