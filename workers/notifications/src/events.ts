/**
 * What each notification request means: whether the caller really did it
 * (checked against the documents, never against the request), who gets
 * it and the key that keeps it from being sent twice. Pure: the documents
 * are read by `index.ts`.
 */
import { type Doc, int, str, strings } from './firestore_value';

export const movementEventTypes = [
  'movement.created',
  'movement.rejected',
  'movement.deleted',
] as const;
export const selfMemberEventTypes = [
  'member.joined',
  'member.requested',
  'member.left',
] as const;
export const adminMemberEventTypes = [
  'member.approved',
  'member.removed',
] as const;

/** Someone created an outing (and its debts). */
export const outingCreatedType = 'outing.created';

/** Someone created an event: its participants are told they were added. */
export const eventCreatedType = 'event.created';

/** Someone added a section to an existing event. */
export const eventSectionAddedType = 'event.section_added';

/** The author of an event closed it (its settlement is in the ledger). */
export const eventClosedType = 'event.closed';

export type MovementEventType = (typeof movementEventTypes)[number];
export type SelfMemberEventType = (typeof selfMemberEventTypes)[number];
export type AdminMemberEventType = (typeof adminMemberEventTypes)[number];

export type NotifyRequest =
  | { type: MovementEventType; groupId: string; movementIds: string[] }
  | { type: typeof outingCreatedType; groupId: string; outingId: string }
  | { type: typeof eventClosedType; groupId: string; eventId: string }
  | { type: typeof eventCreatedType; groupId: string; eventId: string }
  | {
      type: typeof eventSectionAddedType;
      groupId: string;
      eventId: string;
      sectionId: string;
    }
  | { type: SelfMemberEventType; groupId: string }
  | { type: AdminMemberEventType; groupId: string; memberUid: string };

/** One notification: the same data for every recipient. */
export interface Delivery {
  /** Id of its `notificationLog` document. */
  key: string;
  recipients: string[];
  data: Record<string, string>;
}

/** A request that must not send anything. */
export class EventError extends Error {
  constructor(
    readonly status: 400 | 403 | 404 | 409,
    message: string,
  ) {
    super(message);
  }
}

/** A movement payment from "Todos los grupos" writes one per group. */
export const maxMovementsPerRequest = 10;

const idPattern = /^[A-Za-z0-9_-]{1,128}$/;

function isId(value: unknown): value is string {
  return typeof value === 'string' && idPattern.test(value);
}

function isOneOf<T extends string>(
  values: readonly T[],
  value: unknown,
): value is T {
  return typeof value === 'string' && (values as readonly string[]).includes(value);
}

export function parseRequest(body: unknown): NotifyRequest {
  if (typeof body !== 'object' || body === null) {
    throw new EventError(400, 'body must be an object');
  }
  const { type, groupId, movementIds, memberUid, outingId, eventId, sectionId } =
    body as Record<string, unknown>;
  if (!isId(groupId)) throw new EventError(400, 'invalid groupId');
  if (type === outingCreatedType) {
    if (!isId(outingId)) throw new EventError(400, 'invalid outingId');
    return { type, groupId, outingId };
  }
  if (type === eventClosedType || type === eventCreatedType) {
    if (!isId(eventId)) throw new EventError(400, 'invalid eventId');
    return { type, groupId, eventId };
  }
  if (type === eventSectionAddedType) {
    if (!isId(eventId)) throw new EventError(400, 'invalid eventId');
    if (!isId(sectionId)) throw new EventError(400, 'invalid sectionId');
    return { type, groupId, eventId, sectionId };
  }
  if (isOneOf(movementEventTypes, type)) {
    if (
      !Array.isArray(movementIds) ||
      movementIds.length === 0 ||
      movementIds.length > maxMovementsPerRequest ||
      !movementIds.every(isId)
    ) {
      throw new EventError(400, 'invalid movementIds');
    }
    return { type, groupId, movementIds: [...new Set(movementIds)] };
  }
  if (isOneOf(selfMemberEventTypes, type)) return { type, groupId };
  if (isOneOf(adminMemberEventTypes, type)) {
    if (!isId(memberUid)) throw new EventError(400, 'invalid memberUid');
    return { type, groupId, memberUid };
  }
  throw new EventError(400, 'unknown type');
}

/** "Santiago Ruiz", or the nickname when there is no name. */
export function displayName(profile: Doc | null): string {
  if (profile === null) return '';
  const name = str(profile.data, 'displayName')?.trim() ?? '';
  return name.length > 0 ? name : (str(profile.data, 'nickname') ?? '');
}

/** Admins in promotion order; older groups only have the owner. */
export function adminsOf(group: Doc): string[] {
  const admins = strings(group.data, 'admins');
  if (admins.length > 0) return admins;
  const owner = str(group.data, 'ownerUid');
  return owner === null ? [] : [owner];
}

/** A timestamp as a document id fragment (`20261127T101500123456Z`). */
export function stamp(timestamp: string | null): string {
  if (timestamp === null) throw new EventError(409, 'missing timestamp');
  return timestamp.replace(/[^0-9A-Za-z]/g, '');
}

function without(uids: string[], ...excluded: string[]): string[] {
  return [...new Set(uids)].filter((uid) => !excluded.includes(uid));
}

function baseData(
  type: string,
  group: Doc,
  actorUid: string,
  actorName: string,
): Record<string, string> {
  return {
    type,
    groupId: group.id,
    groupName: str(group.data, 'name') ?? '',
    actorUid,
    actorName,
  };
}

export interface MovementContext {
  caller: string;
  group: Doc;
  actor: Doc | null;
  movement: Doc;
}

export function movementDelivery(
  type: MovementEventType,
  { caller, group, actor, movement }: MovementContext,
): Delivery {
  const m = movement.data;
  const participants = strings(m, 'participants');
  const debtor = str(m, 'debtorUid');
  const creditor = str(m, 'creditorUid');
  const createdBy = str(m, 'createdBy');
  const status = str(m, 'status');
  const amount = int(m, 'amount');
  if (
    debtor === null ||
    creditor === null ||
    createdBy === null ||
    amount === null ||
    !participants.includes(caller)
  ) {
    throw new EventError(403, 'not a party of the movement');
  }
  const other = caller === debtor ? creditor : debtor;

  let recipient: string;
  let prefix: string;
  switch (type) {
    case 'movement.created':
      if (createdBy !== caller) throw new EventError(403, 'not its author');
      if (status !== 'active') throw new EventError(409, 'not active');
      recipient = other;
      prefix = 'mc';
      break;
    case 'movement.rejected':
      if (status !== 'rejected' || str(m, 'rejectedBy') !== caller) {
        throw new EventError(409, 'not rejected by the caller');
      }
      recipient = createdBy;
      prefix = 'mr';
      break;
    case 'movement.deleted':
      if (createdBy !== caller) throw new EventError(403, 'not its author');
      if (status !== 'deleted') throw new EventError(409, 'not deleted');
      recipient = other;
      prefix = 'md';
      break;
  }

  const data: Record<string, string> = {
    ...baseData(type, group, caller, displayName(actor)),
    movementId: movement.id,
    movementType: str(m, 'type') ?? '',
    debtorUid: debtor,
    creditorUid: creditor,
    amount: String(amount),
    concept: str(m, 'concept') ?? '',
  };
  if (type === 'movement.rejected') {
    data.rejectReason = str(m, 'rejectReason') ?? '';
  }
  return {
    key: `${prefix}_${group.id}_${movement.id}`,
    recipients: without([recipient], caller),
    data,
  };
}

/** The audit entry that tells a leave or a removal from a cancelled or
 * rejected request (both end with the same member document). */
export interface AuditCheck {
  entityId: string;
  action: string;
  timestamp: string;
}

export function auditCheckFor(
  request: NotifyRequest,
  caller: string,
  member: Doc | null,
): AuditCheck | null {
  if (member === null) return null;
  switch (request.type) {
    case 'member.left': {
      const leftAt = str(member.data, 'leftAt');
      return leftAt === null
        ? null
        : { entityId: caller, action: 'leave', timestamp: leftAt };
    }
    case 'member.removed': {
      const removedAt = str(member.data, 'removedAt');
      return removedAt === null
        ? null
        : { entityId: request.memberUid, action: 'remove', timestamp: removedAt };
    }
    default:
      return null;
  }
}

export interface MemberContext {
  caller: string;
  group: Doc;
  actor: Doc | null;
  /** `members/{uid}` of the caller, or of the target for admin events. */
  member: Doc | null;
  /** Profile of the target of an admin event. */
  target: Doc | null;
  /** The audit entry of [auditCheckFor] exists. */
  audited: boolean;
}

export function memberDelivery(
  request: Exclude<
    NotifyRequest,
    | { type: MovementEventType }
    | { type: typeof outingCreatedType }
    | { type: typeof eventClosedType }
    | { type: typeof eventCreatedType }
    | { type: typeof eventSectionAddedType }
  >,
  { caller, group, actor, member, target, audited }: MemberContext,
): Delivery {
  if (member === null) throw new EventError(404, 'member not found');
  const status = str(member.data, 'status');
  const members = strings(group.data, 'members');
  const actorName = displayName(actor);
  const gid = group.id;

  switch (request.type) {
    case 'member.joined': {
      if (status !== 'active' || !members.includes(caller)) {
        throw new EventError(409, 'not an active member');
      }
      return {
        // Shared with `member.approved`, so a member is announced once.
        key: `mj_${gid}_${caller}_${stamp(str(member.data, 'joinedAt'))}`,
        recipients: without(members, caller),
        data: {
          ...baseData(request.type, group, caller, actorName),
          memberUid: caller,
          memberName: actorName,
        },
      };
    }
    case 'member.requested': {
      if (
        status !== 'pending' ||
        !strings(group.data, 'pendingMembers').includes(caller)
      ) {
        throw new EventError(409, 'not a pending member');
      }
      return {
        key: `mq_${gid}_${caller}_${stamp(str(member.data, 'joinedAt'))}`,
        recipients: without(adminsOf(group), caller),
        data: {
          ...baseData(request.type, group, caller, actorName),
          memberUid: caller,
          memberName: actorName,
        },
      };
    }
    case 'member.left': {
      if (status !== 'left' || members.includes(caller) || !audited) {
        throw new EventError(409, 'did not leave as a member');
      }
      return {
        key: `ml_${gid}_${caller}_${stamp(str(member.data, 'leftAt'))}`,
        recipients: without(members, caller),
        data: {
          ...baseData(request.type, group, caller, actorName),
          memberUid: caller,
          memberName: actorName,
        },
      };
    }
    case 'member.approved':
    case 'member.removed':
      break;
  }

  const targetUid = request.memberUid;
  if (!adminsOf(group).includes(caller)) throw new EventError(403, 'not an admin');
  const data = {
    ...baseData(request.type, group, caller, actorName),
    memberUid: targetUid,
    memberName: displayName(target),
  };
  if (request.type === 'member.approved') {
    if (status !== 'active' || !members.includes(targetUid)) {
      throw new EventError(409, 'not approved');
    }
    return {
      key: `mj_${gid}_${targetUid}_${stamp(str(member.data, 'joinedAt'))}`,
      recipients: without(members, caller),
      data,
    };
  }
  if (
    status !== 'removed' ||
    str(member.data, 'removedBy') !== caller ||
    members.includes(targetUid) ||
    !audited
  ) {
    throw new EventError(409, 'not removed by the caller');
  }
  return {
    key: `mx_${gid}_${targetUid}_${stamp(str(member.data, 'removedAt'))}`,
    recipients: without([...members, targetUid], caller),
    data,
  };
}

/** `[{uid, <amountKey>}]` of an outing or a section as uid → whole pesos (repeats add up). */
function amountsOf(
  data: Record<string, unknown>,
  key: string,
  amountKey: string,
): Map<string, number> {
  const out = new Map<string, number>();
  const value = data[key];
  if (!Array.isArray(value)) return out;
  for (const item of value) {
    if (typeof item !== 'object' || item === null) continue;
    const entry = item as Record<string, unknown>;
    const uid = str(entry, 'uid');
    const amount = int(entry, amountKey);
    if (uid === null || amount === null) continue;
    out.set(uid, (out.get(uid) ?? 0) + amount);
  }
  return out;
}

export interface OutingContext {
  caller: string;
  group: Doc;
  actor: Doc | null;
  outing: Doc;
}

/**
 * One delivery per person in the outing (payers and participants) but its
 * author, each with their own share: "Ana creó «Asado»: tu parte $ 32.000".
 */
export function outingDeliveries({
  caller,
  group,
  actor,
  outing,
}: OutingContext): Delivery[] {
  const e = outing.data;
  if (str(e, 'createdBy') !== caller) throw new EventError(403, 'not its author');
  if (e.deleted === true) throw new EventError(409, 'deleted');
  const shares = amountsOf(e, 'participants', 'share');
  const paid = amountsOf(e, 'payers', 'amount');
  const members = strings(group.data, 'members');
  const people = without(
    [...paid.keys(), ...shares.keys()].filter((uid) => members.includes(uid)),
    caller,
  );
  const base = {
    ...baseData(outingCreatedType, group, caller, displayName(actor)),
    outingId: outing.id,
    outingName: str(e, 'name') ?? '',
  };
  return people.map((uid) => ({
    key: `oc_${group.id}_${outing.id}_${uid}`,
    recipients: [uid],
    data: {
      ...base,
      share: String(shares.get(uid) ?? 0),
      paid: String(paid.get(uid) ?? 0),
    },
  }));
}

export interface EventContext {
  caller: string;
  group: Doc;
  actor: Doc | null;
  event: Doc;
}

/**
 * One delivery per person in a closed event (the ones still in the group)
 * but who closed it, each with what they owe and are owed in its settlement:
 * "Ana cerró «Viaje»: Debes $ 220.000". Closing again after a reopen is
 * another settlement version, so it is announced again.
 */
export function eventClosedDeliveries({
  caller,
  group,
  actor,
  event,
}: EventContext): Delivery[] {
  const e = event.data;
  if (str(e, 'createdBy') !== caller || str(e, 'closedBy') !== caller) {
    throw new EventError(403, 'not its author');
  }
  if (e.deleted === true) throw new EventError(409, 'deleted');
  if (str(e, 'status') !== 'closed') throw new EventError(409, 'not closed');
  const version = int(e, 'settlementVersion');
  if (version === null || version < 1) throw new EventError(409, 'never closed');

  const owe = new Map<string, number>();
  const owed = new Map<string, number>();
  const settlement = e.settlement;
  if (Array.isArray(settlement)) {
    for (const item of settlement) {
      if (typeof item !== 'object' || item === null) continue;
      const transfer = item as Record<string, unknown>;
      const from = str(transfer, 'from');
      const to = str(transfer, 'to');
      const amount = int(transfer, 'amount');
      if (from === null || to === null || amount === null) continue;
      owe.set(from, (owe.get(from) ?? 0) + amount);
      owed.set(to, (owed.get(to) ?? 0) + amount);
    }
  }

  const members = strings(group.data, 'members');
  const people = without(
    strings(e, 'participantUids').filter((uid) => members.includes(uid)),
    caller,
  );
  const base = {
    ...baseData(eventClosedType, group, caller, displayName(actor)),
    eventId: event.id,
    eventName: str(e, 'name') ?? '',
    version: String(version),
  };
  return people.map((uid) => ({
    key: `ev_${group.id}_${event.id}_${version}_${uid}`,
    recipients: [uid],
    data: {
      ...base,
      owe: String(owe.get(uid) ?? 0),
      owed: String(owed.get(uid) ?? 0),
    },
  }));
}

/**
 * One delivery per participant of a new event (the ones still in the group)
 * but its author: "Ana te agregó a «Viaje»". The sections written with the
 * event are covered by this notice.
 */
export function eventCreatedDeliveries({
  caller,
  group,
  actor,
  event,
}: EventContext): Delivery[] {
  const e = event.data;
  if (str(e, 'createdBy') !== caller) throw new EventError(403, 'not its author');
  if (e.deleted === true) throw new EventError(409, 'deleted');

  const members = strings(group.data, 'members');
  const people = without(
    strings(e, 'participantUids').filter((uid) => members.includes(uid)),
    caller,
  );
  const base = {
    ...baseData(eventCreatedType, group, caller, displayName(actor)),
    eventId: event.id,
    eventName: str(e, 'name') ?? '',
  };
  return people.map((uid) => ({
    key: `evc_${group.id}_${event.id}_${uid}`,
    recipients: [uid],
    data: base,
  }));
}

export interface SectionContext extends EventContext {
  section: Doc;
}

/** An account of a section without a user: a guest of the catalog of its
 * author (`contact:{cid}`, or a participant with a name). */
function isGuest(uid: string, participant: Record<string, unknown> | undefined) {
  return uid.startsWith('contact:') || str(participant ?? {}, 'name') !== null;
}

/**
 * One delivery per person in a section added to an open event (payers and
 * participants with an account, still in the group) but who added it, each
 * with their share and what they paid: "Ana agregó «Hospedaje» a «Viaje»".
 */
export function eventSectionAddedDeliveries({
  caller,
  group,
  actor,
  event,
  section,
}: SectionContext): Delivery[] {
  const e = event.data;
  const s = section.data;
  if (str(s, 'createdBy') !== caller) throw new EventError(403, 'not its author');
  if (e.deleted === true || s.deleted === true) throw new EventError(409, 'deleted');
  if (str(e, 'status') !== 'open') throw new EventError(409, 'not open');

  const guests = new Set<string>();
  if (Array.isArray(s.participants)) {
    for (const item of s.participants) {
      if (typeof item !== 'object' || item === null) continue;
      const participant = item as Record<string, unknown>;
      const uid = str(participant, 'uid');
      if (uid !== null && isGuest(uid, participant)) guests.add(uid);
    }
  }
  const shares = amountsOf(s, 'participants', 'share');
  const paid = amountsOf(s, 'payers', 'amount');
  const members = strings(group.data, 'members');
  const people = without(
    [...paid.keys(), ...shares.keys()].filter(
      (uid) => !uid.startsWith('contact:') && !guests.has(uid) && members.includes(uid),
    ),
    caller,
  );
  const base = {
    ...baseData(eventSectionAddedType, group, caller, displayName(actor)),
    eventId: event.id,
    eventName: str(e, 'name') ?? '',
    sectionId: section.id,
    sectionName: str(s, 'name') ?? '',
  };
  return people.map((uid) => ({
    key: `evs_${group.id}_${event.id}_${section.id}_${uid}`,
    recipients: [uid],
    data: {
      ...base,
      share: String(shares.get(uid) ?? 0),
      paid: String(paid.get(uid) ?? 0),
    },
  }));
}
