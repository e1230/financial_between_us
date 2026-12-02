/// User-facing texts of the update screens.
abstract final class UpdateStrings {
  static const String requiredTitle = 'Actualización necesaria';
  static const String download = 'Descargar actualización';
  static const String askForApk =
      'Pídele el APK nuevo a quien administra la app';
  static const String update = 'Actualizar';
  static const String notNow = 'Ahora no';

  /// Body of the blocking screen; [version] may be empty.
  static String requiredBody(String version) => version.isEmpty
      ? 'Esta versión ya no funciona. Instala la nueva para seguir usando '
            'la app.'
      : 'Esta versión ya no funciona. Instala la $version para seguir '
            'usando la app.';

  /// Title of the dismissible invitation; [version] may be empty.
  static String availableTitle(String version) => version.isEmpty
      ? 'Hay una versión nueva'
      : 'Hay una versión nueva ($version)';

  static const String availableBody =
      'Actualiza para tener las últimas mejoras.';
}
