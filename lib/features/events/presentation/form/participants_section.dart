import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../domain/event_splitter.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_draft.dart';
import 'participant_row.dart';

/// "PARTICIPANTES · N DE M" with "Marcar todos" (while someone is missing)
/// or "Partes iguales" (with shares set by hand), and a card with every
/// member of the group.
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
  });

  final EventDraft draft;
  final EventSplit split;

  /// Active members of the group, the user first.
  final List<String> members;
  final String me;
  final bool enabled;
  final ValueChanged<EventDraft> onChanged;
  final ValueChanged<String> onEditShare;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final checkedCount = members.where(draft.isChecked).length;
    final String? link;
    final VoidCallback? onLink;
    if (draft.hasFixed) {
      link = EventsStrings.equalShares;
      onLink = () => onChanged(draft.equalShares());
    } else if (checkedCount < members.length) {
      link = EventsStrings.checkAll;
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          EventsStrings.participantsSection(checkedCount, members.length),
          trailing: link == null
              ? null
              : TextButton(
                  onPressed: enabled ? onLink : null,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, EventsMetrics.touchTarget),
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
              for (var i = 0; i < members.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: EventsMetrics.participantDividerInset,
                    color: tokens.border,
                  ),
                ParticipantRow(
                  key: ValueKey(members[i]),
                  uid: members[i],
                  me: me,
                  checked: draft.isChecked(members[i]),
                  share: split.shareOf(members[i]) ?? 0,
                  fixed: draft.fixed.containsKey(members[i]),
                  note: draft.notes[members[i]],
                  marks: draft.marksCount[members[i]] ?? 0,
                  consumed: draft.consumed[members[i]] ?? 0,
                  onToggle: enabled
                      ? () {
                          final uid = members[i];
                          if (draft.isChecked(uid) && draft.hasMarks(uid)) {
                            FbuToast.show(context, EventsStrings.hasMarks);
                            return;
                          }
                          onChanged(draft.toggle(uid));
                        }
                      : null,
                  onEditShare: enabled ? () => onEditShare(members[i]) : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
