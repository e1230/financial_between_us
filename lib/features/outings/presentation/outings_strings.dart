import '../../../core/utils/money_format.dart';

/// Texts of the outings module (Colombian Spanish).
abstract final class OutingsStrings {
  static String _m(int pesos) => MoneyFormat.format(pesos);

  // List
  static const String title = 'Salidas';
  static const String newOuting = 'Nueva salida';
  static String openCount(int count) =>
      count == 1 ? '1 abierta' : '$count abiertas';
  static String openSection(int count) => 'ABIERTAS · $count';
  static const String youPaidBill = 'pagaste tú';
  static String paidBill(String firstName) => 'pagó $firstName';
  static String paidBillMany(int count) => 'pagaron $count';
  static String people(int count) =>
      count == 1 ? '1 persona' : '$count personas';
  static String collectedOf(int collected, int owed) =>
      '${_m(collected)} de ${_m(owed)}';
  static String morePending(int count) => '+$count';
  static String closedToggle(int count) => 'Cerradas · $count';
  static const String closedHint = 'Salidas donde ya todos pagaron';
  static const String hide = 'Ocultar';
  static String closedOn(String date) => 'cerrada el $date';
  static const String emptyTitle = 'Aún no hay salidas';
  static const String emptyText =
      'Cuando alguien pague una salida, créala aquí y la cuenta se reparte '
      'sola entre los que fueron.';
  static const String createOuting = 'Crear salida';
  static const String loadError = 'No pudimos cargar las salidas.';
  static const String retry = 'Reintentar';
  static const String noGroup =
      'Crea un grupo o únete a uno para registrar sus salidas.';
  static const String loading = 'Cargando salidas';

  /// What a card says to a screen reader.
  static String cardLabel({
    required String name,
    required String date,
    required String payer,
    required int people,
    required int collected,
    required int owed,
    required String standing,
  }) => [
    name,
    date,
    payer,
    OutingsStrings.people(people),
    'recogido ${_m(collected)} de ${_m(owed)}',
    standing.toLowerCase(),
  ].join(', ');

  // Standing chip
  static String owedToYou(int amount) => 'Te deben ${_m(amount)}';
  static String youOwe(int amount) => 'Debes ${_m(amount)}';
  static const String sharePaid = 'Tu parte pagada';
  static const String notParticipant = 'No participaste';
  static const String closed = 'Cerrada';
  static const String rejectedShare = 'Rechazó su parte';

  // Form
  static const String editOuting = 'Editar salida';
  static const String name = 'Nombre de la salida';
  static const String nameHint = 'Ej. Asado donde Feli';
  static const String nameRequired = 'Escribe el nombre de la salida.';
  static const String nameTooShort = 'Mínimo 2 caracteres.';
  static const String nameTooLong = 'Máximo 40 caracteres.';
  static const String description = 'Descripción (opcional)';
  static const String descriptionHint = '¿Qué celebraron? ¿Dónde fue?';
  static const String descriptionTooLong = 'Máximo 140 caracteres.';
  static const String total = 'Total de la cuenta';
  static const String totalRequired = 'Escribe el total.';
  static const String date = 'Fecha';
  static String today(String date) => 'Hoy, $date';
  static String yesterday(String date) => 'Ayer, $date';
  static const String close = 'Cerrar';
  static const String whoPaidSection = '¿QUIÉN PAGÓ?';
  static const String youPaidAll = 'Pagaste tú todo';
  static const String tapToChange = 'Toca para cambiar o dividir el pago';
  static String paidBy(String firstName) => 'Pagó $firstName';
  static String paidByMany(int count) => 'Pagaron $count personas';
  static String payerDetail(String firstName, int amount) =>
      '$firstName ${_m(amount)}';
  static const String you = 'Tú';
  static const String yourShare = 'tu parte';
  static String participantsSection(int checked, int total) =>
      'PARTICIPANTES · $checked DE $total';
  static const String checkAll = 'Marcar todos';

  // Guests (people without an account)
  static const String addGuest = 'Agregar persona externa';
  static const String guest = 'Persona externa';
  static const String guestsNotice =
      'Las personas externas entran en el reparto, pero su parte no genera '
      'deudas en el grupo: la cubre quien pagó.';
  static const String pickGuest = 'Agregar persona externa';
  static const String pickGuestSubtitle =
      'De tu lista. Solo tú puedes registrarle deudas.';
  static const String noMoreContacts =
      'Ya agregaste a todas tus personas externas.';
  static const String noContactsYet =
      'Aún no tienes personas externas. Crea una para agregarla.';
  static const String newGuest = 'Nueva persona';
  static const String guestHasMarks =
      'Tiene precios marcados en la foto. Quítalos ahí para quitarla.';
  static String removeGuest(String name) => 'Quitar a $name';
  static String guestDebtRegistered(String name) =>
      'Deuda registrada con $name';
  static const String guestNotInContacts =
      'Esta persona ya no está en tu lista de personas externas.';
  static const String guestShareNote = 'no genera deudas en el grupo';
  static const String share = 'su parte';
  static String guestsSectionCount(int count) => 'PERSONAS EXTERNAS · $count';
  static const String equalShares = 'Partes iguales';
  static const String edited = 'Editado';
  static const String noShare = '—';
  static String shareOf(String firstName) => 'Parte de $firstName';
  static const String yourShareTitle = 'Tu parte';
  static const String note = 'Nota (opcional)';
  static const String noteHint = 'Ej. sin carne';
  static const String save = 'Guardar';
  static const String backToEqual = 'Volver a partes iguales';
  static String participantLabel({
    required String name,
    required bool checked,
    required int? share,
    required bool edited,
    int units = 1,
  }) => [
    name,
    if (!checked) 'no participa',
    if (checked && units > 1) unitsCount(units),
    if (checked && share != null) 'parte de ${_m(share)}',
    if (edited) 'editada',
  ].join(', ');
  static String unitsLabel(int count) => '×$count';
  static String unitsOf(String name, int count) => 'Partes de $name: $count';
  static String unitsCount(int count) =>
      count == 1 ? '1 parte' : '$count partes';
  static String editShareOf(String name) => 'Editar la parte de $name';

  static const String fixedExceedTotal =
      'Las partes editadas superan el total.';
  static String sharesMissing(int amount) =>
      'Faltan ${_m(amount)} por repartir';
  static String sharesSurplus(int amount) => 'Sobran ${_m(amount)}';
  static String marksExceedTotal(int amount) =>
      'Lo marcado en las fotos supera el total por ${_m(amount)}.';
  static const String tooFewParticipants =
      'Marca al menos a otra persona además de quien pagó.';
  static const String payersMismatch =
      'Lo que pusieron quienes pagaron no suma el total.';

  static const String summaryEmpty = 'Escribe el total y marca quiénes fueron.';
  static const String owedToYouPrefix = 'Te deberán ';
  static String owedToYouSuffix(int people, int equalShare) => [
    ' entre ${OutingsStrings.people(people)}',
    if (equalShare > 0) 'partes de ${_m(equalShare)}',
  ].join(' · ');
  static String youWillOwe(int amount, String firstName) =>
      'Le deberás ${_m(amount)} a $firstName';
  static String youWillOweMany(int amount, int people) =>
      'Deberás ${_m(amount)} entre ${OutingsStrings.people(people)}';
  static String othersWillOwe(int amount, String firstName) =>
      'Le deberán ${_m(amount)} a $firstName';
  static const String saveChanges = 'Guardar cambios';
  static const String creating = 'Creando salida';
  static const String saving = 'Guardando';
  static String created(int notified) => notified == 0
      ? 'Salida creada'
      : 'Salida creada · avisamos a ${OutingsStrings.people(notified)}';
  static const String changesSaved = 'Cambios guardados';
  static const String discardTitle = '¿Descartar la salida?';
  static const String discardText = 'Lo que escribiste se va a perder.';
  static const String discard = 'Descartar';
  static const String keepEditing = 'Seguir editando';

  // Who paid
  static const String whoPaid = '¿Quién pagó?';
  static String totalOfBill(int total) => 'Total de la cuenta: ${_m(total)}';
  static const String onePerson = 'Una persona';
  static const String severalPeople = 'Varias personas';
  static String payersMissing(int missing, int sum, int total) =>
      'Faltan ${_m(missing)}: suman ${_m(sum)} de ${_m(total)}';
  static String payersSurplus(int surplus) => 'Sobran ${_m(surplus)}';
  static const String payersOk = 'Suma el total';
  static const String payersNote =
      'Cada participante le deberá a quien pagó en proporción a lo que puso.';
  static const String done = 'Listo';
  static String amountOf(String name) => 'Monto de $name';

  // Detail
  static String detailSub(String date, String group) => '$date · $group';
  static const String seeMore = 'Ver más';
  static const String seeLess = 'Ver menos';
  static String youPaidShare(int? share) => share == null
      ? 'Pagaste tú · no participaste'
      : 'Pagaste tú · tu parte ${_m(share)}';
  static String paidByShare(String firstName, int? share) => share == null
      ? 'Pagó $firstName · no participaste'
      : 'Pagó $firstName · tu parte ${_m(share)}';
  static String paidByManyShare(String names, int? share) => share == null
      ? 'Pagaron $names'
      : 'Pagaron $names · tu parte ${_m(share)}';
  static String and(List<String> names) => names.length <= 1
      ? names.join()
      : '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';
  static String collected(int collected, int owed, String tail) =>
      'Recogido ${_m(collected)} de ${_m(owed)} · $tail';
  static String carries(
    String firstName,
    int collected,
    int owed,
    String tail,
  ) => '$firstName lleva ${_m(collected)} de ${_m(owed)} · $tail';
  static String countOf(int settled, int total) => '$settled de $total';
  static const String payersSection = 'PAGARON LA CUENTA';
  static String pendingSection(int count) => 'PENDIENTES · $count';
  static String paidSection(int count) => 'PAGARON · $count';
  static String handle(String nickname) => '@$nickname';
  static String theirShare(int share) => 'su parte ${_m(share)}';
  static String yourShareOwing(String firstName) =>
      'tu parte · le debes a $firstName';
  static const String yourShareOwingMany = 'tu parte';
  static const String owesYou = 'te debe';
  static const String pending = 'pendiente';
  static const String youOweThem = 'le debes';
  static String owesBreakdown(List<String> parts) => 'le debe ${and(parts)}';
  static String toYou(int amount) => '${_m(amount)} a ti';
  static String toThem(int amount, String firstName) =>
      '${_m(amount)} a $firstName';
  static const String paid = 'pagó';
  static const String paidTheBill = 'pagó la cuenta';
  static const String offset = 'compensado';
  static const String closedFootnote =
      'Todos pagaron su parte. La salida se cerró sola y ya no suma en Saldos.';
  static const String remind = 'Recordarle';
  static const String registerPayment = 'Registrar pago';
  static String payMyShare(int amount) => 'Pagar mi parte · ${_m(amount)}';
  static const String more = 'Más opciones';
  static const String edit = 'Editar';
  static const String delete = 'Eliminar';
  static const String rejectMyShare = 'Rechazar mi parte';
  static const String cannotDelete =
      'Ya hay pagos en esta salida, así que no se puede eliminar.';
  static const String deleteTitle = '¿Eliminar la salida?';
  static const String deleteText =
      'Sus deudas dejan de contar en Saldos. No se puede deshacer.';
  static const String cancel = 'Cancelar';
  static const String deleted = 'Salida eliminada';
  static const String deletedState = 'Esta salida fue eliminada.';
  static const String notFound = 'No encontramos esta salida.';
  static const String back = 'Volver';
  static const String whoToRemind = '¿A quién le recuerdas?';
  static const String whoPays = '¿Quién te pagó?';
  static String outingScope(String name, String group) => '«$name» ($group)';
  static String owesYouAmount(int amount) => 'te debe ${_m(amount)}';
  static const String coverLabel = 'Foto de la salida';

  // Photos
  static const String takePhoto = 'Tomar foto de la factura';
  static const String choosePhoto = 'Elegir foto de la galería';
  static const String totalFromMarks =
      'Es la suma de los precios marcados en las fotos. Cámbialo si hubo '
      'propina u otros cargos.';
  static String photosButton(int count) =>
      'Fotos de la salida: $count. Toca para ver o tomar otra';
  static const String photosTitle = 'Fotos de la salida';
  static String photosSubtitle(int count) =>
      '${count == 1 ? '1 foto' : '$count fotos'} · la primera se usa de portada';
  static const String takeAnother = 'Tomar otra';
  static const String gallery = 'Galería';
  static const String photosFootnote =
      'Hasta 4 fotos. Todos los del grupo podrán verlas en la salida.';
  static const String billLabel = 'Factura';
  static String pricesCount(int count) =>
      count == 1 ? '1 precio' : '$count precios';
  static const String removePhoto = 'Quitar foto';
  static const String removePhotoTitle = '¿Quitar la foto?';
  static const String removePhotoText =
      'También se quitan los precios marcados en ella.';
  static const String remove = 'Quitar';
  static const String madeCover = 'Ahora es la portada';
  static String photoLabel(int index, int prices) =>
      'Foto ${index + 1}, ${pricesCount(prices)}. Toca para marcar precios; '
      'mantén presionado para usarla de portada';
  static String photosNotUploaded(int count) => count == 1
      ? '1 foto no se pudo subir'
      : '$count fotos no se pudieron subir';
  static const String photoError = 'No pudimos abrir la foto.';
  static const String photosAddMore = 'Agregar foto';
  static String marksOnPhotos(int count, int amount) =>
      '${count == 1 ? '1 precio' : '$count precios'} en la foto · ${_m(amount)}';
  static const String hasMarks =
      'Tiene precios marcados en la foto. Quítalos ahí para desmarcarlo.';
  static String markedSummary(int amount) =>
      'Marcado en fotos ${_m(amount)} · el resto se reparte según lo que '
      'consumió cada uno';

  // Price editor
  static const String markPrices = 'Marcar precios';
  static const String chooseMember = 'Toca a una persona y encierra su precio';
  static String drawFor(String firstName) =>
      'Dibuja un recuadro sobre el precio de $firstName';
  static String markedOf(int marked, int total) => total > 0
      ? 'Marcado ${_m(marked)} de ${_m(total)}'
      : 'Marcado ${_m(marked)}';
  static const String reading = 'Leyendo…';
  static const String unreadable = 'No se lee';
  static const String unreadableToast =
      'No se pudo leer el número. Vuelve a marcarlo o escríbelo.';
  static const String doubtfulHint = 'Revisa este precio';
  static const String pendingMarks = 'Escribe los precios que no se leen.';
  static String markLabel(String firstName, int? amount) =>
      amount == null ? firstName : '$firstName · ${_m(amount)}';
  static String markSemantics(String name, int? amount) => amount == null
      ? 'Precio de $name, no se lee'
      : 'Precio de $name, ${_m(amount)}';
  static String priceOf(String name) => 'Precio de $name';
  static const String person = 'PERSONA';
  static const String deleteMark = 'Eliminar recuadro';
  static String memberRail(String name, int count, int amount) => count == 0
      ? '$name. Toca para marcar sus precios'
      : '$name, ${pricesCount(count)}, ${_m(amount)}. Toca para marcar más';
  static const String discardMarksTitle = '¿Descartar los recuadros?';
  static const String discardMarksText =
      'Los precios que marcaste en esta foto se pierden.';
  static const String editPhotos = 'Editar fotos y precios';
  static const String photos = 'Fotos';
  static String photoPage(int index, int count) =>
      'Foto ${index + 1} de $count';
  static String legendRow(String name, int count, int amount) =>
      '$name · ${pricesCount(count)} · ${_m(amount)}';
}
