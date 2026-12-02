import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// How far back the date of an outing can go.
const int _yearsBack = 2;

/// The Material date picker in the app colors, without future dates. The
/// chosen day keeps the current time, so outings of the same day keep the
/// order in which they were registered. `null` when dismissed.
Future<DateTime?> showOutingDatePicker(
  BuildContext context, {
  required DateTime initial,
}) async {
  final tokens = context.tokens;
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: initial.isAfter(now) ? now : initial,
    firstDate: DateTime(now.year - _yearsBack),
    lastDate: now,
    builder: (context, child) {
      final theme = Theme.of(context);
      return Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: tokens.accent,
            onPrimary: tokens.onAccent,
            surface: tokens.surface,
            onSurface: tokens.textPrimary,
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: tokens.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radiusDialog),
            ),
          ),
        ),
        child: child!,
      );
    },
  );
  if (picked == null) return null;
  return DateTime(
    picked.year,
    picked.month,
    picked.day,
    now.hour,
    now.minute,
    now.second,
  );
}
