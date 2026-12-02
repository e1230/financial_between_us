import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../outings/domain/group_outing.dart';
import '../events_metrics.dart';
import '../events_labels.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'section_icon_box.dart';

/// Who paid a section, for its row: "Pagaste tú", "Pagó Juliana" or "Carlos
/// y Santi".
String payersText(
  WidgetRef ref,
  List<OutingPayer> payers, {
  required String me,
}) {
  if (payers.isEmpty) return '';
  if (payers.length == 1) {
    final uid = payers.single.uid;
    return uid == me
        ? EventsStrings.youPaid
        : EventsStrings.paidBy(eventFirstName(ref, uid, me: me));
  }
  final names = [for (final p in payers) eventFirstName(ref, p.uid, me: me)];
  return names.length <= 1
      ? names.join()
      : '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';
}

/// A 72 dp row of a section: its icon (or its first photo), its name, who
/// paid (with a clip when it has photos), its total and a [detail] under it
/// ("tu parte $ 100.000").
class SectionRow extends ConsumerWidget {
  const SectionRow({
    super.key,
    required this.name,
    required this.payers,
    required this.total,
    required this.me,
    this.photoUrl,
    this.hasPhotos,
    this.detail,
    this.onTap,
    this.trailing,
  });

  final String name;
  final List<OutingPayer> payers;
  final int total;
  final String me;

  /// Its first photo, which takes the place of the icon.
  final String? photoUrl;

  /// Whether it has photos (a clip); by default, when [photoUrl] is set.
  final bool? hasPhotos;

  /// "tu parte $ 100.000" or "no participaste".
  final String? detail;
  final VoidCallback? onTap;

  /// Something after the amount (a drag handle or a remove button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final who = payersText(ref, payers, me: me);
    return Semantics(
      button: onTap != null,
      label: EventsStrings.sectionLabel(name, total, who, detail ?? ''),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.sectionRowHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EventsMetrics.rowPaddingH,
              vertical: EventsMetrics.rowPaddingV,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  SectionIconBox(
                    name: name,
                    size: EventsMetrics.sectionLead,
                    iconSize: EventsMetrics.sectionLeadIcon,
                    photoUrl: photoUrl,
                  ),
                  const SizedBox(width: EventsMetrics.sectionRowGap),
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
                        Row(
                          children: [
                            if (hasPhotos ?? photoUrl != null) ...[
                              Icon(
                                Icons.attach_file,
                                size: EventsMetrics.sectionClip,
                                color: tokens.textSecondary,
                              ),
                              SizedBox(width: tokens.space1 / 2),
                            ],
                            Flexible(
                              child: Text(
                                who,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: styles.rowDetail,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: EventsMetrics.sectionRowGap),
                  // The amounts take what they need up to a share of the row,
                  // so the name always keeps some room.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth:
                          constraints.maxWidth * EventsMetrics.amountMaxShare,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          MoneyFormat.format(total),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                          style: styles.rowAmount,
                        ),
                        if (detail case final text?)
                          Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                            style: styles.rowDetail,
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
