import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../balances/presentation/balances_metrics.dart';
import '../../../balances/presentation/balances_text_styles.dart';
import '../contacts_strings.dart';

/// "Sin personas externas": what the catalog is for and "Agregar persona".
class ContactsEmptyView extends StatelessWidget {
  const ContactsEmptyView({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              children: [
                Container(
                  width: BalancesMetrics.allClearCircle,
                  height: BalancesMetrics.allClearCircle,
                  decoration: BoxDecoration(
                    color: tokens.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_add_alt_1_outlined,
                    size: BalancesMetrics.allClearIcon,
                    color: tokens.textSecondary,
                  ),
                ),
                SizedBox(height: tokens.space2),
                Text(ContactsStrings.emptyTitle, style: styles.emptyTitle),
                SizedBox(height: tokens.space1),
                Text(
                  ContactsStrings.emptyText,
                  textAlign: TextAlign.center,
                  style: styles.body,
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.space3),
          FbuPrimaryButton(
            onPressed: onAdd,
            child: const Text(ContactsStrings.add),
          ),
        ],
      ),
    );
  }
}
