import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../domain/outing_splitter.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../../domain/bill_draft.dart';
import 'participant_row.dart';

/// "PARTICIPANTES · N DE M" with "Marcar todos" (while someone is missing)
/// or "Partes iguales" (with shares set by hand), and a card with every
/// member of the group, the guests (people without an account) and
/// "Agregar persona externa".
class ParticipantsSection extends StatelessWidget {
  const ParticipantsSection({
    super.key,
    required this.draft,
    required this.split,
    required this.members,
    required this.me,
    required this.enabled,
    required this.onChanged,
    required this.onEditShare,
    required this.onAddGuest,
  });

  final BillDraft draft;
  final OutingSplit split;

  /// Active members of the group, the user first.
  final List<String> members;
  final String me;
  final bool enabled;
  final ValueChanged<BillDraft> onChanged;
  final ValueChanged<String> onEditShare;

  /// Opens the picker of guests; `null` hides the row.
  final VoidCallback? onAddGuest;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final guests = [for (final g in draft.guests) g.uid];
    final people = [...members, ...guests];
    final membersChecked = members.where(draft.isChecked).length;
    final checkedCount = membersChecked + guests.length;
    final String? link;
    final VoidCallback? onLink;
    if (draft.hasCustomShares) {
      link = OutingsStrings.equalShares;
      onLink = () => onChanged(draft.equalShares());
    } else if (membersChecked < members.length) {
      link = OutingsStrings.checkAll;
      onLink = () => onChanged(
        draft.copyWith(
          checked: [
            ...draft.checked,
            for (final uid in members)
              if (!draft.isChecked(uid)) uid,
          ],
        ),
      );
    } else {
      link = null;
      onLink = null;
    }

    final divider = Divider(
      height: 1,
      thickness: 1,
      indent: OutingsMetrics.participantDividerInset,
      color: tokens.border,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          OutingsStrings.participantsSection(checkedCount, people.length),
          trailing: link == null
              ? null
              : TextButton(
                  onPressed: enabled ? onLink : null,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, OutingsMetrics.touchTarget),
                  ),
                  child: Text(link, style: styles.link),
                ),
        ),
        Material(
          color: tokens.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < people.length; i++) ...[
                if (i > 0) divider,
                ParticipantRow(
                  key: ValueKey(people[i]),
                  uid: people[i],
                  me: me,
                  checked: draft.isChecked(people[i]),
                  share: split.shareOf(people[i]) ?? 0,
                  fixed: draft.fixed.containsKey(people[i]),
                  note: draft.notes[people[i]],
                  units: draft.unitsOf(people[i]),
                  onUnitsChanged: enabled
                      ? (value) => onChanged(draft.withUnits(people[i], value))
                      : null,
                  marks: draft.marksCount[people[i]] ?? 0,
                  consumed: draft.consumed[people[i]] ?? 0,
                  onToggle: enabled
                      ? () {
                          final uid = people[i];
                          if (draft.isChecked(uid) && draft.hasMarks(uid)) {
                            FbuToast.show(
                              context,
                              draft.isGuest(uid)
                                  ? OutingsStrings.guestHasMarks
                                  : OutingsStrings.hasMarks,
                            );
                            return;
                          }
                          onChanged(draft.toggle(uid));
                        }
                      : null,
                  onEditShare: enabled ? () => onEditShare(people[i]) : null,
                ),
              ],
              if (onAddGuest case final onAdd?) ...[
                divider,
                InkWell(
                  onTap: enabled ? onAdd : null,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: OutingsMetrics.participantMinHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: tokens.space2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_add_alt_1_outlined,
                            color: enabled
                                ? tokens.textPrimary
                                : tokens.textDisabled,
                          ),
                          SizedBox(width: tokens.space2),
                          Expanded(
                            child: Text(
                              OutingsStrings.addGuest,
                              style: styles.link,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (guests.isNotEmpty) ...[
          SizedBox(height: tokens.space1),
          Text(OutingsStrings.guestsNotice, style: styles.caption),
        ],
      ],
    );
  }
}
