import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../data/balances_providers.dart';
import '../../../outings/domain/group_outing.dart';
import '../balances_format.dart';
import '../balances_strings.dart';
import '../balances_text_styles.dart';
import '../widgets/movement_icon.dart';
import 'balances_sheet.dart';

/// What [showOutingPicker] returns: an outing, or none (a direct debt).
final class OutingChoice {
  const OutingChoice(this.outing);

  /// `null` for "Sin salida · deuda directa".
  final GroupOuting? outing;
}

/// Lets the user pick an outing of [groupId] (newest first) or "Sin salida".
/// `null` when dismissed.
Future<OutingChoice?> showOutingPicker(
  BuildContext context, {
  required String groupId,
  required String? selectedId,
}) => showBalancesSheet<OutingChoice>(
  context: context,
  builder: (_) => _OutingPicker(groupId: groupId, selectedId: selectedId),
);

class _OutingPicker extends ConsumerWidget {
  const _OutingPicker({required this.groupId, required this.selectedId});

  final String groupId;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    final outings = ref.watch(groupOutingsProvider(groupId)).value ?? const [];

    Widget option({
      required MovementIconKind icon,
      required String title,
      String? subtitle,
      required bool selected,
      required VoidCallback onTap,
    }) => Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: MovementIcon(icon),
        title: Text(title, style: styles.rowTitle),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, style: styles.rowDetail),
        trailing: selected ? Icon(Icons.check, color: tokens.accent) : null,
        onTap: onTap,
      ),
    );

    return BalancesSheetFrame(
      title: BalancesStrings.chooseOuting,
      children: [
        option(
          icon: MovementIconKind.direct,
          title: BalancesStrings.noOuting,
          selected: selectedId == null,
          onTap: () => Navigator.of(context).pop(const OutingChoice(null)),
        ),
        for (final outing in outings)
          option(
            icon: MovementIconKind.outing,
            title: outing.name,
            subtitle: BalancesDates.short(outing.date),
            selected: outing.id == selectedId,
            onTap: () => Navigator.of(context).pop(OutingChoice(outing)),
          ),
      ],
    );
  }
}
