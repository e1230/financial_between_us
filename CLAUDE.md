# Financial Between Us

App Android en Flutter para que un grupo pequeño de amigos (≤ 10 personas) registre las salidas a comer, asigne cada consumo a quien lo pidió y sepa con exactitud quién debe cuánto y a quién. Proyecto personal y de portafolio: el código debe verse profesional.

## Plataforma y stack

- **Solo Android.** No agregar código, configuración ni dependencias de iOS, web o escritorio.
- Flutter (canal stable) + Dart 3.
- Estado: **Riverpod** con generador (`@riverpod`).
- Navegación: **go_router**. Las pantallas de autenticación comparten un fondo animado mediante un `ShellRoute`.
- Modelos: **freezed** + **json_serializable**.
- Backend: **Firebase Auth** + **Cloud Firestore** (plan gratuito Spark).
- OCR de precios en las fotos: **ML Kit** en el dispositivo (`google_mlkit_text_recognition`, escritura latina; sin red ni servidor).
- Fotos de recibos: **Cloudinary** (plan gratuito, upload preset sin firma; avatares en `fbu/avatars`, imágenes de movimientos en `fbu/receipts/{gid}`, de movimientos con personas externas en `fbu/contacts/{uid}`, fotos de salidas en `fbu/outings/{gid}`, fotos de eventos y de sus secciones en `fbu/events/{gid}`). Nunca poner el API secret en la app. No se usa Firebase Storage.
- Preferencias locales: **shared_preferences** (`SharedPreferencesAsync`), excluidas de la copia de seguridad de Android.
- Notificaciones push: **firebase_messaging** + **flutter_local_notifications**, enviadas por un **Cloudflare Worker** (`workers/notifications/`, TypeScript, plan gratuito) con FCM HTTP v1, porque Spark no tiene Cloud Functions. El mismo Worker sirve los links de invitación (`/g/{código}` y `/.well-known/assetlinks.json`). El Worker es el único código fuera de la app: no es iOS, web ni escritorio. La service account vive como secret del Worker y nunca entra al repo ni a la app. La URL va en `.env` (`NOTIFICATIONS_WORKER_URL`); sin ella, la app no envía avisos (`NoopNotificationDispatcher`).

## Carpeta `temp/`

- `temp/` es donde el usuario pega los recursos de los **próximos módulos y etapas**: handoffs, especificaciones, instrucciones para el agente, assets, íconos, capturas y HTML de referencia. Cada etapa suele traer su propia subcarpeta (ej.: `temp/fbu_walkthrough_handoff/`).
- **No se rastrea en git** (está en `.gitignore`) y puede borrarse al cerrar cada etapa.
- Es solo material de referencia: lo que se necesite se **copia** a `assets/`, `lib/` o `android/`. Nada en `lib/`, `test/` ni `pubspec.yaml` puede importar, leer ni declarar archivos de `temp/`.
- Las instrucciones de `temp/` se adaptan a este proyecto: si alguna choca con este `CLAUDE.md` (por ejemplo, agregar un paquete), manda `CLAUDE.md` y se le pregunta al usuario.

## Arquitectura

Feature-first, con capas dentro de cada feature:

```
lib/
  core/          # theme, tokens (AppTokens), router, utils, widgets compartidos
  features/
    auth/        # data / domain / presentation
    onboarding/
    profile/
    groups/      # crear, unirse, grupo activo
    home/        # shell con barra inferior, Home, menú del avatar
    payment_accounts/  # cuentas de pago del usuario (Nequi, Bre-B, …)
    contacts/    # personas externas (sin cuenta): catálogo privado y su libro de deudas, sin avisos
    outings/     # Salidas (antes «Eventos»): lista, crear/editar (OutingSplitter), detalle; sus deudas van a movements
    events/      # Eventos (pestaña y «Agregar evento»): planes con varias secciones (cada una se llena como una salida), consolidado y liquidación mínima
    balances/    # Saldos: movimientos (deudas y pagos), cálculo por par, detalle por persona
    notifications/  # push: eventos al Worker, tokens FCM, notificaciones locales y sus acciones
    app_update/  # versiones: política remota (appConfig/android), pantalla de actualización obligatoria y diálogo opcional
workers/
  notifications/ # Cloudflare Worker que valida y envía los push (vitest, wrangler)
```

- `domain`: entidades y lógica pura (sin Flutter ni Firebase). Aquí vive el cálculo de saldos.
- `data`: repositorios y acceso a Firestore.
- `presentation`: pantallas, widgets y providers.

## Modelo de datos (Firestore)

```
appConfig/{platform}             minBuild (int), latestBuild (int), latestVersion (string), updateUrl?, message? (solo `android`; se edita a mano en la consola; lectura pública)
users/{uid}                      displayName, nickname, email, photoUrl, color (#RRGGBB), appBuild? (int, build instalado), …
  paymentAccounts/{aid}          name, type (breb|nequi|daviplata|cash|other), keyType? (phone|email|document|alias),
                                 reference (sin formato; "" en cash), createdAt, updatedAt, deletedAt
  contacts/{cid}                 name (2–40), color (#RRGGBB), createdAt, updatedAt, deletedAt (personas externas; solo el dueño)
  contactMovements/{mid}         type (debt|payment), contactId, debtorUid, creditorUid (uno es el dueño y el otro contact:{cid}),
                                 amount (int), kind? (direct), outingId?, outingName?, concept, appliedTo?, account?, note?,
                                 attachment?, date, createdBy, createdAt, status (active|deleted), deletedAt? (solo el dueño)
  auditLog/{logId}               cambios propios del usuario (cuentas, personas externas y sus movimientos), solo escritura
  fcmTokens/{token}              token, createdAt, updatedAt, deletedAt (dispositivos que reciben push; solo el dueño)
notificationLog/{key}            type, groupId, actorUid, recipients, sentAt (solo el Worker; dedupe de avisos)
userGroups/{uid}                 groupIds: [gid] donde el uid es miembro activo (índice para las reglas)
nicknames/{nickname}             uid, email
groupCodes/{code}                gid, name, hasPassword, requiresApproval, salt, deletedAt?   (código LIQ-7K4P, único)
groups/{groupId}                 name, code, ownerUid, admins: [uid], requiresApproval, hasPassword,
                                 members: [uid] (activos), pendingMembers: [uid]
  members/{uid}                  role (admin|member), status (active|pending|left|removed), joinedAt,
                                 leftAt?, removedAt?, removedBy?
  secrets/password               hash (SHA-256 con sal; nunca legible desde la app)
  joinProofs/{uid}               hash que envía quien se une (las reglas lo comparan)
  events/{eid}                   name (2–40), description (≤ 140), dateFrom, dateTo?, participantUids [uid] (2–10, miembros, incluye al autor),
                                 photos [{url, width, height, bytes}] (≤ 4, [0] portada, sin recuadros), status (open|closed),
                                 closedAt?, closedBy?, settlementVersion (int, 0 = nunca cerrado), settlement? [{from, to, amount, movementId}]
                                 (la liquidación vigente), createdBy, createdAt, updatedAt, deleted (bool), deletedAt?
    sections/{sid}               name (2–40), total (int > 0), date, order (int), payers [{uid, amount}], participants [{uid, share, fixed,
                                 units?, note?, name?, color?}] (≤ 20, igual que una salida), photos [{url, width, height, bytes, label?, marks […]}] (≤ 4),
                                 createdBy, createdAt, updatedAt, deleted (bool), deletedAt?
  outings/{oid}                  name (2–40), description (≤ 140), total (int, propina incluida), date, createdBy,
                                 createdAt, updatedAt, payers [{uid, amount}], participants [{uid, share, fixed, units?, note?,
                                 name?, color?}] (≤ 20; name y color solo en invitados externos, uid contact:{cid}),
                                 memberUids [uid] (pagadores ∪ participantes con cuenta), photos [{url, width, height, bytes, label?,
                                 marks [{uid, left, top, width, height (fracciones 0–1 de la foto derecha), amount, source (read|typed)}]}] (≤ 4),
                                 deleted (bool), deletedAt?
  movements/{mid}                type (debt|payment), debtorUid, creditorUid, participants [debtor, creditor],
                                 pairKey (los dos uid ordenados, unidos con _),
                                 amount (int), kind? (outing|event|direct), outingId?, outingName?, eventId?, eventName?, concept,
                                 appliedTo? [{targetId, amount}], account? {type, name, reference},
                                 note?, attachment? {url, width, height, bytes}, date, createdBy, createdAt,
                                 status (active|rejected|deleted), rejectedAt?, rejectedBy?,
                                 rejectReason? (not_received|wrong_amount|other), rejectNote?, deletedAt?, seenBy [uid]
  auditLog/{logId}               acción, entidad, antes/después, uid, timestamp
```

- El grupo activo del Home se guarda por dispositivo en `SharedPreferences` (`fbu.selected_group_id`).
- Salir de un grupo (o cancelar una solicitud) es soft delete: el uid sale de `members`/`pendingMembers` y `members/{uid}` queda con `status: left`. Un admin que sale deja de serlo. Si sale el dueño, la administración principal pasa al admin más antiguo (el primero que quede en `admins`, que está en orden de ascenso) o, sin otros admins, al miembro activo más antiguo (el primero de `members`, en orden de llegada); si estaba solo, el grupo y su código se archivan con `deletedAt`. Quien salió puede volver con el código.
- Un grupo tiene uno o varios admins (`admins`, en orden de ascenso; el dueño `ownerUid` es el administrador principal y siempre va primero). Los documentos antiguos sin `admins` tienen al dueño como único admin. Desde el detalle del grupo, cualquier admin aprueba o rechaza solicitudes, elimina miembros que no son admins y asciende miembros activos a admin; solo el dueño elimina a otro admin o le quita el rol, y nadie puede eliminar ni degradar al dueño. `members/{uid}.role` se mantiene sincronizado con `admins`.
- Cualquier admin edita el grupo desde el detalle ("Editar grupo"): nombre, aprobación de nuevos miembros y contraseña (poner, cambiar o quitar). `groupCodes/{code}` refleja esos campos en el mismo batch; una contraseña nueva trae sal nueva y la anterior deja de funcionar. Quitar la contraseña no borra `secrets/password`: queda sin uso mientras `hasPassword` sea `false`. Las solicitudes pendientes siguen pendientes aunque se apague la aprobación. Eliminar y rechazar son soft delete (`status: removed`); la persona puede volver a pedir entrar con el código. Al aprobar, `joinedAt` pasa a la fecha de aprobación.
- Las cuentas de pago son **del usuario, no del grupo**: las mismas en todos sus grupos. Solo el dueño las escribe; las leen él y quien comparta con él un grupo activo (las reglas lo deciden con `userGroups`). En el detalle del grupo, tocar un miembro activo abre sus cuentas en un bottom sheet (tocar una cuenta la copia); tocar tu propia fila abre tu página de Cuentas. Eliminar es soft delete (`deletedAt`) y crear, editar o eliminar escribe en `users/{uid}/auditLog`. Límite suave de 10 por usuario.
- `userGroups/{uid}` se mantiene en el mismo batch de cada cambio de membresía activa (crear, unirse sin aprobación, aprobar, salir, eliminar) y `membershipIndexSyncProvider` repara el índice propio (p. ej., grupos de antes del índice). Cada escritura suma o quita exactamente un grupo.
- Compartir texto usa el canal propio `fbu/share` (`MainActivity.kt`, `ACTION_SEND`); no hay `share_plus`. `fbu/system` abre los ajustes de la app.
- Permisos: notificaciones (se piden una vez al llegar al Home) y cámara (`CAMERA` declarado en el manifest: `image_picker` lo pide al tocar «Cámara»; si se niega, `guardCameraPermission` lanza `CameraPermissionDenied` y se muestra `showCameraDeniedDialog` con «Abrir ajustes»). La galería usa el Photo Picker y no pide permiso.
- **Links de invitación** `https://<worker>/g/LIQ-7K4P` (`InviteLink`): solo llevan el código. `CodeBox` los comparte («Compartir invitación», solo con `NOTIFICATIONS_WORKER_URL`). El host del intent-filter (App Links, `autoVerify`) sale del `.env` en `build.gradle.kts`; `flutter_deeplinking_enabled` está apagado y `MainActivity` pasa los links por `fbu/links`. `inviteLinksSetupProvider` los deja en `pendingInviteProvider` y `HomeShell` abre `showJoinGroupDialog(initialCode:)`, que busca el código solo (contraseña y aprobación siguen igual; si ya es miembro activo, selecciona el grupo). Sin sesión, la invitación espera en memoria hasta llegar al Home. `assetlinks.json` lista el SHA-256 de la llave de firma (`ANDROID_CERT_SHA256` en `wrangler.toml`).
- `movements` es el libro único de saldos (reemplaza a `payments`/`settlements`). Un pago o una deuda **se aplica al saldo al registrarse**, sin confirmación. Solo el destinatario (la parte que no lo registró) puede **rechazarlo**, una vez y con motivo; solo su autor puede **eliminarlo** (soft delete: `status: deleted` + `deletedAt`); nadie lo edita. Crear, rechazar y eliminar escriben en `groups/{gid}/auditLog`; `seenBy` (punto de "nuevo") no se audita.
- Salidas (`features/outings`; en la UI «Salidas», antes «Eventos»): una cuenta que pagó una persona o varias (`payers`) y se reparte entre `participants`. Se abren desde el menú del avatar → «Salidas» o con «Agregar salida» del +; las rutas (`/outings`, `/outings/new`, `/outings/:outingId`) van encima del shell, sin barra inferior, y la lista tiene botón atrás. La pestaña «Eventos» de la barra, la opción «Eventos» del menú y «Agregar evento» abren `features/events` (`/events`, `/events/new`, ver más abajo).
  - **Migración** (única): `workers/notifications/scripts/migrate-outings.ts` copió `groups/{gid}/events` a `outings`, renombró `kind: event` → `outing` y `eventId`/`eventName` → `outingId`/`outingName` (movements y contactMovements); el paso `--delete-legacy` libera `events` para el módulo nuevo. El script solo toca lo viejo: una salida vieja es un documento de `events` **sin `dateFrom`**, y solo renombra los movimientos cuyo `eventId` es de una de ellas, así que puede volver a correr sin dañar los eventos nuevos ni sus deudas. Ver `workers/notifications/README.md`. Las fotos ya subidas siguen en `fbu/events/…` en Cloudinary.
  - **Reparto** (`OutingSplitter`, puro y con tests): partes iguales (`floor(resto / n)`) entre quienes no tienen parte fijada a mano; el sobrante del redondeo va al primer pagador que participe sin parte fijada (si no, al primer participante sin parte fijada). Cada participante sin parte fijada tiene `units` (partes de la cuenta, 1 por defecto, hasta 9; se guarda solo si es > 1 y no está fijada): el resto se divide entre la suma de partes y a cada uno le tocan `units` de ellas (un contador `[−] ×2 [+]` bajo el nombre en el formulario; "Partes iguales" lo reinicia). Cada participante le debe a cada pagador `parte × lo que puso / total`, redondeado con el método del mayor residuo para que no se pierda ningún peso.
  - **Crear** escribe en un solo batch la salida y una deuda `kind: outing` por par deudor → pagador (con `outingId`/`outingName`, `createdBy` = autor de la salida), más sus entradas de `auditLog` (`entity: outing` y `movement`). Las deudas se aplican al saldo de una vez; solo su **deudor** puede rechazarlas (aunque las haya escrito otra persona).
  - **Estado calculado** (`OutingProgress`, nunca se guarda): abierta mientras alguna deuda activa de la salida tenga algo pendiente según `PairLedger`; cerrada cuando todas quedan pagadas o compensadas (o no hay deudas). Un pago rechazado lo reabre solo. Quien rechazó su parte aparece en pendientes con "Rechazó su parte".
  - **Editar** (solo el autor; `OutingEditPlan`): por cada par sin pagos se eliminan las deudas viejas y se escriben las nuevas; si ya hubo pagos, solo se escribe la diferencia (una deuda extra, o una deuda en sentido contrario que `PairLedger` compensa). **Eliminar** (solo el autor y solo si nadie ha pagado) es soft delete de la salida y de sus deudas. Las deudas que alguien enlaza a mano desde "Registrar deuda" cuentan en la salida, pero editar o eliminar no las toca.
  - La lista escucha `outings` (`deleted == false`, por `date`) y calcula el progreso con los movimientos activos que ya lee Saldos; el detalle además escucha las deudas de la salida (`outingId ==`) en cualquier estado. Las filas tipo Salida de Saldos abren el detalle de la salida.
  - **Fotos con precios marcados** (`presentation/photos`): la cámara de arriba a la izquierda del formulario abre la cámara del sistema (`ReceiptPicker`: 1600 px, JPEG 80, ≤ 1 MB) y luego el **editor de precios**. En el editor, a la derecha están los miembros del grupo; al tocar uno y arrastrar sobre la foto se dibuja un recuadro de su color alrededor de un precio (una persona puede tener varios). El recuadro se recorta (`PhotoProcessor`) y se lee con ML Kit (`PriceReader` + `parsePrice`, puro y con tests); si no se lee, se avisa y el precio se escribe a mano (no se puede terminar con recuadros sin precio). Hasta 4 fotos ("Fotos de la salida": portada con presión larga, quitar, cámara o galería); los recuadros se guardan como datos en `photos[].marks` y se dibujan encima al mostrarla (la imagen en Cloudinary queda limpia).
  - **Reparto con recuadros** (`OutingSplitter.split(consumed:)`): quien tiene recuadros paga lo suyo más una parte del resto (propina, compartidos) en proporción a lo que consumió; si hay participantes sin recuadros, el resto se divide primero en partes iguales por persona, ellos pagan esa parte y la de los demás sigue lo consumido. Las partes fijadas a mano siguen mandando. Marcar a alguien en una foto lo vuelve participante y no se puede desmarcar mientras tenga recuadros.
  - Las fotos se suben al guardar (`OutingActions`, un reintento); si alguna falla, la salida se guarda igual sin ella y el toast lo dice. En el detalle, la portada y ⋮ → "Fotos" abren el visor con los recuadros y lo marcado por persona; su autor edita fotos y precios desde ahí (pasa por `OutingEditPlan`).
- Eventos (`features/events`; ruta `/events`, pestaña de la barra): un plan con **varias secciones** (un viaje, un cumpleaños); cada sección se llena **igual que una salida** (`BillForm`, el mismo formulario: quién pagó, partes iguales, ajuste manual, ×N, nota, fotos con recuadros de precio y personas externas). Lo que importa es el **consolidado del evento**, no el de cada sección.
  - **Datos** (`groups/{gid}/events/{eid}` y su subcolección `sections`): `dateFrom`/`dateTo` son informativas (no limitan cuándo se edita). Un documento de `events` sin `dateFrom` es una salida vieja que no se migró y se ignora (`EventMapper.fromFirestore` devuelve `null`). Las fotos van a Cloudinary (`fbu/events/{gid}`); `eventPhotoUploaderProvider` usa el mismo `CloudinaryOutingPhotoUploader` con otra carpeta.
  - **Consolidado** (`EventLedger`, puro y con tests; el ejemplo del handoff da +375.000 / +105.000 / +15.000 / −105.000 / −170.000 / −220.000): `gastó[u]` = suma de sus partes (la parte de un externo la cubren los pagadores de esa sección en proporción a lo que pusieron, con el mayor residuo), `puso[u]` = lo que pagó, `balance = puso − gastó` (suma 0). La **liquidación mínima** reutiliza `simplifyDebts` por uid (el resultado es estable entre dispositivos). «N pagos en lugar de M»: M es la suma de `OutingSplitter.debtsOf` de cada sección.
  - **Estados** (siempre calculados, `EventProgress`): **Abierto** (`status: open`) → **Cerrado** (`closed`, con pagos pendientes) → **Saldado** (todo pagado o compensado, o sin pagos). Un pago rechazado deja el evento en Cerrado.
  - **Cerrar = liquidar** (solo el autor; `EventClosePlan`): un batch actualiza el evento (`status: closed`, `closedAt`, `closedBy`, `settlementVersion + 1`, `settlement`) y escribe una deuda `kind: event` por pago mínimo (`eventId`, `eventName`, `concept: "Evento · {nombre}"`, `createdBy` = autor), con su `auditLog`. Las deudas se aplican al saldo de una vez y solo su **deudor** puede rechazarlas. Un evento cerrado está **bloqueado**: nadie agrega, edita ni elimina secciones ni cambia el evento. Solo el autor lo **reabre** (los pagos ya creados siguen en Saldos). Al **cerrar otra vez** se re-liquida: se eliminan los pagos de la liquidación anterior que nadie pagó, se conservan los que tienen pagos (o a los que apunta un pago; su monto completo se descuenta de los netos) y se crea solo lo que falta; los rechazados se recalculan.
  - **Permisos**: cualquier participante del evento agrega secciones (mientras está abierto); una sección la edita, reordena o elimina (soft delete) quien la agregó o el autor del evento; solo el autor edita el evento (abierto), lo cierra, lo reabre y lo elimina (soft delete del evento y de sus deudas activas, solo si nadie ha pagado ni hay pagos que las apunten). «Registrar deuda» no enlaza deudas manuales a eventos: las deudas de evento salen solo de la liquidación.
  - **Pantallas**: lista (Abiertos, Cerrados y «Saldados» colapsado), «Nuevo evento» (fotos, nombre, descripción, desde/hasta, participantes; las secciones se arman en memoria como `BillDraft` y se guardan con el evento; se puede crear sin secciones), «Sección» (`SectionFormScreen`, los candidatos son los participantes del evento) y detalle con pestañas Secciones · Personas · Liquidación. Las filas tipo Evento de Saldos abren el detalle del evento (`TypeChipKind.event`, filtro «Eventos»).
  - Escrituras en `groups/{gid}/auditLog` (`entity: event`, `section` y `movement`). Las reglas (`events/{eid}`, `sections/{sid}`, `writtenByEventAuthor`) validan permisos y estado; no pueden comprobar que partes y liquidación cuadren (riesgo aceptado entre amigos).
- Los saldos se calculan en la app (`PairLedger`) a partir de los movimientos activos del grupo: cada pago liquida sus `appliedTo` (del pendiente más antiguo al más reciente), lo que ya no puede aplicar va a los demás pendientes de esa dirección y el sobrante queda como "Saldo a favor". Al final, lo pendiente en una dirección se **compensa** con lo pendiente en la otra (del más antiguo al más reciente, solo dentro del mismo grupo). Así, entre dos personas solo queda pendiente una dirección por grupo: el pendiente que sobrevive muestra "compensada" (`PendingItem.offset`) y los que se cancelan del todo quedan en `offsetIds`. El cruce se calcula; nunca se escribe. `balancesWith`/`netBalance` usan `debtsFromMovements`. Para el saldo la app escucha solo los movimientos **activos** del grupo (`status == active`).
- Nada más se lee completo: el historial de una persona va por páginas de 20 (`pairHistoryProvider`, infinite scroll; la primera página en vivo y las anteriores con `startAfterDocument`), por `pairKey` en un grupo o con collection group (`participants array-contains` + `pairKey`) en "Todos los grupos"; "Últimos movimientos" lee los 10 más recientes del usuario. Los índices están en `firestore.indexes.json` (se publican con `firebase deploy --only firestore:indexes`).
- El + del Home tiene tres opciones: «Agregar movimiento», «Agregar salida» («Comida o plan con cuenta repartida») y «Agregar evento» («Viaje o plan con varios gastos»).
- En el Home, "Agregar ingreso", "Agregar pago", "Agregar deuda" (y "Agregar movimiento" del +) piden primero la persona del grupo activo o una persona externa (`showPersonPicker`: ingreso solo ofrece a quien te debe y pago a quien le debes) y luego abren los mismos sheets de Saldos (`startQuickMovement`).
- **Personas externas** (`features/contacts`): gente sin cuenta con la que el usuario lleva deudas. El catálogo es **personal** (`users/{uid}/contacts`, se gestiona desde el menú del avatar → "Personas externas"; límite suave de 50) y nunca entra a un grupo.
  - En un libro, una salida o un evento se identifican como `contact:{cid}` (`ContactParty`; los uid de Firebase no llevan `:`).
  - Sus movimientos viven en `users/{uid}/contactMovements` y se leen como `LedgerMovement` con `groupId = ContactLedger.id` (`'contacts'`), así reutilizan `PairLedger`, `BalancesOverview`, los sheets y `PersonBalanceScreen` (ruta `/contact/:contactId`; `partyProfileProvider` dibuja a un externo como un usuario). `MovementActions` enruta por `groupId` a `ContactMovementsRepository`, que **no notifica a nadie**.
  - No se rechazan (no hay otra parte); su autor los elimina (soft delete). Al pagarle a un externo no se eligen cuentas.
  - Saldos tiene tres pestañas: grupo activo, "Todos" (grupos) y "Externos" (`contactsOverviewProvider`); los externos no suman en la gráfica ni en "Últimos movimientos" del Home.
  - Un externo solo se elimina con saldo en $ 0 (`ContactValidators.canDelete`); su historial se conserva.
  - **En salidas** el autor agrega externos de su catálogo como participantes (nunca pagadores). Entran en el reparto, pero `OutingSplitter.debtsOf` **no les crea deudas**: su parte la cubren los pagadores. La salida guarda su `name` y `color` (los demás miembros no leen el catálogo; `OutingGuestsScope` los dibuja) y `memberUids` los excluye. En el detalle, el autor toca a un externo para registrar su deuda privada (parte y salida precargados). En un evento lo mismo vale para cada sección: su autor toca al externo en el detalle de la sección (parte y concepto «Evento · Sección» precargados); la parte del externo la cubren los pagadores de esa sección.
- Notificaciones: `NotifyingMovementsRepository` y `NotifyingGroupsRepository` (decoradores conectados en `movementsRepositoryProvider` y `groupsRepositoryProvider`) llaman al Worker **después** de cada escritura exitosa, sin esperar la respuesta y sin romper la acción si falla:
  - movimiento creado, rechazado o eliminado;
  - salida creada (`NotifyingOutingsRepository`, tipo `outing.created`): cada persona de la salida recibe su parte;
  - evento creado (`NotifyingEventsRepository`, tipo `event.created`): cada participante que siga en el grupo, menos el autor, recibe «te agregó a…»; las secciones escritas en el mismo batch no avisan aparte;
  - sección agregada a un evento abierto (`addSection`, tipo `event.section_added`): las personas de esa sección (pagadores y participantes con cuenta, sin invitados externos) que sigan en el grupo, menos quien la agregó, reciben su parte o lo que pagaron; editar, eliminar o reordenar secciones no avisa;
  - evento cerrado (`NotifyingEventsRepository`, tipo `event.closed`): cada participante que siga en el grupo, menos el autor, recibe lo que debe o le deben según `settlement` (clave por `settlementVersion`: cerrar otra vez avisa de nuevo). Editar o reabrir un evento no avisa; los pagos y rechazos ya avisan desde Saldos;
  - unirse o pedir unirse;
  - salir;
  - aprobar y eliminar miembros.

  El Worker relee Firestore para validar quién lo hizo, elige destinatarios y crea `notificationLog/{key}` para enviar cada aviso una sola vez (ver `workers/notifications/README.md`). Los mensajes FCM son **solo de datos**; la app dibuja la notificación (`LocalNotifications`, canales `movements` y `groups`):
  - **Confirmar** marca el movimiento como visto (`seenBy`) en un isolate de fondo, sin cambiar su estado ni el saldo.
  - **Rechazar** abre `personBalanceFor(..., movementId, reject: true)`, que muestra el detalle con el diálogo de rechazo.
  - Tocar la notificación abre la ruta de `NotificationContent.routeOf`. En frío la abre el splash; con la app viva, `NotificationRouteListener`.

  El token se registra al iniciar sesión (`pushSyncProvider`) y se retira con `deletedAt` al cerrar sesión. El permiso se pide una sola vez al llegar al Home. El aviso de una salida o de un evento no tiene "Confirmar" ni "Rechazar": abre el detalle de la salida o del evento.
- "Últimos movimientos" y la gráfica del Home salen de los movimientos reales. La gráfica la calcula `MovementsHomeActivityRepository` con `activitySeriesOf`:
  - "Pagado" son los pagos del usuario en cada franja más lo que puso para pagar la cuenta de cada salida.
  - "Te deben" y "Debes" son los saldos netos por persona al cierre de cada franja.

  `FakeHomeActivityRepository`, `FakeOutingsRepository` y `FakeEventsRepository` (con los datos de las capturas) viven solo en `test/support`.

## Versiones (actualización obligatoria y recomendada)

La app se reparte como APK de release por chat (sin Play Store). La política vive en un único documento de Firestore, `appConfig/android`, que se edita a mano desde la consola: `minBuild` (int), `latestBuild` (int), `latestVersion` (texto, solo se muestra, ej. `"1.1.0"`), `updateUrl?` (link de descarga) y `message?`.

- **Se compara por build** (`versionCode`, el `+N` del `pubspec.yaml`; `PackageInfo.buildNumber` en `installedBuildProvider`), nunca por el texto de la versión ni por el `VERSION` del `.env` (que solo se muestra). Cada release sube el `+N`. 1.1.0 = `1.1.0+3`.
- `evaluateUpdate` (puro, con tests) devuelve `UpdateRequired` (build < `minBuild`), `UpdateOptional` (build < `latestBuild`) o `UpToDate`. **Fail-open**: sin documento, sin red o malformado, la app sigue funcionando.
- `updateStatusProvider` escucha el documento, así que subir `minBuild` bloquea al instante las apps abiertas. **Obligatoria:** `FbuApp` (builder de `MaterialApp.router`) cubre cualquier ruta con `UpdateRequiredScreen` (sin botón atrás; con `updateUrl` muestra «Descargar actualización», sin él «Pídele el APK nuevo a quien administra la app»). El splash espera el primer estado (máx. ~4 s). **Recomendada:** `HomeShell` muestra `UpdateAvailableDialog` una vez por sesión; «Ahora no» guarda el `latestBuild` en `SharedPreferencesAsync` (`fbu.dismissed_update_build`) y no vuelve a salir hasta que cambie. El link se abre con `AppSettings.openUrl` (canal `fbu/system`, `ACTION_VIEW`).
- **Las versiones viejas no tienen esta pantalla**, así que las frenan las **reglas de Firestore**: cada build nuevo escribe su número en `users/{uid}.appBuild` (`UserProfileRepository.stampClientBuild`, solo si cambia; se espera en `FirebaseAuthRepository._destinationFor`, en `initialDestinationProvider` y en `clientBuildStampProvider`, de la que dependen `membershipIndexSyncProvider` y `pushSyncProvider`; `createWithNickname` lo incluye al crear el perfil). Las reglas (`supportedClient()`) dejan pasar si `appConfig/android` no existe o si `appBuild >= minBuild`; `signedIn()` = sesión + `supportedClient()`. Solo `nicknames` (create), `users/{uid}` y `users/{uid}/fcmTokens` usan `authenticated()` (sin la puerta) porque deben funcionar antes del sello. El Worker usa service account y no se ve afectado.
- **Orden de publicación:** (1) compilar el APK nuevo, firmado con la misma llave de siempre; (2) crear/actualizar `appConfig/android` (para 1.1.0: `minBuild: 3`, `latestBuild: 3`, `latestVersion: "1.1.0"`, y `updateUrl` si el APK está en un link); (3) publicar las reglas (`firebase deploy --only firestore:rules`; desde aquí las versiones sin sello ven errores en todo); (4) mandar el APK. Para solo sugerir una versión, subir `latestBuild`/`latestVersion`; para exigirla, subir `minBuild`.
- **Rollback:** borrar `appConfig/android` o poner `minBuild: 0` desbloquea a todos.
- **Subir de versión:** `/subir-version X.Y.Z [obligatoria]` (`.claude/skills/subir-version/SKILL.md`) sube `pubspec.yaml` a `X.Y.Z+(N+1)`, revisa solo la línea `VERSION` del `.env` (no la edita) y da los valores de `appConfig/android` (`latestBuild`, `latestVersion` y, si es obligatoria, `minBuild`, que se sube después de mandar el APK).

## Reglas de negocio (no negociables)

- **El dinero se maneja en enteros (pesos COP).** Nunca usar `double` para montos.
- Los saldos **se calculan**; no se guardan.
- El total de una salida ya incluye la propina; se reparte según las partes (iguales, o ajustadas a mano por persona).
- **Nada se borra físicamente:** soft delete con `deletedAt`. Todo cambio deja un registro en `auditLog`, que es solo de escritura.
- El algoritmo de simplificación de deudas (minimizar transferencias) vive en `features/balances/domain` (`simplifyDebts`) y debe tener tests unitarios. La pantalla de Saldos trabaja por pares; la simplificación aún no tiene UI.

## Sistema de diseño

- Referencia de estilo: Revolut (oscuro, sobrio, premium).
- Colores: fondo `#111111`, tarjetas `#1A1A1A`, inputs/chips `#242424`, bordes `#2E2E2E`, texto `#F2F2F2` (secundario al 60%, deshabilitado al 38%), acento `#28DE4B`, negativo `#FF5A5F`, advertencia `#FFB020`.
- **El texto sobre el acento verde siempre es `#111111`.**
- Tipografía: Satoshi (títulos, desde assets) + Inter (cuerpo y montos, con cifras tabulares).
  - Inter (licencia OFL) está en el repo: `assets/fonts/Inter-{Regular,Medium,SemiBold}.ttf`.
  - **Satoshi no se sube al repo**: su licencia (ITF Free Font License) prohíbe publicarla y el repo es público. Está en `.gitignore`. Para compilar desde un clon nuevo, descárgala de fontshare.com/fonts/satoshi y copia `Fonts/WEB/fonts/Satoshi-Bold.ttf` a `assets/fonts/Satoshi-Bold.ttf`.
- Espaciado en múltiplos de 8; radios de 12 (inputs y tarjetas) y pill (botones).
- **Prohibido hardcodear colores, tamaños o estilos de texto en los widgets:** todo sale de `AppTokens` (ThemeExtension) y del `ThemeData`.
- Diseño edge-to-edge; respetar la barra de navegación por gestos.
- Toda animación debe respetar `MediaQuery.disableAnimations`.

## Convenciones

- Código, nombres y comentarios en **inglés**. Textos visibles para el usuario en **español**.
- Montos formateados con `intl` en `es_CO` (ej.: `$ 48.500`).
- Widgets pequeños y en su propio archivo cuando pasen de ~150 líneas.
- No usar `print`; usar un logger.
- Cada pantalla contempla sus estados: cargando (skeleton), vacío, error y contenido.

## Comandos

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # tras cambiar modelos o providers
flutter analyze
flutter test
flutter run
cd workers/notifications && npm test && npm run typecheck  # Worker de notificaciones
```

## Reglas para Claude

- **No agregar paquetes nuevos sin preguntar primero.**
- No modificar `firebase_options.dart`, `google-services.json` ni las Security Rules sin que se pida.
- No cambiar el sistema de diseño ni los tokens por cuenta propia.
- Antes de dar una tarea por terminada, ejecutar `flutter analyze` y `flutter test` (y `npm test` + `npm run typecheck` en `workers/notifications` si se tocó el Worker) y corregir lo que falle.
- Nunca incluir secretos, claves ni datos reales de los amigos en el código o en los commits.
- Codigo en inglés
- Respuestas en chat en español
- **Plan mode → implementación con Sonnet.** En plan mode, el razonamiento y el plan se hacen con el modelo y el esfuerzo configurados en la sesión. Al aprobarse el plan, el código **no** lo escribe la sesión principal: se lanza el agente `implementer` (`.claude/agents/implementer.md`: `model: sonnet`, que siempre apunta al Sonnet más reciente, y `effort: high`) con el plan completo y el contexto necesario. La sesión principal revisa su reporte, verifica que `flutter analyze` y `flutter test` pasen y le responde al usuario. Esto aplica siempre, salvo que el prompt indique otra cosa (otro modelo, otro esfuerzo o implementar directamente).