import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/fbu_confirm_dialog.dart';
import '../outings_strings.dart';

/// "¿Descartar la salida?" with "Seguir editando" and "Descartar" (red).
/// Completes with `true` to discard it.
Future<bool> showDiscardOutingDialog(BuildContext context) => _confirm(
  context,
  title: OutingsStrings.discardTitle,
  text: OutingsStrings.discardText,
  cancel: OutingsStrings.keepEditing,
  confirm: OutingsStrings.discard,
);

/// "¿Eliminar la salida?" with "Cancelar" and "Eliminar" (red). Completes
/// with `true` to delete it.
Future<bool> showDeleteOutingDialog(BuildContext context) => _confirm(
  context,
  title: OutingsStrings.deleteTitle,
  text: OutingsStrings.deleteText,
  cancel: OutingsStrings.cancel,
  confirm: OutingsStrings.delete,
);

/// "¿Descartar los recuadros?" when leaving the price editor with changes.
Future<bool> showDiscardMarksDialog(BuildContext context) => _confirm(
  context,
  title: OutingsStrings.discardMarksTitle,
  text: OutingsStrings.discardMarksText,
  cancel: OutingsStrings.keepEditing,
  confirm: OutingsStrings.discard,
);

/// "¿Quitar la foto?" (and its prices).
Future<bool> showRemovePhotoDialog(BuildContext context) => _confirm(
  context,
  title: OutingsStrings.removePhotoTitle,
  text: OutingsStrings.removePhotoText,
  cancel: OutingsStrings.cancel,
  confirm: OutingsStrings.remove,
);

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String cancel,
  required String confirm,
}) => showFbuConfirmDialog(
  context,
  title: title,
  text: text,
  cancel: cancel,
  confirm: confirm,
);
