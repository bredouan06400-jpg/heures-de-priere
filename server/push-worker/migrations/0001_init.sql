-- Abonnements Web Push (un par navigateur) et leurs prochaines alertes.
CREATE TABLE IF NOT EXISTS subscriptions (
  id TEXT PRIMARY KEY,          -- SHA-256 de l'adresse de push
  endpoint TEXT NOT NULL,
  p256dh TEXT NOT NULL,
  auth TEXT NOT NULL,
  created INTEGER NOT NULL,
  updated INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS alerts (
  sub_id TEXT NOT NULL,
  t INTEGER NOT NULL,           -- heure d'envoi (millisecondes UTC)
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  PRIMARY KEY (sub_id, t, title)
);

CREATE INDEX IF NOT EXISTS alerts_t ON alerts (t);
