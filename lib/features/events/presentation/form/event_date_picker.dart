import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// How far the dates of an event can be from today (a plan may be ahead).
const int _yearsAround = 2;

/// The Material date picker in the app colors for the dates of an event
/// (they may be in the future). Completes with the day at midnight, or
/// `null` when dismissed. [first] is the earliest day offered.
Future<DateTime?> showEventDatePicker(
  BuildContext context, {
  required DateTime initial,
  DateTime? first,
}) async {
  final tokens = context.tokens;
  final now = DateTime.now();
  final earliest = first ?? DateTime(now.year - _yearsAround);
  final picked = await showDatePicker(
    context: context,
    initialDate: initial.isBefore(earliest) ? earliest : initial,
    firstDate: earliest,
    lastDate: DateTime(now.year + _yearsAround, 12, 31),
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
  return DateTime(picked.year, picked.month, picked.day);
}
