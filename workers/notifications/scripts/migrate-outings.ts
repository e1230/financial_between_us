/**
 * One-off migration: "events" became "outings" (Salidas).
 *
 *   groups/{gid}/events/{id}  ->  groups/{gid}/outings/{id}   (same fields)
 *   movements / contactMovements: kind 'event' -> 'outing',
 *                                 eventId/eventName -> outingId/outingName
 *
 * Self-contained on purpose (no imports from `src/`): Node runs it as is.
 *
 *   node scripts/migrate-outings.ts --service-account <key.json>            # dry-run
 *   node scripts/migrate-outings.ts --service-account <key.json> --apply    # copy + rename
 *   node scripts/migrate-outings.ts --service-account <key.json> --delete-legacy --apply
 *
 * - Without `--apply` nothing is written: it only prints what it would do.
 * - Idempotent: copied outings and renamed movements are skipped on re-runs.
 * - `--delete-legacy` is a separate step, run after checking the console: it
 *   removes `groups/{gid}/events/*` documents whose copy exists in `outings`,
 *   so the collection is free for the new events.
 * - It never touches the new events (the module of plans with sections lives
 *   in the same `groups/{gid}/events` collection): an old outing is a
 *   document of `events` WITHOUT `dateFrom`, and a movement is renamed only
 *   when its `eventId` is one of those outings (or already one in `outings`).
 *   Documents with `dateFrom` and the debts of their settlement
 *   (`kind: 'event'`, `eventId` of a new event) are left as they are, so
 *   running it again after the new module is in use is safe.
 * - With `FIRESTORE_EMULATOR_HOST` set, no service account or token is
 *   needed (use `--project` or `GCLOUD_PROJECT` for the project id).
 *
 * The service account key is passed by path and never copied anywhere: keep
 * it out of the repository.
 */
import { readFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';

type Fields = Record<string, unknown>;

interface RawDoc {
  name: string;
  fields?: Fields;
}

interface Write {
  update?: { name: string; fields: Fields };
  updateMask?: { fieldPaths: string[] };
  currentDocument?: { exists: boolean };
  delete?: string;
}

const maxWritesPerCommit = 500;
const pageSize = 300;

function parseArgs(argv: string[]) {
  const args = {
    serviceAccount: null as string | null,
    project: null as string | null,
    apply: false,
    deleteLegacy: false,
  };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--apply') args.apply = true;
    else if (arg === '--delete-legacy') args.deleteLegacy = true;
    else if (arg === '--service-account') args.serviceAccount = argv[++i] ?? null;
    else if (arg === '--project') args.project = argv[++i] ?? null;
    else throw new Error(`Unknown argument: ${arg}`);
  }
  return args;
}

const args = parseArgs(process.argv.slice(2));
const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST ?? null;

interface ServiceAccount {
  client_email: string;
  private_key: string;
  private_key_id?: string;
  project_id?: string;
  token_uri?: string;
}

function loadServiceAccount(): ServiceAccount | null {
  if (args.serviceAccount === null) return null;
  return JSON.parse(readFileSync(args.serviceAccount, 'utf8')) as ServiceAccount;
}

const account = loadServiceAccount();
if (account === null && emulatorHost === null) {
  console.error(
    'Pass --service-account <key.json> (or set FIRESTORE_EMULATOR_HOST).',
  );
  process.exit(1);
}

const project =
  args.project ??
  account?.project_id ??
  process.env.GCLOUD_PROJECT ??
  (emulatorHost === null ? null : 'demo-fbu');
if (project === null) {
  console.error('Pass --project <id>.');
  process.exit(1);
}

const documentsName = `projects/${project}/databases/(default)/documents`;
const base =
  emulatorHost === null
    ? 'https://firestore.googleapis.com/v1'
    : `http://${emulatorHost}/v1`;

/** OAuth access token of the service account (the emulator takes "owner"). */
async function accessToken(): Promise<string> {
  if (account === null) return 'owner';
  const { importPKCS8, SignJWT } = await import('jose');
  const tokenUri = account.token_uri ?? 'https://oauth2.googleapis.com/token';
  const key = await importPKCS8(account.private_key, 'RS256');
  const assertion = await new SignJWT({
    scope: 'https://www.googleapis.com/auth/datastore',
  })
    .setProtectedHeader({ alg: 'RS256', typ: 'JWT', kid: account.private_key_id })
    .setIssuer(account.client_email)
    .setSubject(account.client_email)
    .setAudience(tokenUri)
    .setIssuedAt()
    .setExpirationTime('1h')
    .sign(key);
  const response = await fetch(tokenUri, {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) {
    throw new Error(`Token request failed: ${response.status} ${await response.text()}`);
  }
  return ((await response.json()) as { access_token: string }).access_token;
}

const token = await accessToken();

async function call(url: string, init: RequestInit = {}): Promise<Response> {
  return fetch(url, {
    ...init,
    headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
  });
}

/** Every document of the collection [path], in raw REST format. */
async function list(path: string): Promise<RawDoc[]> {
  const docs: RawDoc[] = [];
  let pageToken = '';
  do {
    const query = `pageSize=${pageSize}${pageToken === '' ? '' : `&pageToken=${encodeURIComponent(pageToken)}`}`;
    const response = await call(`${base}/${documentsName}/${path}?${query}`);
    if (!response.ok) {
      throw new Error(`List ${path} failed: ${response.status} ${await response.text()}`);
    }
    const body = (await response.json()) as {
      documents?: RawDoc[];
      nextPageToken?: string;
    };
    docs.push(...(body.documents ?? []));
    pageToken = body.nextPageToken ?? '';
  } while (pageToken !== '');
  return docs;
}

function idOf(doc: RawDoc): string {
  return doc.name.slice(doc.name.lastIndexOf('/') + 1);
}

/** Sends [writes] in commits of at most 500 (only with `--apply`). */
async function commit(writes: Write[]): Promise<void> {
  if (!args.apply) return;
  for (let i = 0; i < writes.length; i += maxWritesPerCommit) {
    const response = await call(`${base}/${documentsName}:commit`, {
      method: 'POST',
      body: JSON.stringify({ writes: writes.slice(i, i + maxWritesPerCommit) }),
    });
    if (!response.ok) {
      throw new Error(`Commit failed: ${response.status} ${await response.text()}`);
    }
  }
}

/** A document of `groups/{gid}/events` that is an old outing: the new events
 * always have `dateFrom`. */
function isLegacyEvent(doc: RawDoc): boolean {
  return !('dateFrom' in (doc.fields ?? {}));
}

/** The write that renames the event fields of a movement, or `null` when it
 * is already migrated or does not belong to an old outing. [outingIds] are the
 * ids of the old outings (never of a new event): a debt of a new event has
 * `kind: 'event'` and an `eventId` that is not among them, and stays as it is. */
function renameWrite(doc: RawDoc, outingIds: ReadonlySet<string>): Write | null {
  const fields = { ...(doc.fields ?? {}) };
  const kind = (fields.kind as { stringValue?: string } | undefined)?.stringValue;
  const eventId = (fields.eventId as { stringValue?: string } | undefined)?.stringValue;
  if (eventId === undefined || !outingIds.has(eventId)) return null;
  const hasId = 'eventId' in fields;
  const hasName = 'eventName' in fields;
  if (kind !== 'event' && !hasId && !hasName) return null;

  const mask: string[] = [];
  const next: Fields = {};
  if (kind === 'event') {
    mask.push('kind');
    next.kind = { stringValue: 'outing' };
  }
  if (hasId) {
    mask.push('outingId', 'eventId');
    next.outingId = fields.eventId;
  }
  if (hasName) {
    mask.push('outingName', 'eventName');
    next.outingName = fields.eventName;
  }
  return {
    update: { name: doc.name, fields: next },
    updateMask: { fieldPaths: mask },
    currentDocument: { exists: true },
  };
}

function auditWrite(
  groupId: string,
  before: Fields,
  after: Fields,
): Write {
  const id = randomBytes(10).toString('hex');
  return {
    update: {
      name: `${documentsName}/groups/${groupId}/auditLog/${id}`,
      fields: {
        action: { stringValue: 'migrate' },
        entity: { stringValue: 'outing' },
        entityId: { stringValue: 'all' },
        before: { mapValue: { fields: before } },
        after: { mapValue: { fields: after } },
        uid: { stringValue: 'migration' },
        timestamp: { timestampValue: new Date().toISOString() },
      },
    },
    currentDocument: { exists: false },
  };
}

const int = (value: number) => ({ integerValue: String(value) });

const mode = args.apply ? 'APPLY' : 'DRY-RUN';
console.log(`[${mode}] project ${project}${emulatorHost === null ? '' : ` (emulator ${emulatorHost})`}`);

const groups = await list('groups');
console.log(`${groups.length} group(s)`);

if (args.deleteLegacy) {
  // Step 5: free `events` once every copy is verified.
  let deleted = 0;
  for (const group of groups) {
    const gid = idOf(group);
    // Only old outings: the new events (with `dateFrom`) stay.
    const legacy = (await list(`groups/${gid}/events`)).filter(isLegacyEvent);
    if (legacy.length === 0) continue;
    const copied = new Set((await list(`groups/${gid}/outings`)).map(idOf));
    const writes: Write[] = [];
    for (const doc of legacy) {
      if (copied.has(idOf(doc))) writes.push({ delete: doc.name });
      else console.warn(`  ${gid}/events/${idOf(doc)} has no copy in outings: kept`);
    }
    console.log(`groups/${gid}: ${writes.length} legacy event(s) to delete`);
    await commit(writes);
    deleted += writes.length;
  }
  console.log(`${args.apply ? 'Deleted' : 'Would delete'} ${deleted} legacy event(s).`);
  process.exit(0);
}

let copiedTotal = 0;
let movementsTotal = 0;
let contactMovementsTotal = 0;

// The ids of every old outing: the ones still in `events` (without
// `dateFrom`) and the ones already copied to `outings`. A debt is renamed
// only when it points to one of them, never to a new event.
const outingIds = new Set<string>();
for (const group of groups) {
  const gid = idOf(group);
  for (const doc of await list(`groups/${gid}/events`)) {
    if (isLegacyEvent(doc)) outingIds.add(idOf(doc));
  }
  for (const doc of await list(`groups/${gid}/outings`)) outingIds.add(idOf(doc));
}

for (const group of groups) {
  const gid = idOf(group);

  // Step 1: copy the outings as they are (raw fields keep timestamps).
  const existing = new Set((await list(`groups/${gid}/outings`)).map(idOf));
  const legacy = (await list(`groups/${gid}/events`)).filter(isLegacyEvent);
  const writes: Write[] = [];
  let copied = 0;
  for (const doc of legacy) {
    const id = idOf(doc);
    if (existing.has(id)) continue;
    writes.push({
      update: {
        name: `${documentsName}/groups/${gid}/outings/${id}`,
        fields: doc.fields ?? {},
      },
      currentDocument: { exists: false },
    });
    copied++;
  }

  // Step 2: rename the fields of the group's movements.
  let renamed = 0;
  for (const doc of await list(`groups/${gid}/movements`)) {
    const write = renameWrite(doc, outingIds);
    if (write === null) continue;
    writes.push(write);
    renamed++;
  }

  if (copied === 0 && renamed === 0) {
    console.log(`groups/${gid}: nothing to migrate`);
    continue;
  }
  console.log(`groups/${gid}: ${copied} outing(s) to copy, ${renamed} movement(s) to rename`);

  // Step 4: one audit entry per migrated group.
  writes.push(
    auditWrite(
      gid,
      { events: int(legacy.length) },
      { outingsCopied: int(copied), movementsRenamed: int(renamed) },
    ),
  );
  await commit(writes);
  copiedTotal += copied;
  movementsTotal += renamed;
}

// Step 3: the private ledgers with external people.
for (const user of await list('users')) {
  const uid = idOf(user);
  const writes: Write[] = [];
  for (const doc of await list(`users/${uid}/contactMovements`)) {
    const write = renameWrite(doc, outingIds);
    if (write !== null) writes.push(write);
  }
  if (writes.length === 0) continue;
  console.log(`users/${uid}: ${writes.length} contact movement(s) to rename`);
  await commit(writes);
  contactMovementsTotal += writes.length;
}

const verb = args.apply ? 'Done' : 'Would do';
console.log(
  `${verb}: ${copiedTotal} outing(s) copied, ${movementsTotal} movement(s) and ` +
    `${contactMovementsTotal} contact movement(s) renamed.`,
);
if (!args.apply) console.log('Dry-run: nothing was written. Pass --apply to migrate.');
