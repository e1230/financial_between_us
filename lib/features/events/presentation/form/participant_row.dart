import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../../../core/widgets/fbu_checkbox.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../contacts/domain/contact_party.dart';
import '../event_guests.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'share_button.dart';

/// A member in "PARTICIPANTES": the checkbox, the avatar, the name ("Tú"),
/// "@usuario" (or "tu parte", or "Editado" and the note) and their share,
/// which counts to its new value and opens the sheet to set it by hand.
/// Unchecked, the row is dimmed and shows "—". A guest (a person without
/// an account, from `EventGuestsScope`) says "Persona externa"; unchecking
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = EventsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final fade = reduceMotion
        ? EventsMetrics.reducedFade
        : EventsMetrics.editedFade;
    final profile = eventPersonOf(context, ref, uid);
    final isGuest = ContactParty.isContact(uid);
    final isMe = uid == me;
    final name = isMe ? EventsStrings.you : PersonNames.full(profile);
    final nickname = PersonNames.nickname(profile);
    final edited = checked && fixed;

    final Widget sub = edited
        ? Row(
            children: [
              Flexible(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: palette.userTint,
                    shape: const StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EventsMetrics.editedChipPaddingH,
                      vertical: EventsMetrics.editedChipPaddingV,
                    ),
                    child: Text(
                      EventsStrings.edited,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.chip.copyWith(color: palette.userSoft),
                    ),
                  ),
                ),
              ),
              if (note case final text?) ...[
                SizedBox(width: tokens.space1),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.caption,
                  ),
                ),
              ],
            ],
          )
        : Text(
            marks > 0
                ? EventsStrings.marksOnPhotos(marks, consumed)
                : isMe
                ? EventsStrings.yourShare
                : isGuest
                ? EventsStrings.guest
                : nickname.isEmpty
                ? ''
                : EventsStrings.handle(nickname),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: styles.caption,
          );

    final Widget amount = checked
        ? ShareButton(
            share: share,
            edited: edited,
            semanticsLabel: EventsStrings.editShareOf(name),
            onTap: onEditShare,
          )
        : SizedBox(
            height: EventsMetrics.amountButtonHeight,
            child: Center(
              child: Text(EventsStrings.noShare, style: styles.rowAmount),
            ),
          );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: EventsMetrics.participantMinHeight,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              checked: checked,
              label: [
                EventsStrings.participantLabel(
                  name: name,
                  checked: checked,
                  share: checked ? share : null,
                  edited: edited,
                ),
                if (isGuest) EventsStrings.guest,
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
                    opacity: checked ? 1 : EventsMetrics.uncheckedOpacity,
                    child: Row(
                      children: [
                        FbuCheckbox(
                          checked: checked,
                          duration: EventsMetrics.checkboxFill,
                          uncheckedBorder: tokens.switchOffBorder,
                          uncheckedFill: tokens.surface,
                          borderWidth: EventsMetrics.checkboxBorder,
                        ),
                        SizedBox(width: tokens.space2),
                        PersonAvatar(
                          profile: profile,
                          size: EventsMetrics.participantAvatar,
                        ),
                        const SizedBox(width: EventsMetrics.personRowGap),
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
                                child: KeyedSubtree(
                                  key: ValueKey(edited),
                                  child: sub,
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
            opacity: checked ? 1 : EventsMetrics.uncheckedOpacity,
            child: amount,
          ),
          SizedBox(width: tokens.space2),
        ],
      ),
    );
  }
}
