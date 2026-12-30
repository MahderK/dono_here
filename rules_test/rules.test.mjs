import { readFileSync } from 'node:fs';
import { after, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'demo-donohere',
  firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
});
after(() => env.cleanup());

const db = (uid) => env.authenticatedContext(uid).firestore();

const user = (id, role = 'donor') => ({
  id, role, fullName: 'A', email: 'a@b.com', phoneNumber: '09',
  createdAt: '2026-01-01',
});
const profile = (id, userId, extra = {}) => ({
  id, userId, area: 'Bole', bloodType: 'oPositive', latitude: 9,
  longitude: 38.7, isAvailable: true, isVisible: true, ...extra,
});
const request = (id, requesterId, extra = {}) => ({
  id, requesterId, hospital: 'H', bloodTypeNeeded: 'oPositive',
  unitsNeeded: 1, latitude: 9, longitude: 38.7, urgency: 'low',
  status: 'open', createdAt: '2026-01-01', ...extra,
});
const response = (id, donorId) => ({
  id, donorId, requestId: 'r1', status: 'pending', createdAt: '2026-01-01',
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const admin = context.firestore();
    await setDoc(doc(admin, 'users/alice'), user('alice'));
    await setDoc(doc(admin, 'donorProfiles/p1'), profile('p1', 'alice'));
    await setDoc(doc(admin, 'donorProfiles/hidden'),
      profile('hidden', 'alice', { isVisible: false }));
    await setDoc(doc(admin, 'donorProfiles/busy'),
      profile('busy', 'alice', { isAvailable: false }));
    await setDoc(doc(admin, 'bloodRequests/r1'), request('r1', 'alice'));
  });
});

test('signed-out reads are denied', async () => {
  const anon = env.unauthenticatedContext().firestore();
  for (const path of ['users/alice', 'donorProfiles/p1', 'bloodRequests/r1']) {
    await assertFails(getDoc(doc(anon, path)));
  }
});

test('users: owner only, no admin role', async () => {
  await assertSucceeds(setDoc(doc(db('bob'), 'users/bob'), user('bob')));
  await assertFails(setDoc(doc(db('bob'), 'users/eve'), user('eve')));
  await assertFails(
    updateDoc(doc(db('alice'), 'users/alice'), { role: 'admin' }));
  await assertFails(
    updateDoc(doc(db('bob'), 'users/alice'), { fullName: 'X' }));
});

test('donor profiles: hidden and unavailable are private', async () => {
  await assertSucceeds(getDoc(doc(db('bob'), 'donorProfiles/p1')));
  await assertFails(getDoc(doc(db('bob'), 'donorProfiles/hidden')));
  await assertFails(getDoc(doc(db('bob'), 'donorProfiles/busy')));
  await assertSucceeds(getDoc(doc(db('alice'), 'donorProfiles/hidden')));
});

test('donor profiles: owner only and valid blood type', async () => {
  await assertSucceeds(
    setDoc(doc(db('bob'), 'donorProfiles/p2'), profile('p2', 'bob')));
  await assertFails(
    setDoc(doc(db('bob'), 'donorProfiles/p3'), profile('p3', 'alice')));
  await assertFails(setDoc(doc(db('bob'), 'donorProfiles/p4'),
    profile('p4', 'bob', { bloodType: 'zz' })));
  await assertFails(
    updateDoc(doc(db('bob'), 'donorProfiles/p1'), { area: 'CMC' }));
});

test('requests: owner only, valid urgency and status', async () => {
  await assertSucceeds(
    setDoc(doc(db('bob'), 'bloodRequests/r2'), request('r2', 'bob')));
  await assertFails(
    setDoc(doc(db('bob'), 'bloodRequests/r3'), request('r3', 'alice')));
  await assertFails(setDoc(doc(db('bob'), 'bloodRequests/r4'),
    request('r4', 'bob', { urgency: 'now' })));
  await assertFails(
    updateDoc(doc(db('alice'), 'bloodRequests/r1'), { status: 'done' }));
  await assertFails(
    updateDoc(doc(db('bob'), 'bloodRequests/r1'), { status: 'fulfilled' }));
  await assertSucceeds(
    updateDoc(doc(db('alice'), 'bloodRequests/r1'), { status: 'fulfilled' }));
});

test('responses: donor creates, strangers cannot change', async () => {
  await assertSucceeds(setDoc(
    doc(db('bob'), 'requestResponses/x'), response('x', 'bob')));
  await assertFails(setDoc(
    doc(db('eve'), 'requestResponses/y'), response('y', 'bob')));
  await assertFails(updateDoc(
    doc(db('eve'), 'requestResponses/x'), { status: 'accepted' }));
  await assertSucceeds(updateDoc(
    doc(db('alice'), 'requestResponses/x'), { status: 'accepted' }));
});

test('unknown paths are denied', async () => {
  await assertFails(setDoc(doc(db('alice'), 'secrets/s'), { a: 1 }));
});
