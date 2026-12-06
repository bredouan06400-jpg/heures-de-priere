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

// Notifications « application fermée » envoyées par le serveur de
// notifications (Web Push). Le navigateur ne peut jouer que le son du
// téléphone : un toucher sur la notification ouvre l'application, qui
// propose alors d'écouter l'Adhan.
self.addEventListener('push', (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch (e) {
    data = { title: event.data ? event.data.text() : '' };
  }
  event.waitUntil(
    self.registration.showNotification(data.title || 'Heures de prière', {
      body: data.body || '',
      icon: 'icons/Icon-192.png',
      badge: 'icons/Icon-192.png',
      tag: 'prayer',
      renotify: true,
      timestamp: data.t || Date.now(),
      data: { t: data.t },
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil((async () => {
    const clients = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of clients) {
      if ('focus' in client) {
        await client.focus();
        client.postMessage('play-adhan');
        return;
      }
    }
    await self.clients.openWindow('./?adhan=1');
  })());
});
