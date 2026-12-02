import '../../../core/utils/money_format.dart';

/// Texts of the events module (Colombian Spanish).
abstract final class EventsStrings {
  static String _m(int pesos) => MoneyFormat.format(pesos);

  // List
  static const String title = 'Eventos';
  static const String subtitle = 'Viajes, paseos y planes con varios gastos.';
  static const String newEvent = 'Nuevo evento';
  static String openSection(int count) => 'ABIERTOS · $count';
  static String closedSection(int count) => 'CERRADOS · $count';
  static String settledToggle(int count) => 'Saldados · $count';
  static const String settledHint = 'Cerrados y pagados por todos';
  static const String hide = 'Ocultar';
  static const String emptyTitle = 'Aún no hay eventos';
  static const String emptyText =
      'Un evento junta varios gastos, como un viaje o un cumpleaños. Al final '
      'te decimos quién le paga a quién.';
  static const String createEvent = 'Crear evento';
  static const String loadError = 'No pudimos cargar los eventos.';
  static const String retry = 'Reintentar';
  static const String noGroup =
      'Crea un grupo o únete a uno para registrar sus eventos.';
  static const String loading = 'Cargando eventos';
  static String people(int count) =>
      count == 1 ? '1 persona' : '$count personas';
  static String sections(int count) =>
      count == 1 ? '1 sección' : '$count secciones';
  static String morePeople(int count) => '+$count';

  /// "28 – 30 nov", "28 nov – 2 dic" or "22 nov".
  static String dates(String from, String? to) =>
      to == null ? from : '$from – $to';

  /// "28 – 30 nov · $ 1.350.000".
  static String meta(String dates, int total) => '$dates · ${_m(total)}';

  // States
  static const String open = 'Abierto';
  static const String closed = 'Cerrado';
  static const String settled = 'Saldado';
  static String owedProjected(int amount) => 'Te deberán ${_m(amount)}';
  static String oweProjected(int amount) => 'Deberás ${_m(amount)}';
  static String owed(int amount) => 'Te deben ${_m(amount)}';
  static String owe(int amount) => 'Debes ${_m(amount)}';
  static const String even = 'Estás al día';
  static const String notParticipant = 'No participas';

  /// "5 de 7 pagos hechos · $ 205.000 de $ 290.000".
  static String paymentsProgress(int done, int count, int paid, int total) =>
      '${payments(done, count)} hechos · ${_m(paid)} de ${_m(total)}';
  static String payments(int done, int count) => '$done de $count pagos';

  /// What a card says to a screen reader.
  static String cardLabel({
    required String name,
    required String dates,
    required int total,
    required int sections,
    required String state,
    String? standing,
  }) => [
    name,
    dates,
    'total ${_m(total)}',
    EventsStrings.sections(sections),
    state.toLowerCase(),
    ?standing?.toLowerCase(),
  ].join(', ');

  // Form
  static const String editEvent = 'Editar evento';
  static const String name = 'Nombre del evento';
  static const String nameHint = 'Ej. Viaje a Villa de Leyva';
  static const String nameTooShort = 'Mínimo 2 caracteres.';
  static const String nameTooLong = 'Máximo 40 caracteres.';
  static const String description = 'Descripción (opcional)';
  static const String descriptionHint = '¿Qué van a hacer? ¿A dónde van?';
  static const String from = 'Desde';
  static const String to = 'Hasta (opcional)';
  static const String noEndDate = 'Sin fecha';
  static const String endBeforeStart =
      '«Hasta» no puede ser anterior a «Desde».';
  static const String close = 'Cerrar';
  static const String takePhoto = 'Tomar foto del evento';
  static const String choosePhoto = 'Elegir foto de la galería';
  static const String photoError = 'No pudimos abrir la foto.';
  static String participantsSection(int checked, int total) =>
      'PARTICIPANTES · $checked DE $total';
  static const String checkAll = 'Marcar todos';
  static const String minParticipants =
      'Marca al menos a otra persona además de ti.';
  static const String hasSections =
      'Está en una sección. Quítalo de la sección para desmarcarlo.';
  static String participantChip(String name, bool checked) =>
      checked ? '$name, participa' : '$name, no participa';
  static const String sectionsLabel = 'SECCIONES';
  static const String removeSection = 'Quitar sección';
  static const String youAlwaysIn =
      'Tú siempre participas en los eventos que creas.';
  static const String photosFootnote =
      'Hasta 4 fotos. Todos los del grupo podrán verlas en el evento.';
  static String sectionsSection(int count) => 'SECCIONES · $count';
  static String total(int amount) => 'Total ${_m(amount)}';
  static const String emptySectionsTitle = 'Agrega la primera sección';
  static const String emptySectionsText =
      'Hospedaje, gasolina, mercado, una comida… cada una con su total y '
      'quién pagó.';
  static const String addSectionLink = '+ Agregar sección';
  static const String summaryEmpty =
      'Agrega las secciones ahora o después, a medida que gasten.';
  static String summarySpent(int spent, int paid) =>
      'gastaste ${_m(spent)} y pagaste ${_m(paid)}';
  static const String owedPrefix = 'Te deberán ';
  static const String owePrefix = 'Deberás ';
  static const String evenSummary = 'Quedan a mano';
  static const String createdToast = 'Evento creado';
  static const String creating = 'Creando evento';
  static const String saveChanges = 'Guardar cambios';
  static const String saving = 'Guardando';
  static const String changesSaved = 'Cambios guardados';
  static const String discardTitle = '¿Descartar el evento?';
  static const String discardText = 'Lo que escribiste se va a perder.';
  static const String discard = 'Descartar';
  static const String keepEditing = 'Seguir editando';
  static const String reorderHint =
      'Mantén presionada una sección para moverla';
  static const String dragSection = 'Mover sección';
  static String photosNotUploaded(int count) => count == 1
      ? '1 foto no se pudo subir'
      : '$count fotos no se pudieron subir';
  static const String photosTitle = 'Fotos del evento';

  // Section form
  static const String newSection = 'Nueva sección';
  static const String editSection = 'Editar sección';
  static const String sectionName = 'Nombre de la sección';
  static const String sectionNameHint = 'Ej. Hospedaje, Gasolina, Cena';
  static const String sectionTotal = 'Total de la sección';
  static String sectionNumber(int number) => 'Sección $number';
  static const String addSection = 'Agregar sección';
  static const String addingSection = 'Agregando sección';
  static const String sectionDiscardTitle = '¿Descartar la sección?';
  static const String sectionAdded = 'Sección agregada';
  static const String sectionSaved = 'Sección guardada';
  static String partsSummary(int parts, int each) =>
      '${parts == 1 ? '1 parte' : '$parts partes'} de ${_m(each)}';
  static const String yourShareIs = ' · te toca ';
  static const String closedLocked =
      'El evento está cerrado: nadie puede agregar ni editar secciones.';
  static const String notInEvent =
      'Solo quienes participan en el evento pueden agregar secciones.';

  // Detail
  static const String back = 'Volver';
  static const String more = 'Más opciones';
  static String detailSub(String dates, int people) =>
      '$dates · ${EventsStrings.people(people)}';
  static const String totalOfEvent = 'Total del evento';
  static const String spent = 'Gastaste';
  static const String put = 'Pagaste';
  static const String willOweYou = 'Te deberán';
  static const String willOwe = 'Deberás';
  static const String owesYou = 'Te deben';
  static const String youOwe = 'Debes';
  static const String evenColumn = 'A mano';
  static const String tabSections = 'Secciones';
  static const String tabPeople = 'Personas';
  static const String tabSettlement = 'Liquidación';
  static const String photos = 'Fotos';
  static const String edit = 'Editar evento';
  static const String reopen = 'Reabrir evento';
  static const String delete = 'Eliminar';
  static const String reopenTitle = '¿Reabrir el evento?';
  static const String reopenText =
      'Se podrán agregar y editar secciones otra vez. Los pagos que ya '
      'creaste siguen en Saldos hasta que lo cierres de nuevo.';
  static const String reopenConfirm = 'Reabrir';
  static const String reopened = 'Evento reabierto';
  static const String cancel = 'Cancelar';
  static const String deleteTitle = '¿Eliminar el evento?';
  static const String deleteText =
      'Sus secciones y sus pagos dejan de contar en Saldos. No se puede '
      'deshacer.';
  static const String deleted = 'Evento eliminado';
  static const String deletedState = 'Este evento fue eliminado.';
  static const String notFound = 'No encontramos este evento.';
  static const String cannotDelete =
      'Ya hay pagos en este evento, así que no se puede eliminar.';
  static const String cover = 'Foto del evento';
  static const String noSections = 'Aún no hay secciones.';
  static const String noSectionsText =
      'Agrega la primera cuando gasten algo: cada una se llena como una '
      'salida.';
  static const String youPaid = 'Pagaste tú';
  static String paidBy(String first) => 'Pagó $first';
  static String paidByMany(String names) => names;
  static String yourShare(int share) => 'tu parte ${_m(share)}';
  static const String notIn = 'no participaste';
  static String sectionLabel(
    String name,
    int total,
    String payer,
    String share,
  ) => '$name, ${_m(total)}, $payer, $share';

  // Section sheet
  static String sectionWhen(String date, String payer) => '$date · pagó $payer';
  static String partsSection(int parts, int each) =>
      'PARTES · ${parts == 1 ? '1 PARTE' : '$parts PARTES'} DE ${_m(each)}';
  static const String paidSection = 'pagó la sección';
  static const String paidSectionShare = 'pagó la sección · su parte';
  static const String yourPart = 'tu parte';
  static const String theirPart = 'su parte';
  static const String didNotGo = 'no fue';
  static String addedBy(String name, String when) =>
      'Agregada por $name · $when';
  static const String editSectionButton = 'Editar sección';
  static const String deleteSectionButton = 'Eliminar sección';
  static const String done = 'Listo';
  static const String deleteSectionTitle = '¿Eliminar la sección?';
  static const String deleteSectionText =
      'Su total deja de contar en el evento. No se puede deshacer.';
  static const String sectionDeleted = 'Sección eliminada';
  static String units(int count) => '×$count';
  static const String guestShareNote = 'externo · lo cubren quienes pagaron';
  static const String guestNotInContacts =
      'Esta persona ya no está en tu lista de personas externas.';
  static String guestDebtRegistered(String name) =>
      'Deuda registrada con $name';

  // People tab
  static const String peopleHelp =
      'Lo que cada uno consumió frente a lo que puso. A la derecha, a quien le '
      'deben; a la izquierda, quien debe poner.';
  static const String roleOwed = 'te deben';
  static const String roleOwedOther = 'le deben';
  static const String roleOwes = 'debe poner';
  static const String roleEven = 'a mano';
  static String spentPut(int spent, int put) =>
      'Gastó ${_m(spent)} · puso ${_m(put)}';
  static String balanceLabel(String name, int balance, int spent, int put) =>
      balance > 0
      ? '$name, le deben ${_m(balance)}. Gastó ${_m(spent)} y puso ${_m(put)}'
      : balance < 0
      ? '$name debe poner ${_m(-balance)}. Gastó ${_m(spent)} y puso ${_m(put)}'
      : '$name está a mano. Gastó ${_m(spent)} y puso ${_m(put)}';
  static String personSheetTitle(String name) => 'Detalle de $name';
  static const String bySection = 'POR SECCIÓN';
  static String sectionLine(int share, int put) =>
      'le tocó ${_m(share)} · puso ${_m(put)}';

  // Settlement tab
  static String paymentsInsteadOf(int count, int naive) =>
      '${count == 1 ? '1 PAGO' : '$count PAGOS'} EN LUGAR DE $naive';
  static String toMove(int amount) => _m(amount);
  static String paysYou(String first) => '$first te paga';
  static String youPay(String first) => 'Le pagas a $first';
  static String pays(String from, String to) => '$from le paga a $to';
  static const String noTransfers = 'Nadie le debe a nadie: todo quedó a mano.';
  static const String previewNote =
      'Es una vista previa. Al cerrar, cada pago pasa a Saldos y cada quien '
      'puede rechazar el suyo.';
  static const String reopenedNote =
      'Al cerrar otra vez se actualizan los pagos, respetando lo que ya se '
      'pagó.';
  static String closesWhenDone(String first) =>
      '$first cerrará el evento cuando terminen';
  static const String closeEvent = 'Cerrar evento';
  static String closeTitle(String name) => '¿Cerrar $name?';
  static String closeText(int count) =>
      'Se crearán ${count == 1 ? '1 pago' : '$count pagos'} en Saldos y nadie '
      'podrá agregar secciones hasta que lo reabras.';
  static const String closeConfirm = 'Cerrar';
  static String closedToast(int count) =>
      'Evento cerrado · ${count == 1 ? '1 pago' : '$count pagos'} en Saldos';
  static String paymentsDone(int done, int count, int paid, int total) =>
      '${count == 0 ? '0' : '$done'} DE $count PAGOS HECHOS · ${_m(paid)} de '
      '${_m(total)}';
  static String paidOn(String date) => '✓ pagado · $date';
  static const String pending = 'pendiente';
  static const String rejected = 'Rechazado';
  static const String previewState = 'por crear';
  static String transferLabel({
    required String text,
    required int amount,
    String? state,
  }) => [text, _m(amount), ?state].join(', ');
  static String transferSpoken(String from, String to, bool toMe) =>
      toMe ? '$from te paga' : '$from le paga a $to';
  static String paidSpoken(String date) => 'pagado el $date';

  // Actions
  static const String seeSettlement = 'Ver liquidación';
  static const String remind = 'Recordarle';
  static String remindTo(String first) => 'Recordarle a $first';
  static const String registerPayment = 'Registrar pago';
  static String payMyShare(int amount) => 'Pagar mi parte · ${_m(amount)}';
  static String eventScope(String name, String group) => '«$name» ($group)';
  static const String you = 'Tú';
}
