// Cache hors ligne de l'aperçu web (application installée sur l'écran
// d'accueil).
//
// - Fichiers du site : réseau d'abord (on reçoit toujours la dernière
//   version publiée), copie en cache pour fonctionner sans connexion.
// - Polices et moteur de rendu servis par Google (gstatic) : cache d'abord,
//   ces fichiers versionnés ne changent jamais.
// - Tout le reste (tuiles de carte OpenStreetMap) : jamais mis en cache ici.
//
// Les horaires ne sont pas « téléchargés » : l'application les calcule sur
// le téléphone pour la date du jour, à chaque ouverture et au passage de
// minuit. Ce cache sert seulement à pouvoir ouvrir l'application hors ligne.
'use strict';

const CACHE = 'heures-de-priere-v1';
const CDN_HOSTS = ['fonts.gstatic.com', 'www.gstatic.com'];

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key !== CACHE) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);

  if (url.origin === self.location.origin) {
    event.respondWith(networkFirst(request));
  } else if (CDN_HOSTS.includes(url.hostname)) {
    event.respondWith(cacheFirst(request));
  }
});

async function networkFirst(request) {
  const cache = await caches.open(CACHE);
  try {
    const response = await fetch(request);
    if (response.ok) cache.put(request, response.clone());
    return response;
  } catch (e) {
    const cached = await cache.match(request, { ignoreSearch: true });
    if (cached) return cached;
    throw e;
  }
}

async function cacheFirst(request) {
  const cache = await caches.open(CACHE);
  const cached = await cache.match(request);
  if (cached) return cached;
  const response = await fetch(request);
  if (response.ok || response.type === 'opaque') cache.put(request, response.clone());
  return response;
}
