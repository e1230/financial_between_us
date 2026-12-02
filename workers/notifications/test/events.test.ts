import { describe, expect, it } from 'vitest';

import {
  auditCheckFor,
  EventError,
  eventClosedDeliveries,
  eventCreatedDeliveries,
  eventSectionAddedDeliveries,
  outingDeliveries,
  memberDelivery,
  movementDelivery,
  parseRequest,
  stamp,
} from '../src/events';
import type { Doc } from '../src/firestore_value';

const doc = (id: string, data: Record<string, unknown>): Doc => ({
  id,
  data,
  updateTime: '2026-11-27T10:00:00.000000Z',
});

const group = doc('g1', {
  name: 'Viernes',
  ownerUid: 'ana',
  admins: ['ana'],
  members: ['ana', 'beto', 'caro'],
  pendingMembers: ['dani'],
});
const ana = doc('ana', { displayName: 'Ana Ruiz', nickname: 'anita' });
const beto = doc('beto', { displayName: ' ', nickname: 'beto' });

const movement = (data: Record<string, unknown>) =>
  doc('m1', {
    type: 'payment',
    debtorUid: 'ana',
    creditorUid: 'beto',
    participants: ['ana', 'beto'],
    amount: 48500,
    concept: '',
    createdBy: 'ana',
    status: 'active',
    ...data,
  });

function errorStatus(action: () => unknown): number | undefined {
  try {
    action();
  } catch (error) {
    if (error instanceof EventError) return error.status;
    throw error;
  }
  return undefined;
}

describe('parseRequest', () => {
  it('accepts a movement request and drops repeated ids', () => {
    expect(
      parseRequest({ type: 'movement.created', groupId: 'g1', movementIds: ['a', 'a', 'b'] }),
    ).toEqual({ type: 'movement.created', groupId: 'g1', movementIds: ['a', 'b'] });
  });

  it('rejects unknown types, bad ids and missing fields', () => {
    expect(errorStatus(() => parseRequest(null))).toBe(400);
    expect(errorStatus(() => parseRequest({ type: 'x', groupId: 'g1' }))).toBe(400);
    expect(errorStatus(() => parseRequest({ type: 'member.left', groupId: 'a/b' }))).toBe(400);
    expect(
      errorStatus(() => parseRequest({ type: 'movement.created', groupId: 'g1', movementIds: [] })),
    ).toBe(400);
    expect(
      errorStatus(() =>
        parseRequest({ type: 'movement.created', groupId: 'g1', movementIds: Array(11).fill('m') }),
      ),
    ).toBe(400);
    expect(errorStatus(() => parseRequest({ type: 'member.removed', groupId: 'g1' }))).toBe(400);
  });

  it('accepts member requests', () => {
    expect(parseRequest({ type: 'member.left', groupId: 'g1' })).toEqual({
      type: 'member.left',
      groupId: 'g1',
    });
    expect(parseRequest({ type: 'member.approved', groupId: 'g1', memberUid: 'dani' })).toEqual({
      type: 'member.approved',
      groupId: 'g1',
      memberUid: 'dani',
    });
  });
});

describe('movementDelivery', () => {
  it('sends a new movement to the other party', () => {
    const delivery = movementDelivery('movement.created', {
      caller: 'ana',
      group,
      actor: ana,
      movement: movement({}),
    });
    expect(delivery.key).toBe('mc_g1_m1');
    expect(delivery.recipients).toEqual(['beto']);
    expect(delivery.data).toMatchObject({
      type: 'movement.created',
      groupId: 'g1',
      groupName: 'Viernes',
      actorUid: 'ana',
      actorName: 'Ana Ruiz',
      movementId: 'm1',
      movementType: 'payment',
      debtorUid: 'ana',
      creditorUid: 'beto',
      amount: '48500',
    });
  });

  it('only lets the author announce a new movement', () => {
    expect(
      errorStatus(() =>
        movementDelivery('movement.created', {
          caller: 'beto',
          group,
          actor: beto,
          movement: movement({}),
        }),
      ),
    ).toBe(403);
    expect(
      errorStatus(() =>
        movementDelivery('movement.created', {
          caller: 'caro',
          group,
          actor: null,
          movement: movement({}),
        }),
      ),
    ).toBe(403);
  });

  it('sends a rejection to the author with its reason', () => {
    const delivery = movementDelivery('movement.rejected', {
      caller: 'beto',
      group,
      actor: beto,
      movement: movement({ status: 'rejected', rejectedBy: 'beto', rejectReason: 'not_received' }),
    });
    expect(delivery.key).toBe('mr_g1_m1');
    expect(delivery.recipients).toEqual(['ana']);
    expect(delivery.data.rejectReason).toBe('not_received');
    expect(delivery.data.actorName).toBe('beto');
  });

  it('needs the movement to really be rejected or deleted', () => {
    expect(
      errorStatus(() =>
        movementDelivery('movement.rejected', { caller: 'beto', group, actor: beto, movement: movement({}) }),
      ),
    ).toBe(409);
    expect(
      errorStatus(() =>
        movementDelivery('movement.deleted', { caller: 'ana', group, actor: ana, movement: movement({}) }),
      ),
    ).toBe(409);
  });

  it('sends a deletion to the other party', () => {
    const delivery = movementDelivery('movement.deleted', {
      caller: 'ana',
      group,
      actor: ana,
      movement: movement({ status: 'deleted' }),
    });
    expect(delivery.key).toBe('md_g1_m1');
    expect(delivery.recipients).toEqual(['beto']);
  });
});

describe('memberDelivery', () => {
  const joinedAt = '2026-11-27T10:15:00.123456Z';

  it('announces who joined to the other members', () => {
    const delivery = memberDelivery(
      { type: 'member.joined', groupId: 'g1' },
      {
        caller: 'caro',
        group,
        actor: doc('caro', { displayName: 'Caro' }),
        member: doc('caro', { status: 'active', joinedAt }),
        target: null,
        audited: false,
      },
    );
    expect(delivery.key).toBe(`mj_g1_caro_${stamp(joinedAt)}`);
    expect(delivery.recipients).toEqual(['ana', 'beto']);
    expect(delivery.data.memberName).toBe('Caro');
  });

  it('sends a request to join to the admins', () => {
    const delivery = memberDelivery(
      { type: 'member.requested', groupId: 'g1' },
      {
        caller: 'dani',
        group,
        actor: null,
        member: doc('dani', { status: 'pending', joinedAt }),
        target: null,
        audited: false,
      },
    );
    expect(delivery.recipients).toEqual(['ana']);
  });

  it('announces a leave only when the audit log says it was a leave', () => {
    const context = {
      caller: 'dani',
      group,
      actor: null,
      member: doc('dani', { status: 'left', leftAt: joinedAt }),
      target: null,
    };
    expect(
      errorStatus(() => memberDelivery({ type: 'member.left', groupId: 'g1' }, { ...context, audited: false })),
    ).toBe(409);
    const delivery = memberDelivery(
      { type: 'member.left', groupId: 'g1' },
      { ...context, audited: true },
    );
    expect(delivery.recipients).toEqual(['ana', 'beto', 'caro']);
    expect(auditCheckFor({ type: 'member.left', groupId: 'g1' }, 'dani', context.member)).toEqual({
      entityId: 'dani',
      action: 'leave',
      timestamp: joinedAt,
    });
  });

  it('shares the key of a direct join with an approval', () => {
    const approved = memberDelivery(
      { type: 'member.approved', groupId: 'g1', memberUid: 'caro' },
      {
        caller: 'ana',
        group,
        actor: ana,
        member: doc('caro', { status: 'active', joinedAt }),
        target: doc('caro', { displayName: 'Caro' }),
        audited: false,
      },
    );
    expect(approved.key).toBe(`mj_g1_caro_${stamp(joinedAt)}`);
    expect(approved.recipients).toEqual(['beto', 'caro']);
    expect(approved.data).toMatchObject({ type: 'member.approved', memberUid: 'caro', memberName: 'Caro' });
  });

  it('only lets admins announce approvals and removals', () => {
    expect(
      errorStatus(() =>
        memberDelivery(
          { type: 'member.approved', groupId: 'g1', memberUid: 'caro' },
          {
            caller: 'beto',
            group,
            actor: beto,
            member: doc('caro', { status: 'active', joinedAt }),
            target: null,
            audited: false,
          },
        ),
      ),
    ).toBe(403);
  });

  it('sends a removal to the removed member and the rest of the group', () => {
    const removedGroup = doc('g1', { ...group.data, members: ['ana', 'beto'] });
    const member = doc('caro', { status: 'removed', removedBy: 'ana', removedAt: joinedAt });
    const delivery = memberDelivery(
      { type: 'member.removed', groupId: 'g1', memberUid: 'caro' },
      { caller: 'ana', group: removedGroup, actor: ana, member, target: null, audited: true },
    );
    expect(delivery.key).toBe(`mx_g1_caro_${stamp(joinedAt)}`);
    expect(delivery.recipients).toEqual(['beto', 'caro']);
    expect(
      errorStatus(() =>
        memberDelivery(
          { type: 'member.removed', groupId: 'g1', memberUid: 'caro' },
          { caller: 'ana', group: removedGroup, actor: ana, member, target: null, audited: false },
        ),
      ),
    ).toBe(409);
  });
});

describe('outing.created', () => {
  const outing = (data: Record<string, unknown> = {}) =>
    doc('e1', {
      name: 'Asado donde Feli',
      createdBy: 'ana',
      payers: [{ uid: 'ana', amount: 90000 }],
      participants: [
        { uid: 'ana', share: 30000, fixed: false },
        { uid: 'beto', share: 30000, fixed: false },
        { uid: 'caro', share: 30000, fixed: true, note: 'sin carne' },
      ],
      deleted: false,
      ...data,
    });

  it('parses the request', () => {
    expect(parseRequest({ type: 'outing.created', groupId: 'g1', outingId: 'e1' })).toEqual({
      type: 'outing.created',
      groupId: 'g1',
      outingId: 'e1',
    });
    expect(
      errorStatus(() => parseRequest({ type: 'outing.created', groupId: 'g1' })),
    ).toBe(400);
  });

  it('tells each person in it their own share, once', () => {
    const deliveries = outingDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      outing: outing(),
    });
    expect(deliveries.map((d) => d.recipients)).toEqual([['beto'], ['caro']]);
    expect(deliveries[0]).toMatchObject({
      key: 'oc_g1_e1_beto',
      data: {
        type: 'outing.created',
        groupId: 'g1',
        groupName: 'Viernes',
        actorUid: 'ana',
        actorName: 'Ana Ruiz',
        outingId: 'e1',
        outingName: 'Asado donde Feli',
        share: '30000',
        paid: '0',
      },
    });
  });

  it('tells a payer who did not take part what they paid', () => {
    const deliveries = outingDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      outing: outing({
        payers: [
          { uid: 'ana', amount: 50000 },
          { uid: 'caro', amount: 40000 },
        ],
        participants: [
          { uid: 'ana', share: 45000 },
          { uid: 'beto', share: 45000 },
        ],
      }),
    });
    const caro = deliveries.find((d) => d.recipients[0] === 'caro');
    expect(caro?.data).toMatchObject({ share: '0', paid: '40000' });
  });

  it('skips people who are no longer in the group', () => {
    const deliveries = outingDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      outing: outing({
        participants: [
          { uid: 'ana', share: 45000 },
          { uid: 'zoe', share: 45000 },
        ],
      }),
    });
    expect(deliveries).toEqual([]);
  });

  it('only its author sends it, and not once deleted', () => {
    expect(
      errorStatus(() =>
        outingDeliveries({ caller: 'beto', group, actor: beto, outing: outing() }),
      ),
    ).toBe(403);
    expect(
      errorStatus(() =>
        outingDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          outing: outing({ deleted: true }),
        }),
      ),
    ).toBe(409);
  });
});

describe('event.closed', () => {
  const event = (data: Record<string, unknown> = {}) =>
    doc('ev1', {
      name: 'Viaje a Villa de Leyva',
      createdBy: 'ana',
      closedBy: 'ana',
      status: 'closed',
      deleted: false,
      settlementVersion: 1,
      participantUids: ['ana', 'beto', 'caro', 'zoe'],
      settlement: [
        { from: 'beto', to: 'ana', amount: 220000, movementId: 'm1' },
        { from: 'caro', to: 'ana', amount: 155000, movementId: 'm2' },
      ],
      ...data,
    });

  it('parses the request', () => {
    expect(parseRequest({ type: 'event.closed', groupId: 'g1', eventId: 'ev1' })).toEqual({
      type: 'event.closed',
      groupId: 'g1',
      eventId: 'ev1',
    });
    expect(errorStatus(() => parseRequest({ type: 'event.closed', groupId: 'g1' }))).toBe(400);
    expect(
      errorStatus(() => parseRequest({ type: 'event.closed', groupId: 'g1', eventId: 'a/b' })),
    ).toBe(400);
  });

  it('tells each person what they owe or are owed, once per version', () => {
    const deliveries = eventClosedDeliveries({ caller: 'ana', group, actor: ana, event: event() });
    // Zoe left the group; Ana closed it.
    expect(deliveries.map((d) => d.recipients)).toEqual([['beto'], ['caro']]);
    expect(deliveries[0]).toEqual({
      key: 'ev_g1_ev1_1_beto',
      recipients: ['beto'],
      data: {
        type: 'event.closed',
        groupId: 'g1',
        groupName: 'Viernes',
        actorUid: 'ana',
        actorName: 'Ana Ruiz',
        eventId: 'ev1',
        eventName: 'Viaje a Villa de Leyva',
        version: '1',
        owe: '220000',
        owed: '0',
      },
    });
    expect(deliveries[1]?.data).toMatchObject({ owe: '155000', owed: '0' });
  });

  it('tells a person who is owed what they are owed, and closing again is a new key', () => {
    const settlement = [
      { from: 'beto', to: 'caro', amount: 40000, movementId: 'm1' },
      { from: 'caro', to: 'ana', amount: 10000, movementId: 'm2' },
    ];
    const deliveries = eventClosedDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      event: event({ settlement, settlementVersion: 2 }),
    });
    const caro = deliveries.find((d) => d.recipients[0] === 'caro');
    expect(caro?.key).toBe('ev_g1_ev1_2_caro');
    expect(caro?.data).toMatchObject({ owe: '10000', owed: '40000', version: '2' });
  });

  it('a person with nothing in the settlement gets zeroes', () => {
    const deliveries = eventClosedDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      event: event({ settlement: [] }),
    });
    expect(deliveries[0]?.data).toMatchObject({ owe: '0', owed: '0' });
  });

  it('only its author closes it, and it must be closed and not deleted', () => {
    expect(
      errorStatus(() =>
        eventClosedDeliveries({ caller: 'beto', group, actor: beto, event: event() }),
      ),
    ).toBe(403);
    expect(
      errorStatus(() =>
        eventClosedDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          event: event({ closedBy: 'beto' }),
        }),
      ),
    ).toBe(403);
    expect(
      errorStatus(() =>
        eventClosedDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          event: event({ status: 'open' }),
        }),
      ),
    ).toBe(409);
    expect(
      errorStatus(() =>
        eventClosedDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          event: event({ deleted: true }),
        }),
      ),
    ).toBe(409);
    expect(
      errorStatus(() =>
        eventClosedDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          event: event({ settlementVersion: 0 }),
        }),
      ),
    ).toBe(409);
  });
});

describe('event.created', () => {
  const event = (data: Record<string, unknown> = {}) =>
    doc('ev1', {
      name: 'Viaje a Villa de Leyva',
      createdBy: 'ana',
      status: 'open',
      deleted: false,
      // Zoe left the group.
      participantUids: ['ana', 'beto', 'caro', 'zoe'],
      ...data,
    });

  it('parses the request', () => {
    expect(parseRequest({ type: 'event.created', groupId: 'g1', eventId: 'ev1' })).toEqual({
      type: 'event.created',
      groupId: 'g1',
      eventId: 'ev1',
    });
    expect(errorStatus(() => parseRequest({ type: 'event.created', groupId: 'g1' }))).toBe(400);
    expect(
      errorStatus(() => parseRequest({ type: 'event.created', groupId: 'g1', eventId: 'a/b' })),
    ).toBe(400);
  });

  it('tells each participant but the author and who left the group', () => {
    const deliveries = eventCreatedDeliveries({
      caller: 'ana',
      group,
      actor: ana,
      event: event(),
    });
    expect(deliveries.map((d) => d.recipients)).toEqual([['beto'], ['caro']]);
    expect(deliveries[0]).toEqual({
      key: 'evc_g1_ev1_beto',
      recipients: ['beto'],
      data: {
        type: 'event.created',
        groupId: 'g1',
        groupName: 'Viernes',
        actorUid: 'ana',
        actorName: 'Ana Ruiz',
        eventId: 'ev1',
        eventName: 'Viaje a Villa de Leyva',
      },
    });
  });

  it('only its author announces it, and not once deleted', () => {
    expect(
      errorStatus(() =>
        eventCreatedDeliveries({ caller: 'beto', group, actor: beto, event: event() }),
      ),
    ).toBe(403);
    expect(
      errorStatus(() =>
        eventCreatedDeliveries({
          caller: 'ana',
          group,
          actor: ana,
          event: event({ deleted: true }),
        }),
      ),
    ).toBe(409);
  });
});

describe('event.section_added', () => {
  const event = (data: Record<string, unknown> = {}) =>
    doc('ev1', {
      name: 'Viaje a Villa de Leyva',
      createdBy: 'ana',
      status: 'open',
      deleted: false,
      participantUids: ['ana', 'beto', 'caro'],
      ...data,
    });
  const section = (data: Record<string, unknown> = {}) =>
    doc('s1', {
      name: 'Hospedaje',
      createdBy: 'beto',
      deleted: false,
      payers: [{ uid: 'beto', amount: 300000 }],
      participants: [
        { uid: 'ana', share: 100000, fixed: false },
        { uid: 'beto', share: 100000, fixed: false },
        { uid: 'zoe', share: 50000, fixed: false },
        { uid: 'contact:c1', share: 25000, fixed: false, name: 'Tía Rosa' },
        { uid: 'guest9', share: 25000, fixed: false, name: 'Invitado' },
      ],
      ...data,
    });
  const run = (ctx: { caller?: string; event?: Doc; section?: Doc } = {}) =>
    eventSectionAddedDeliveries({
      caller: ctx.caller ?? 'beto',
      group,
      actor: beto,
      event: ctx.event ?? event(),
      section: ctx.section ?? section(),
    });

  it('parses the request', () => {
    expect(
      parseRequest({ type: 'event.section_added', groupId: 'g1', eventId: 'ev1', sectionId: 's1' }),
    ).toEqual({ type: 'event.section_added', groupId: 'g1', eventId: 'ev1', sectionId: 's1' });
    expect(
      errorStatus(() =>
        parseRequest({ type: 'event.section_added', groupId: 'g1', eventId: 'ev1' }),
      ),
    ).toBe(400);
    expect(
      errorStatus(() =>
        parseRequest({
          type: 'event.section_added',
          groupId: 'g1',
          eventId: 'ev1',
          sectionId: 'a/b',
        }),
      ),
    ).toBe(400);
    expect(
      errorStatus(() =>
        parseRequest({ type: 'event.section_added', groupId: 'g1', sectionId: 's1' }),
      ),
    ).toBe(400);
  });

  it('tells the people in the section with their share, not the author, ex-members or guests', () => {
    const deliveries = run();
    // Zoe left the group; the guests have no account; Beto added it.
    expect(deliveries.map((d) => d.recipients)).toEqual([['ana']]);
    expect(deliveries[0]).toEqual({
      key: 'evs_g1_ev1_s1_ana',
      recipients: ['ana'],
      data: {
        type: 'event.section_added',
        groupId: 'g1',
        groupName: 'Viernes',
        actorUid: 'beto',
        actorName: 'beto',
        eventId: 'ev1',
        eventName: 'Viaje a Villa de Leyva',
        sectionId: 's1',
        sectionName: 'Hospedaje',
        share: '100000',
        paid: '0',
      },
    });
  });

  it('a payer who does not take part gets share 0 and what they paid', () => {
    const deliveries = run({
      caller: 'ana',
      section: section({
        createdBy: 'ana',
        payers: [
          { uid: 'caro', amount: 200000 },
          { uid: 'caro', amount: 100000 },
        ],
        participants: [
          { uid: 'ana', share: 150000, fixed: false },
          { uid: 'beto', share: 150000, fixed: false },
        ],
      }),
    });
    expect(deliveries.map((d) => d.recipients)).toEqual([['caro'], ['beto']]);
    expect(deliveries[0]?.data).toMatchObject({ share: '0', paid: '300000' });
    expect(deliveries[1]?.data).toMatchObject({ share: '150000', paid: '0' });
  });

  it('only its author announces it', () => {
    expect(errorStatus(() => run({ caller: 'ana' }))).toBe(403);
  });

  it('is not announced when the section or the event is deleted, or the event is closed', () => {
    expect(errorStatus(() => run({ section: section({ deleted: true }) }))).toBe(409);
    expect(errorStatus(() => run({ event: event({ deleted: true }) }))).toBe(409);
    expect(errorStatus(() => run({ event: event({ status: 'closed' }) }))).toBe(409);
  });
});
