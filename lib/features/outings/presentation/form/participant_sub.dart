import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// The line under the name of a participant: "Editado" (and its note) when
/// the share was set by hand; otherwise what the prices marked on the photos
/// add up to, "tu parte", "Persona externa" or "@usuario".
class ParticipantSub extends StatelessWidget {
  const ParticipantSub({
    super.key,
    required this.edited,
    required this.note,
    required this.marks,
    required this.consumed,
    required this.isMe,
    required this.isGuest,
    required this.nickname,
  });

  final bool edited;
  final String? note;

  /// Prices marked for them on the photos, and their sum.
  final int marks;
  final int consumed;
  final bool isMe;
  final bool isGuest;
  final String nickname;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = OutingsTextStyles.of(context);
    if (!edited) {
      return Text(
        marks > 0
            ? OutingsStrings.marksOnPhotos(marks, consumed)
            : isMe
            ? OutingsStrings.yourShare
            : isGuest
            ? OutingsStrings.guest
            : nickname.isEmpty
            ? ''
            : OutingsStrings.handle(nickname),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: styles.caption,
      );
    }
    return Row(
      children: [
        Flexible(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: palette.userTint,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OutingsMetrics.editedChipPaddingH,
                vertical: OutingsMetrics.editedChipPaddingV,
              ),
              child: Text(
                OutingsStrings.edited,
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
    );
  }
}
