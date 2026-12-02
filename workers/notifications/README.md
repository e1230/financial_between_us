# Worker de notificaciones

Cloudflare Worker (plan gratuito) que envía las notificaciones push de Financial Between Us con **FCM HTTP v1**. Existe porque el plan Spark de Firebase no incluye Cloud Functions.

## Cómo funciona

1. La app escribe en Firestore como siempre (un pago, una deuda, un rechazo, una salida, alguien que entra o sale de un grupo).
2. Si la escritura funcionó, la app llama a `POST /v1/notify` con el ID token de Firebase del usuario y un cuerpo que solo dice qué pasó:

   ```json
   { "type": "movement.created", "groupId": "g1", "movementIds": ["m1"] }
   { "type": "member.left", "groupId": "g1" }
   { "type": "member.removed", "groupId": "g1", "memberUid": "u2" }
   { "type": "outing.created", "groupId": "g1", "outingId": "o1" }
   { "type": "event.created", "groupId": "g1", "eventId": "e1" }
   { "type": "event.section_added", "groupId": "g1", "eventId": "e1", "sectionId": "s1" }
   { "type": "event.closed", "groupId": "g1", "eventId": "e1" }
   ```

3. El Worker **no le cree al cliente**:
   - verifica el ID token;
   - lee los documentos reales con una service account;
   - comprueba que quien llama sea de verdad el autor (o el admin) y que el estado coincida;
   - decide los destinatarios (`src/events.ts`).
4. Crea `notificationLog/{clave}` solo si no existe. Así, cada aviso sale **una sola vez** aunque la app repita la llamada.
5. Envía un mensaje **solo de datos** y de prioridad alta a cada token de `users/{uid}/fcmTokens` (los que no tienen `deletedAt`). La app arma la notificación: textos en español y los botones "Confirmar" y "Rechazar". Si FCM dice que un token ya no existe, el Worker lo marca con `deletedAt`.

| Tipo | Quién lo envía | Lo reciben |
| --- | --- | --- |
| `movement.created` | el autor del movimiento | la otra parte |
| `movement.rejected` | quien lo rechazó | el autor |
| `movement.deleted` | el autor | la otra parte |
| `member.joined` | quien entró sin aprobación | los demás miembros |
| `member.requested` | quien pidió entrar | los admins |
| `member.left` | quien salió (no cuenta cancelar una solicitud) | los miembros que quedan |
| `member.approved` | el admin que aprobó | la persona aprobada y los demás miembros |
| `member.removed` | el admin que eliminó | la persona eliminada y los demás miembros |
| `outing.created` | el autor de la salida | cada pagador y participante que siga en el grupo, con su propia parte (un aviso por persona) |
| `event.created` | el autor del evento, con el evento no eliminado | cada participante (`participantUids`) que siga en el grupo, menos el autor (un aviso por persona; las secciones escritas junto al evento no se avisan aparte) |
| `event.section_added` | el autor de la sección, con el evento abierto y ni él ni la sección eliminados | las personas de esa sección (pagadores y participantes con cuenta, sin invitados externos) que sigan en el grupo, menos quien la agregó, con su parte y lo que pagó (un aviso por persona; editar, eliminar o reordenar secciones no se avisa) |
| `event.closed` | el autor del evento (`createdBy == closedBy`), con el evento cerrado y no eliminado | cada participante que siga en el grupo, menos quien cerró, con lo que debe y lo que le deben según `settlement` (un aviso por persona; la clave incluye `settlementVersion`, así que cerrar otra vez tras reabrir se avisa de nuevo) |

## Links de invitación

El mismo Worker sirve los links para compartir un grupo (`src/links.ts`). No usan la service account ni leen Firestore.

- `GET /.well-known/assetlinks.json`: le dice a Android que la app `ANDROID_PACKAGE`, firmada con alguno de los certificados de `ANDROID_CERT_SHA256`, abre los links de este dominio (App Links verificados).
- `GET /g/{código}` (p. ej. `/g/LIQ-7K4P`): con la app instalada, Android abre la app directamente y ella inicia la gestión de ingreso. Si no, se ve una página con el código y un botón "Abrir en Financial Between Us" (un `intent://` explícito). Si se define `APK_DOWNLOAD_URL`, también aparece "Descargar la app".

Las dos variables están en `wrangler.toml` y son datos públicos. **Si cambia la llave con la que se firma el APK**, agrega su SHA-256 a `ANDROID_CERT_SHA256` (separado por comas), vuelve a desplegar y reinstala la app para que Android verifique de nuevo. El SHA-256 se obtiene con `keytool -list -v -keystore <archivo>`.

## Puesta en marcha

1. **Service account.** En Google Cloud Console → IAM → Cuentas de servicio del proyecto `financial-between-us`, crea una cuenta con los roles *Firebase Cloud Messaging API Admin* y *Cloud Datastore User*, y descarga una clave JSON. Esa clave nunca va al repositorio.
2. **Dependencias y secreto:**

   ```bash
   cd workers/notifications
   npm install
   npx wrangler login
   npx wrangler secret put FIREBASE_SERVICE_ACCOUNT   # pega el JSON completo
   ```

3. **Despliegue:** `npm run deploy`. Copia la URL que imprime (por ejemplo, `https://fbu-notifications.<tu-subdominio>.workers.dev`) en el `.env` de la app como `NOTIFICATIONS_WORKER_URL`.
4. **Reglas e índices:** publica `firestore.rules` (incluye `fcmTokens` y `notificationLog`). El Worker no necesita índices compuestos.

Si `NOTIFICATIONS_WORKER_URL` no está definida, la app funciona igual pero no envía avisos.

## Desarrollo

```bash
npm test            # vitest: reglas de cada aviso, codificación de Firestore y links
npm run typecheck   # tsc --noEmit
npm run dev         # wrangler dev (pon el secreto en .dev.vars, ignorado por git)
```

## Migración de Eventos a Salidas

Lo que antes eran los «Eventos» (una salida con la cuenta repartida) ahora son **Salidas** (`groups/{gid}/outings`, `kind: 'outing'`, `outingId`/`outingName`, push `outing.created`). El script `scripts/migrate-outings.ts` mueve los datos que ya existían. Es de un solo uso, corre con Node 24 (ejecuta TypeScript directo), solo usa `jose` (ya instalada) y `fetch`:

```bash
cd workers/notifications
node scripts/migrate-outings.ts --service-account ruta/a/la-clave.json                  # dry-run: solo imprime
node scripts/migrate-outings.ts --service-account ruta/a/la-clave.json --apply          # copia y renombra
node scripts/migrate-outings.ts --service-account ruta/a/la-clave.json --delete-legacy --apply   # borra events/ ya copiados
```

- Sin `--apply` no escribe nada. Es idempotente: lo ya copiado o renombrado se salta.
- Copia cada `groups/{gid}/events/{id}` a `outings/{id}` con los mismos campos, renombra los campos de `movements` y de `users/{uid}/contactMovements`, y deja una entrada `action: migrate` en el `auditLog` de cada grupo.
- `--delete-legacy` es un paso aparte (después de verificar en la consola): borra solo los `events/*` que ya tienen copia, para dejar libre la colección para los nuevos eventos.
- **No toca los eventos nuevos** (el módulo de eventos con secciones usa la misma colección `groups/{gid}/events`): una salida vieja es un documento de `events` **sin `dateFrom`**; el script solo copia y borra esos, y solo renombra los movimientos cuyo `eventId` es de una salida vieja (o ya copiada a `outings`). Las deudas `kind: 'event'` de la liquidación de un evento nuevo y sus secciones se quedan como están, así que volver a correrlo es seguro. (Un movimiento con un `eventId` que no es de ninguna salida ya no se renombra.)
- Con `FIRESTORE_EMULATOR_HOST` definida (y `--project`) corre contra el emulador sin service account.
- La clave de la service account se pasa por ruta y nunca va al repositorio.

**Orden de despliegue** (hazlo todo seguido: las versiones viejas de la app dejan de leer y escribir salidas en cuanto se publican las reglas):

1. Publicar reglas e índices: `firebase deploy --only firestore:rules,firestore:indexes`.
2. Correr el script en dry-run y después con `--apply`.
3. `npm run deploy` del Worker.
4. Instalar la app nueva.
5. Verificar en la consola y correr `--delete-legacy --apply`.

## Costos

En el plan gratuito de Workers caben 100.000 solicitudes al día, y FCM no tiene costo. Cada aviso hace entre 3 y 6 lecturas de Firestore y 1 escritura (`notificationLog`), muy por debajo de la cuota diaria de Spark para un grupo de 10 personas.
