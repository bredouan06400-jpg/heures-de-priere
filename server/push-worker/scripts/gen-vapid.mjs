// Génère la clé VAPID (P-256) au format JWK, sur une seule ligne.
// Utilisé une seule fois par le workflow de déploiement : la clé va
// directement dans les secrets Cloudflare, sans être affichée.
const keys = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, [
  'sign',
  'verify',
]);
const jwk = await crypto.subtle.exportKey('jwk', keys.privateKey);
const { kty, crv, x, y, d } = jwk;
process.stdout.write(JSON.stringify({ kty, crv, x, y, d }));
