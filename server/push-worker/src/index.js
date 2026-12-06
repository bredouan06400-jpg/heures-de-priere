// Serveur de notifications « Heures de prière » (Cloudflare Worker).
//
// Respect de la vie privée : l'application calcule elle-même les heures de
// prière et n'envoie ici que la liste de ses prochaines alertes (heure,
// titre, texte). Aucune position, aucun compte, aucun cookie.
//
// Routes :
//   GET  /vapid-public-key  clé publique à donner à pushManager.subscribe
//   POST /subscribe         { subscription, alerts: [{ t, title, body }] }
//   POST /unsubscribe       { endpoint }
// Tâche planifiée (chaque minute) : envoie les alertes arrivées à échéance.

import { b64urlEncode, publicKeyFromJwk, sendPush } from './webpush.js';

export const MAX_ALERTS = 200;
const MAX_TEXT = 200;
/** Envoi un peu en avance : le cron ne tourne qu'une fois par minute. */
export const EARLY_MS = 30 * 1000;
/** Une alerte en retard de plus de 5 minutes n'a plus de sens. */
export const LATE_MS = 5 * 60 * 1000;
/** Limite d'envois par exécution (plafond de sous-requêtes Cloudflare). */
const MAX_SENDS_PER_RUN = 45;

/** Services de push des navigateurs acceptés (Apple, Google, Mozilla, Microsoft). */
const PUSH_HOSTS = [
  'web.push.apple.com',
  'fcm.googleapis.com',
  'updates.push.services.mozilla.com',
  'push.services.mozilla.com',
  'notify.windows.com',
  'push.apple.com',
];

export function isPushEndpoint(endpoint) {
  try {
    const url = new URL(endpoint);
    if (url.protocol !== 'https:') return false;
    return PUSH_HOSTS.some((h) => url.hostname === h || url.hostname.endsWith('.' + h));
  } catch {
    return false;
  }
}

function clip(text) {
  return String(text ?? '').slice(0, MAX_TEXT);
}

/** Vérifie et nettoie le corps de /subscribe ; renvoie null s'il est invalide. */
export function parseSubscribe(body, now = Date.now()) {
  const sub = body?.subscription;
  if (!sub || typeof sub.endpoint !== 'string' || !isPushEndpoint(sub.endpoint)) return null;
  const p256dh = sub.keys?.p256dh;
  const auth = sub.keys?.auth;
  const b64url = /^[A-Za-z0-9_-]+$/;
  if (typeof p256dh !== 'string' || !b64url.test(p256dh) || p256dh.length > 120) return null;
  if (typeof auth !== 'string' || !b64url.test(auth) || auth.length > 60) return null;
  if (!Array.isArray(body.alerts)) return null;
  const seen = new Set();
  const alerts = [];
  for (const a of body.alerts) {
    const t = Number(a?.t);
    if (!Number.isFinite(t) || t < now - LATE_MS || t > now + 15 * 86400 * 1000) continue;
    const title = clip(a.title);
    const key = `${t}|${title}`;
    if (!title || seen.has(key)) continue;
    seen.add(key);
    alerts.push({ t: Math.round(t), title, body: clip(a.body) });
    if (alerts.length >= MAX_ALERTS) break;
  }
  return { endpoint: sub.endpoint, p256dh, auth, alerts };
}

export async function subscriptionId(endpoint) {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(endpoint));
  return b64urlEncode(digest);
}

function cors(request, env) {
  const origin = request.headers.get('Origin') ?? '';
  const allowed = (env.ALLOWED_ORIGINS ?? '').split(',').map((s) => s.trim());
  const headers = {
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Access-Control-Max-Age': '86400',
    Vary: 'Origin',
  };
  if (allowed.includes(origin)) headers['Access-Control-Allow-Origin'] = origin;
  return headers;
}

function json(data, status, headers) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...headers, 'Content-Type': 'application/json' },
  });
}

async function readJson(request) {
  const text = await request.text();
  if (text.length > 100_000) throw new Error('trop grand');
  return JSON.parse(text);
}

/** Exécute des requêtes D1 par lots (limite de taille d'un lot). */
async function runBatches(db, statements, size = 50) {
  for (let i = 0; i < statements.length; i += size) {
    await db.batch(statements.slice(i, i + size));
  }
}

export async function handleSubscribe(body, env, now = Date.now()) {
  const parsed = parseSubscribe(body, now);
  if (!parsed) return { status: 400, data: { error: 'invalid' } };
  const id = await subscriptionId(parsed.endpoint);
  const db = env.DB;
  const statements = [
    db
      .prepare(
        `INSERT INTO subscriptions (id, endpoint, p256dh, auth, created, updated)
         VALUES (?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           p256dh = excluded.p256dh, auth = excluded.auth, updated = excluded.updated`,
      )
      .bind(id, parsed.endpoint, parsed.p256dh, parsed.auth, now, now),
    db.prepare('DELETE FROM alerts WHERE sub_id = ?').bind(id),
    ...parsed.alerts.map((a) =>
      db
        .prepare('INSERT INTO alerts (sub_id, t, title, body) VALUES (?, ?, ?, ?)')
        .bind(id, a.t, a.title, a.body),
    ),
  ];
  await runBatches(db, statements);
  return { status: 200, data: { ok: true, alerts: parsed.alerts.length } };
}

export async function handleUnsubscribe(body, env) {
  if (typeof body?.endpoint !== 'string') return { status: 400, data: { error: 'invalid' } };
  const id = await subscriptionId(body.endpoint);
  await env.DB.batch([
    env.DB.prepare('DELETE FROM alerts WHERE sub_id = ?').bind(id),
    env.DB.prepare('DELETE FROM subscriptions WHERE id = ?').bind(id),
  ]);
  return { status: 200, data: { ok: true } };
}

/** Envoie les alertes dues, puis fait le ménage. */
export async function sendDue(env, now = Date.now(), send = sendPush) {
  const db = env.DB;
  const { results } = await db
    .prepare(
      `SELECT a.sub_id, a.t, a.title, a.body, s.endpoint, s.p256dh, s.auth
       FROM alerts a JOIN subscriptions s ON s.id = a.sub_id
       WHERE a.t <= ? AND a.t > ?
       ORDER BY a.t LIMIT ?`,
    )
    .bind(now + EARLY_MS, now - LATE_MS, MAX_SENDS_PER_RUN)
    .all();

  const statements = [];
  const expired = new Set();
  let sent = 0;
  for (const row of results ?? []) {
    if (expired.has(row.sub_id)) continue;
    let status = 0;
    try {
      status = await send(
        { endpoint: row.endpoint, p256dh: row.p256dh, auth: row.auth },
        { title: row.title, body: row.body, t: row.t },
        env,
      );
    } catch (e) {
      console.error('push', e);
    }
    if (status === 404 || status === 410) {
      // Abonnement supprimé par le navigateur : on l'oublie.
      expired.add(row.sub_id);
      statements.push(db.prepare('DELETE FROM alerts WHERE sub_id = ?').bind(row.sub_id));
      statements.push(db.prepare('DELETE FROM subscriptions WHERE id = ?').bind(row.sub_id));
      continue;
    }
    if (status >= 200 && status < 300) sent++;
    // Envoyée (ou refusée) : on ne la renvoie pas à chaque minute.
    statements.push(
      db
        .prepare('DELETE FROM alerts WHERE sub_id = ? AND t = ? AND title = ?')
        .bind(row.sub_id, row.t, row.title),
    );
  }
  // Alertes trop anciennes, et abonnements sans nouvelles depuis 30 jours.
  statements.push(db.prepare('DELETE FROM alerts WHERE t <= ?').bind(now - LATE_MS));
  statements.push(
    db.prepare('DELETE FROM subscriptions WHERE updated < ?').bind(now - 30 * 86400 * 1000),
  );
  await runBatches(db, statements);
  return { sent, expired: expired.size };
}

export default {
  async fetch(request, env) {
    const headers = cors(request, env);
    if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers });
    const { pathname } = new URL(request.url);
    try {
      if (request.method === 'GET' && pathname === '/vapid-public-key') {
        const jwk = JSON.parse(env.VAPID_PRIVATE_JWK);
        return json({ key: b64urlEncode(publicKeyFromJwk(jwk)) }, 200, headers);
      }
      if (request.method === 'GET' && pathname === '/') {
        return json({ service: 'heures-de-priere-push', ok: true }, 200, headers);
      }
      if (request.method === 'POST' && pathname === '/subscribe') {
        const r = await handleSubscribe(await readJson(request), env);
        return json(r.data, r.status, headers);
      }
      if (request.method === 'POST' && pathname === '/unsubscribe') {
        const r = await handleUnsubscribe(await readJson(request), env);
        return json(r.data, r.status, headers);
      }
      return json({ error: 'not found' }, 404, headers);
    } catch (e) {
      console.error(e);
      return json({ error: 'bad request' }, 400, headers);
    }
  },

  async scheduled(_event, env, ctx) {
    ctx.waitUntil(sendDue(env));
  },
};
