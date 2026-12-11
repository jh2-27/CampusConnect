const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { before, test } = require('node:test');

const project = process.env.GCLOUD_PROJECT || 'demo-campusconnect';
const host = process.env.FIRESTORE_EMULATOR_HOST;
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
if (!host || !authHost) throw new Error('Run with the Firestore and Auth emulators.');

const db = 'projects/' + project + '/databases/(default)/documents';
const base = 'http://' + host + '/v1/' + db;

function value(data) {
  if (data === null) return { nullValue: null };
  if (data instanceof Date) return { timestampValue: data.toISOString() };
  if (Array.isArray(data)) return { arrayValue: { values: data.map(value) } };
  if (typeof data === 'object') return { mapValue: { fields: fields(data) } };
  if (typeof data === 'boolean') return { booleanValue: data };
  if (typeof data === 'number') return { integerValue: String(data) };
  return { stringValue: data };
}

const fields = (data) => Object.fromEntries(Object.entries(data).map(([key, val]) => [key, value(val)]));

function write(path, data, serverTime = [], mask) {
  return {
    update: { name: db + '/' + path, fields: fields(data) },
    ...(serverTime.length && {
      updateTransforms: serverTime.map((fieldPath) => ({ fieldPath, setToServerValue: 'REQUEST_TIME' })),
    }),
    ...(mask && { updateMask: { fieldPaths: mask } }),
  };
}

const remove = (path) => ({ delete: db + '/' + path });

async function run(token, suffix, body, expected = 200) {
  const response = await fetch(base + suffix, {
    method: body ? 'POST' : 'GET',
    headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' },
    body: body && JSON.stringify(body),
  });
  const result = await response.json();
  assert.equal(response.status, expected, JSON.stringify(result));
  return result;
}

const commit = (token, writes, expected) => run(token, ':commit', { writes }, expected);

function query(token, collectionId, fieldPath, id, orderBy) {
  return run(token, ':runQuery', {
    structuredQuery: {
      from: [{ collectionId }],
      where: { fieldFilter: { field: { fieldPath }, op: 'EQUAL', value: value(id) } },
      ...(orderBy && { orderBy: [{ field: { fieldPath: orderBy }, direction: 'DESCENDING' }] }),
      limit: 20,
    },
  });
}

before(() => {
  for (let i = 0; i < 2; i++) {
    execFileSync('python', ['tools/import_programs.py', '--project', project], { stdio: 'inherit' });
  }
});

async function register(name) {
  const email = name + '-' + Date.now() + '@example.test';
  const response = await fetch('http://' + authHost + '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-key', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password: 'test-password', returnSecureToken: true }),
  });
  const { localId: uid, idToken: token } = await response.json();
  assert.ok(uid, 'Auth emulator must create a user');
  return { uid, token, email };
}

async function student(name) {
  const { uid, token, email } = await register(name);
  const account = { userId: uid, email, username: name, displayName: name, photoUrl: null };
  await commit(token, [
    write('users/' + uid, account),
    write('student_profiles/' + uid, {
      username: name, usernameKey: name, displayName: name, photoUrl: null,
    }),
    write('usernames/' + name, { userId: uid }),
  ]);
  return { uid, token };
}

test('social records enforce ownership and permit the full event workflow', async () => {
  const [host, guest, other] = await Promise.all(['organizer', 'attendee', 'outsider'].map(student));
  const pair = [host.uid, guest.uid].sort().join('~');
  const requestPath = 'friend_requests/' + pair;
  const friendshipPath = 'friendships/' + pair;
  await run(guest.token, '/users/' + host.uid, undefined, 403);
  await run(guest.token, '/usernames/organizer');
  await run(host.token, '/' + friendshipPath, undefined, 404);
  await commit(host.token, [write(requestPath, {
    requestId: pair, senderId: host.uid, receiverId: guest.uid, status: 'pending',
  }, ['createdAt'])]);
  await query(guest.token, 'friend_requests', 'receiverId', guest.uid);
  await run(other.token, '/' + requestPath, undefined, 403);
  const readRequest = write(requestPath, {}, ['readAt'], []);
  await commit(host.token, [readRequest], 403);
  await commit(other.token, [readRequest], 403);
  await commit(guest.token, [readRequest]);
  const acceptance = write(requestPath, { status: 'accepted' }, [], ['status']);
  await commit(host.token, [acceptance], 403);
  await commit(guest.token, [
    acceptance,
    write(friendshipPath, { friendshipId: pair, requestId: pair, userIds: [host.uid, guest.uid] }, ['createdAt']),
  ]);

  const socialsPath = 'student_socials/' + host.uid;
  await commit(host.token, [
    write('users/' + host.uid, { socials: { github: 'organizer-dev' }, bio: 'Campus sports' }, [], ['socials', 'bio']),
    write(socialsPath, { handles: { github: 'organizer-dev' }, bio: 'Campus sports' }),
  ]);
  await run(guest.token, '/' + socialsPath);
  await run(other.token, '/' + socialsPath, undefined, 403);
  await commit(guest.token, [write(socialsPath, { handles: { github: 'edited' } })], 403);

  const inboxStatePath = 'notification_state/' + guest.uid;
  await commit(guest.token, [write(inboxStatePath, {}, ['clearedAt'])]);
  await run(guest.token, '/' + inboxStatePath);
  await run(other.token, '/' + inboxStatePath, undefined, 403);
  await commit(other.token, [write(inboxStatePath, {}, ['clearedAt'])], 403);

  const eventId = 'rules-' + Date.now();
  const eventPath = 'events/' + eventId;
  const start = new Date(Date.now() + 60 * 60 * 1000);
  await commit(host.token, [write(eventPath, {
    eventId, title: 'Badminton', description: 'Bring a racket', organizerId: host.uid,
    status: 'open', startAt: start, participantIds: [], maxParticipants: 3, eventDuration: 60,
  })]);
  const invitePath = 'event_invites/' + eventId + '~' + guest.uid;
  await run(host.token, '/' + invitePath, undefined, 404);
  await commit(host.token, [write(invitePath, {
    eventId, eventTitle: 'Badminton', organizerId: host.uid, recipientId: guest.uid,
    friendshipId: pair, status: 'pending', readAt: null,
  }, ['createdAt'])]);
  await query(host.token, 'event_invites', 'organizerId', host.uid);
  await query(guest.token, 'event_invites', 'recipientId', guest.uid, 'createdAt');
  await run(other.token, '/' + invitePath, undefined, 403);
  const acceptInvite = write(invitePath, { status: 'accepted' }, [], ['status']);
  await commit(guest.token, [acceptInvite], 403);
  const schedule = 'event_schedules/' + guest.uid;
  const member = 'event_participants/' + eventId + '_' + guest.uid;
  await commit(guest.token, [
    acceptInvite,
    write(eventPath, { participantIds: [guest.uid] }, [], ['participantIds']),
    write(schedule, { eventIds: [eventId], updatedEventId: eventId }),
    write(member, { eventId, userId: guest.uid }),
  ]);
  await run(host.token, '/' + schedule, undefined, 403);
  await commit(guest.token, [write(invitePath, {}, ['readAt'], [])]);

  const revisedStart = new Date(start.getTime() + 60 * 60 * 1000);
  const noticePath = 'event_notices/' + eventId + '~1~' + guest.uid;
  const notice = write(noticePath, {
    eventId, eventTitle: 'Badminton', organizerId: host.uid, recipientId: guest.uid,
    revision: 1, descriptionChanged: true, previousStart: start, newStart: revisedStart, readAt: null,
  }, ['createdAt']);
  await commit(host.token, [notice], 403);
  await commit(host.token, [
    write(eventPath, { startAt: revisedStart, description: 'Rackets supplied', revision: 1 }, [],
      ['startAt', 'description', 'revision']),
    notice,
  ]);
  await query(guest.token, 'event_notices', 'recipientId', guest.uid, 'createdAt');
  await run(other.token, '/' + noticePath, undefined, 403);

  const manyAttendees = [guest.uid, ...Array.from({ length: 24 }, (_, i) => 'member-' + i)];
  await commit('owner', [
    write(eventPath, { participantIds: manyAttendees, maxParticipants: 30 }, [],
      ['participantIds', 'maxParticipants']),
  ]);
  await commit(host.token, [
    write(eventPath, { description: 'Meet at the entrance', revision: 2 }, [], ['description', 'revision']),
    ...manyAttendees.map((recipientId) => write('event_notices/' + eventId + '~2~' + recipientId, {
      eventId, eventTitle: 'Badminton', organizerId: host.uid, recipientId,
      revision: 2, descriptionChanged: true, previousStart: null, newStart: null, readAt: null,
    }, ['createdAt'])),
  ]);
  await commit('owner', [
    write(eventPath, { participantIds: [guest.uid] }, [], ['participantIds']),
  ]);

  const optIn = 'meetup_connections/' + eventId + '/students/' + guest.uid;
  await commit(guest.token, [write(optIn, { visible: true })], 403);
  await commit('owner', [
    write(eventPath, { startAt: new Date(Date.now() - 2 * 60 * 60 * 1000) }, [], ['startAt']),
  ]);
  await commit(guest.token, [write(optIn, { visible: true })]);
  await run(host.token, '/' + optIn);
  await run(other.token, '/' + optIn, undefined, 403);
  await commit(guest.token, [remove(optIn)]);
  await commit(host.token, [
    remove(eventPath),
    remove(member),
    write(schedule, { eventIds: [], updatedEventId: eventId }),
  ]);
  await commit(guest.token, [remove(friendshipPath)]);
  await run(guest.token, '/' + socialsPath, undefined, 403);
});

test('signed-in onboarding students can read the imported catalog before creating a profile', async () => {
  const { token } = await register('programs');
  const options = await run(token, ':runQuery', {
    structuredQuery: { from: [{ collectionId: 'programs' }] },
  });
  assert.equal(options.length, 116);
  assert.equal(new Set(options.map(row => row.document.fields.faculty.stringValue)).size, 8);
  await commit(token, [write('programs/new', { active: true, name: 'Invented' })], 403);
  await run(token, '/programs/computer-programming');
  const anonymous = await fetch(base + '/programs/computer-programming');
  assert.equal(anonymous.status, 403);
});
