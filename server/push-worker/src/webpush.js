// Web Push sans dépendance : signature VAPID (RFC 8292) et chiffrement du
// contenu « aes128gcm » (RFC 8291), avec l'API WebCrypto disponible dans
// Cloudflare Workers (et dans Deno pour les tests).

const encoder = new TextEncoder();

export function b64urlEncode(bytes) {
  const u8 = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes);
  let s = '';
  for (const b of u8) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function b64urlDecode(text) {
  const b64 = text.replace(/-/g, '+').replace(/_/g, '/');
  const padded = b64 + '='.repeat((4 - (b64.length % 4)) % 4);
  const s = atob(padded);
  const out = new Uint8Array(s.length);
  for (let i = 0; i < s.length; i++) out[i] = s.charCodeAt(i);
  return out;
}

export function concat(...parts) {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let offset = 0;
  for (const p of parts) {
    out.set(p, offset);
    offset += p.length;
  }
  return out;
}

/** Clé publique VAPID (65 octets, format « non compressé ») d'une clé JWK. */
export function publicKeyFromJwk(jwk) {
  return concat(new Uint8Array([4]), b64urlDecode(jwk.x), b64urlDecode(jwk.y));
}

/** En-tête Authorization VAPID pour le service de push de [endpoint]. */
export async function vapidAuthorization(endpoint, privateJwk, subject, now = Date.now()) {
  const header = { typ: 'JWT', alg: 'ES256' };
  const claims = {
    aud: new URL(endpoint).origin,
    exp: Math.floor(now / 1000) + 12 * 3600,
    sub: subject,
  };
  const unsigned =
    b64urlEncode(encoder.encode(JSON.stringify(header))) +
    '.' +
    b64urlEncode(encoder.encode(JSON.stringify(claims)));
  const key = await crypto.subtle.importKey(
    'jwk',
    { ...privateJwk, key_ops: ['sign'] },
    { name: 'ECDSA', namedCurve: 'P-256' },
    false,
    ['sign'],
  );
  // WebCrypto renvoie directement la signature brute r || s (64 octets),
  // le format attendu par JWT.
  const signature = await crypto.subtle.sign(
    { name: 'ECDSA', hash: 'SHA-256' },
    key,
    encoder.encode(unsigned),
  );
  const jwt = unsigned + '.' + b64urlEncode(signature);
  return `vapid t=${jwt}, k=${b64urlEncode(publicKeyFromJwk(privateJwk))}`;
}

async function hkdf(salt, ikm, info, length) {
  const key = await crypto.subtle.importKey('raw', ikm, 'HKDF', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits(
    { name: 'HKDF', hash: 'SHA-256', salt, info },
    key,
    length * 8,
  );
  return new Uint8Array(bits);
}

/**
 * Chiffre [plaintext] pour un abonnement (clés p256dh et auth du navigateur).
 * Résultat : en-tête (sel, taille d'enregistrement, clé publique éphémère)
 * suivi d'un unique enregistrement AES-128-GCM.
 * [options.salt] et [options.serverKeys] servent uniquement aux tests.
 */
export async function encryptPayload(plaintext, p256dh, auth, options = {}) {
  const uaPublic = b64urlDecode(p256dh);
  const authSecret = b64urlDecode(auth);
  const serverKeys =
    options.serverKeys ??
    (await crypto.subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, true, [
      'deriveBits',
    ]));
  const asPublic = new Uint8Array(await crypto.subtle.exportKey('raw', serverKeys.publicKey));
  const uaKey = await crypto.subtle.importKey(
    'raw',
    uaPublic,
    { name: 'ECDH', namedCurve: 'P-256' },
    false,
    [],
  );
  const ecdhSecret = new Uint8Array(
    await crypto.subtle.deriveBits({ name: 'ECDH', public: uaKey }, serverKeys.privateKey, 256),
  );
  const keyInfo = concat(encoder.encode('WebPush: info\0'), uaPublic, asPublic);
  const ikm = await hkdf(authSecret, ecdhSecret, keyInfo, 32);
  const salt = options.salt ?? crypto.getRandomValues(new Uint8Array(16));
  const cek = await hkdf(salt, ikm, encoder.encode('Content-Encoding: aes128gcm\0'), 16);
  const nonce = await hkdf(salt, ikm, encoder.encode('Content-Encoding: nonce\0'), 12);

  // Un seul enregistrement : contenu suivi du délimiteur 0x02 (dernier).
  const record = concat(plaintext, new Uint8Array([2]));
  const aesKey = await crypto.subtle.importKey('raw', cek, 'AES-GCM', false, ['encrypt']);
  const cipher = new Uint8Array(
    await crypto.subtle.encrypt({ name: 'AES-GCM', iv: nonce }, aesKey, record),
  );

  const header = new Uint8Array(16 + 4 + 1 + asPublic.length);
  header.set(salt, 0);
  new DataView(header.buffer).setUint32(16, 4096);
  header[20] = asPublic.length;
  header.set(asPublic, 21);
  return concat(header, cipher);
}

/**
 * Envoie une notification. Renvoie le code HTTP du service de push
 * (201 = acceptée ; 404 ou 410 = abonnement expiré, à supprimer).
 */
export async function sendPush(subscription, message, env, fetchImpl = fetch) {
  const jwk = JSON.parse(env.VAPID_PRIVATE_JWK);
  const body = await encryptPayload(
    encoder.encode(JSON.stringify(message)),
    subscription.p256dh,
    subscription.auth,
  );
  const response = await fetchImpl(subscription.endpoint, {
    method: 'POST',
    headers: {
      Authorization: await vapidAuthorization(subscription.endpoint, jwk, env.VAPID_SUBJECT),
      'Content-Encoding': 'aes128gcm',
      'Content-Type': 'application/octet-stream',
      // Inutile de livrer une alerte de prière plus de 10 minutes après.
      TTL: '600',
      Urgency: 'high',
    },
    body,
  });
  return response.status;
}
