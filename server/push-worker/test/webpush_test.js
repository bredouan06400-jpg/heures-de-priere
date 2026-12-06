// Tests du serveur (Deno) : deno test test/
import { assert, assertEquals } from 'jsr:@std/assert@1';
import {
  b64urlDecode,
  b64urlEncode,
  concat,
  encryptPayload,
  publicKeyFromJwk,
  vapidAuthorization,
} from '../src/webpush.js';
import { isPushEndpoint, parseSubscribe, sendDue } from '../src/index.js';

const enc = new TextEncoder();

async function hkdf(salt, ikm, info, len) {
  const key = await crypto.subtle.importKey('raw', ikm, 'HKDF', false, ['deriveBits']);
  return new Uint8Array(
    await crypto.subtle.deriveBits({ name: 'HKDF', hash: 'SHA-256', salt, info }, key, len * 8),
  );
}

/** Déchiffrement côté navigateur (RFC 8291), écrit indépendamment. */
async function decrypt(body, uaKeys, authSecret) {
  const salt = body.slice(0, 16);
  const idlen = body[20];
  const asPublic = body.slice(21, 21 + idlen);
  const cipher = body.slice(21 + idlen);
  const uaPublic = new Uint8Array(await crypto.subtle.exportKey('raw', uaKeys.publicKey));
  const asKey = await crypto.subtle.importKey(
    'raw', asPublic, { name: 'ECDH', namedCurve: 'P-256' }, false, [],
  );
  const ecdh = new Uint8Array(
    await crypto.subtle.deriveBits({ name: 'ECDH', public: asKey }, uaKeys.privateKey, 256),
  );
  const ikm = await hkdf(
    authSecret, ecdh, concat(enc.encode('WebPush: info\0'), uaPublic, asPublic), 32,
  );
  const cek = await hkdf(salt, ikm, enc.encode('Content-Encoding: aes128gcm\0'), 16);
  const nonce = await hkdf(salt, ikm, enc.encode('Content-Encoding: nonce\0'), 12);
  const key = await crypto.subtle.importKey('raw', cek, 'AES-GCM', false, ['decrypt']);
  const plain = new Uint8Array(
    await crypto.subtle.decrypt({ name: 'AES-GCM', iv: nonce }, key, cipher),
  );
  assertEquals(plain[plain.length - 1], 2, 'délimiteur du dernier enregistrement');
  return { text: new TextDecoder().decode(plain.slice(0, -1)), rs: new DataView(body.buffer, body.byteOffset).getUint32(16) };
}

Deno.test('chiffrement aes128gcm : le navigateur retrouve le message', async () => {
  const ua = await crypto.subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, true, [
    'deriveBits',
  ]);
  const authSecret = crypto.getRandomValues(new Uint8Array(16));
  const p256dh = b64urlEncode(await crypto.subtle.exportKey('raw', ua.publicKey));
  const message = JSON.stringify({ title: 'Dhuhr', body: 'C’est l’heure de la prière' });
  const body = await encryptPayload(enc.encode(message), p256dh, b64urlEncode(authSecret));
  const { text, rs } = await decrypt(body, ua, authSecret);
  assertEquals(text, message);
  assertEquals(rs, 4096);
  assertEquals(body[20], 65);
});

Deno.test('VAPID : jeton ES256 valide pour le service de push', async () => {
  const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, [
    'sign', 'verify',
  ]);
  const jwk = await crypto.subtle.exportKey('jwk', pair.privateKey);
  const now = Date.UTC(2026, 11, 6);
  const header = await vapidAuthorization(
    'https://web.push.apple.com/abc', jwk, 'https://exemple.org/', now,
  );
  const match = header.match(/^vapid t=([^,]+), k=(.+)$/);
  assert(match);
  const [h, c, s] = match[1].split('.');
  const claims = JSON.parse(new TextDecoder().decode(b64urlDecode(c)));
  assertEquals(claims.aud, 'https://web.push.apple.com');
  assertEquals(claims.sub, 'https://exemple.org/');
  assertEquals(claims.exp, now / 1000 + 12 * 3600);
  assertEquals(match[2], b64urlEncode(publicKeyFromJwk(jwk)));
  const ok = await crypto.subtle.verify(
    { name: 'ECDSA', hash: 'SHA-256' }, pair.publicKey, b64urlDecode(s), enc.encode(`${h}.${c}`),
  );
  assert(ok, 'signature vérifiée');
});

Deno.test('seuls les services de push des navigateurs sont acceptés', () => {
  assert(isPushEndpoint('https://web.push.apple.com/QAbc'));
  assert(isPushEndpoint('https://fcm.googleapis.com/fcm/send/x'));
  assert(isPushEndpoint('https://updates.push.services.mozilla.com/wpush/v2/x'));
  assert(isPushEndpoint('https://wns2-par02p.notify.windows.com/w/?token=x'));
  assert(!isPushEndpoint('http://web.push.apple.com/x'));
  assert(!isPushEndpoint('https://evil.example/web.push.apple.com'));
  assert(!isPushEndpoint('https://fcm.googleapis.com.evil.example/x'));
  assert(!isPushEndpoint('pas une url'));
});

Deno.test('abonnement : alertes filtrées, dédoublonnées et limitées', () => {
  const now = 1_000_000_000_000;
  const sub = { endpoint: 'https://web.push.apple.com/x', keys: { p256dh: 'BAbc_-', auth: 'xyz' } };
  const alerts = [
    { t: now + 60_000, title: 'Asr', body: 'b' },
    { t: now + 60_000, title: 'Asr', body: 'doublon' },
    { t: now - 3_600_000, title: 'passée', body: '' },
    { t: 'x', title: 'invalide', body: '' },
    { t: now + 120_000, title: 'Maghrib', body: 'x'.repeat(500) },
  ];
  const r = parseSubscribe({ subscription: sub, alerts }, now);
  assertEquals(r.alerts.map((a) => a.title), ['Asr', 'Maghrib']);
  assertEquals(r.alerts[1].body.length, 200);
  const many = Array.from({ length: 300 }, (_, i) => ({ t: now + i * 1000 + 1000, title: 'p', body: '' }));
  assertEquals(parseSubscribe({ subscription: sub, alerts: many }, now).alerts.length, 200);
  assertEquals(parseSubscribe({ subscription: { ...sub, endpoint: 'https://x.org/' }, alerts }, now), null);
  assertEquals(parseSubscribe({ subscription: { ...sub, keys: { p256dh: '<>', auth: 'a' } }, alerts }, now), null);
});

/** Base D1 factice : enregistre les requêtes, renvoie [rows] au SELECT. */
function fakeDb(rows) {
  const log = [];
  const stmt = (sql) => ({
    sql,
    args: [],
    bind(...args) { this.args = args; return this; },
    async all() { log.push({ sql, args: this.args }); return { results: rows }; },
  });
  return {
    log,
    prepare: (sql) => stmt(sql),
    async batch(list) { for (const s of list) log.push({ sql: s.sql, args: s.args }); },
  };
}

Deno.test('envoi : alertes dues envoyées, abonnement expiré supprimé', async () => {
  const now = 2_000_000_000_000;
  const rows = [
    { sub_id: 'A', t: now, title: 'Fajr', body: '', endpoint: 'e1', p256dh: 'p', auth: 'a' },
    { sub_id: 'B', t: now, title: 'Fajr', body: '', endpoint: 'e2', p256dh: 'p', auth: 'a' },
    { sub_id: 'B', t: now + 1, title: 'Rappel', body: '', endpoint: 'e2', p256dh: 'p', auth: 'a' },
  ];
  const db = fakeDb(rows);
  const sent = [];
  const result = await sendDue({ DB: db }, now, async (sub, msg) => {
    sent.push(`${sub.endpoint}:${msg.title}`);
    return sub.endpoint === 'e2' ? 410 : 201;
  });
  assertEquals(sent, ['e1:Fajr', 'e2:Fajr']);
  assertEquals(result, { sent: 1, expired: 1 });
  const select = db.log[0];
  assertEquals(select.args.slice(0, 2), [now + 30_000, now - 300_000]);
  assert(db.log.some((q) => q.sql.startsWith('DELETE FROM subscriptions WHERE id') && q.args[0] === 'B'));
  assert(db.log.some((q) => q.sql.includes('AND t = ?') && q.args[0] === 'A'));
});

Deno.test('chiffrement : vecteur de test officiel (RFC 8291, annexe A)', async () => {
  const asPublic = 'BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8';
  const pub = b64urlDecode(asPublic);
  const jwk = {
    kty: 'EC', crv: 'P-256',
    x: b64urlEncode(pub.slice(1, 33)), y: b64urlEncode(pub.slice(33)),
    d: 'yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw',
  };
  const serverKeys = {
    privateKey: await crypto.subtle.importKey('jwk', jwk, { name: 'ECDH', namedCurve: 'P-256' }, false, ['deriveBits']),
    publicKey: await crypto.subtle.importKey('raw', pub, { name: 'ECDH', namedCurve: 'P-256' }, true, []),
  };
  const body = await encryptPayload(
    enc.encode('When I grow up, I want to be a watermelon'),
    'BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4',
    'BTBZMqHH6r4Tts7J_aSIgg',
    { salt: b64urlDecode('DGv6ra1nlYgDCS1FRnbzlw'), serverKeys },
  );
  assertEquals(
    b64urlEncode(body),
    'DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN',
  );
});
