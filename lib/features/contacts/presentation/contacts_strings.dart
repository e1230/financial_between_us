import '../../../core/utils/money_format.dart';
import '../domain/contact_failure.dart';
import '../domain/contact_validators.dart';

/// Texts of the contacts (people without an account), in Spanish.
abstract final class ContactsStrings {
  static const String title = 'Personas externas';
  static const String subtitle =
      'Gente sin la app con la que llevas cuentas. Solo tú las ves y nadie '
      'recibe avisos.';
  static const String external = 'Persona externa';
  static const String add = 'Agregar persona';
  static const String addShort = 'Agregar';
  static const String back = 'Volver';
  static const String options = 'Opciones';

  // Empty, loading and error.
  static const String emptyTitle = 'Sin personas externas';
  static const String emptyText =
      'Agrega a quien no tiene la app para llevar lo que se deben.';
  static const String loading = 'Cargando personas';
  static const String loadError = 'No pudimos cargar tus personas externas.';
  static const String retry = 'Reintentar';

  // Rows.
  static const String settled = 'a paz y salvo';
  static const String owesYou = 'te debe';
  static const String youOweThem = 'le debes';
  static String rowLabel(String name, int balance) => balance == 0
      ? '$name, a paz y salvo'
      : balance > 0
      ? '$name te debe ${MoneyFormat.format(balance)}'
      : 'Le debes ${MoneyFormat.format(-balance)} a $name';

  // Create and edit.
  static const String newTitle = 'Nueva persona';
  static const String newSubtitle = 'Alguien sin la app. Solo tú la verás.';
  static const String editTitle = 'Editar persona';
  static const String editSubtitle = 'El cambio se ve en todo su historial.';
  static const String name = 'Nombre';
  static const String nameHint = 'Ej.: Tío Carlos';
  static const String color = 'Color';
  static const String create = 'Agregar persona';
  static const String save = 'Guardar cambios';
  static const String saving = 'Guardando';
  static const String created = 'Persona agregada';
  static const String updated = 'Cambios guardados';
  static const String limitReached =
      'Llegaste al máximo de ${ContactValidators.maxContacts} personas.';
  static const String edit = 'Editar';

  static String nameIssue(ContactNameIssue issue) => switch (issue) {
    ContactNameIssue.required => 'Escribe un nombre.',
    ContactNameIssue.tooShort =>
      'Usa al menos ${ContactValidators.nameMin} caracteres.',
    ContactNameIssue.tooLong =>
      'Máximo ${ContactValidators.nameMax} caracteres.',
    ContactNameIssue.duplicate => 'Ya tienes a alguien con ese nombre.',
  };

  // Delete.
  static const String delete = 'Eliminar';
  static String deleteTitle(String name) => '¿Eliminar a $name?';
  static const String deleteText =
      'Deja de aparecer en tus listas. Su historial se conserva.';
  static String cannotDelete(String name, int balance) =>
      'Aún hay ${MoneyFormat.format(balance.abs())} pendientes con $name. '
      'Dejen el saldo en \$ 0 para eliminarla.';
  static const String deleting = 'Eliminando';
  static const String deleted = 'Persona eliminada';
  static const String understood = 'Entendido';

  static String failure(Object error) => switch (error) {
    ContactNetworkFailure() => 'Sin conexión. Revisa tu internet.',
    ContactNotFound() => 'Esta persona ya no existe.',
    _ => 'Algo salió mal. Intenta de nuevo.',
  };
}
