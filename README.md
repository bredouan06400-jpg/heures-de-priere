# Heures de prière

Application Flutter (Android et iOS) : heures de prière, direction de la Qibla
et, bientôt, apprentissage de la prière. **100 % hors ligne, sans publicité,
sans traceur, sans compte.** La position ne quitte jamais le téléphone.

## État d'avancement

| Module | État |
|---|---|
| 1. Localisation (GPS, pays/ville, favoris, voyage) | ✅ fait, testé |
| 2. Heures de prière (méthodes, madhab, hautes latitudes, ajustements, calendrier, hégirien) | ✅ fait, testé |
| 4. Qibla (boussole, déclinaison WMM, calibration, carte de secours) | ✅ fait, testé |
| 3. Notifications (par prière, sons, rappel, tâche de fond) | ✅ fait, testé (Adhan CC BY-SA fourni, extrait de 30 s pour iOS) |
| Réglages, thèmes, FR/AR/EN avec RTL, accessibilité, confidentialité | ✅ fait |
| 2. Export PDF du calendrier (FR/AR/EN, partage et impression) | ✅ fait, testé |
| 5. Apprendre la prière (leçons, prière guidée, invocations, progression) | ✅ fait, testé (contenu à faire relire) |
| 6. Widget d'écran d'accueil « Prochaine prière » | ✅ Android fait ; iOS : code prêt, cible à ajouter dans Xcode |
| Aperçu web installable (GitHub Pages) : boussole, carte précise, Adhan appli ouverte, partage par QR code | ✅ fait, testé dans le navigateur (pas sur iPhone réel) |
| Notifications web application fermée (serveur Cloudflare, Web Push) | ✅ en service : https://heures-de-priere-push.heures-de-priere.workers.dev (pas encore essayé sur iPhone réel) |

## Architecture

```
lib/
  main.dart, app.dart          Initialisation (fuseaux, Hive, base des villes)
  core/
    storage/                   Stockage clé-valeur local (Hive, JSON)
    theme/                     Material 3 : vert, or, blanc cassé, clair/sombre
  shared/
    home_shell.dart            Onglets Horaires | Qibla | Apprendre | Réglages
    l10n_extensions.dart       Libellés et formats (heures, nombres) par langue
    utils/                     Géométrie sphérique, normalisation de recherche
  features/
    location/                  domain · data (SQLite, GPS) · application · presentation
    prayer_times/              domain (calcul pur, hégirien) · application · presentation
    qibla/                     domain (relèvement, filtre, WMM) · data (capteur natif) · presentation
    notifications/             domain (planification pure) · data (système) · application (tâche de fond) · presentation
    settings/                  réglages d'apparence, écran Réglages, confidentialité
    home_widget/               domain (données du widget) · data (home_widget) · application
    learn/                     domain (contenu, déroulé de la prière) · application · presentation
  l10n/                        app_fr.arb (modèle), app_ar.arb, app_en.arb
assets/fonts/                  Polices du PDF (Roboto, Noto Naskh Arabic) et leurs licences
assets/learn/                  Contenu religieux en JSON (structure commune + textes FR/AR/EN)
tool/build_cities_db.py        Génère assets/db/cities.db depuis GeoNames
```

Chaque module sépare le **domaine** (Dart pur, testé sans appareil), les
**données**, l'**application** (fournisseurs Riverpod) et la **présentation**.

### Paquets

| Rôle | Paquet |
|---|---|
| État | `flutter_riverpod` 3 |
| Heures de prière | `adhan` (port Dart d'Adhan) |
| Calendrier hégirien | `hijri` (tables Umm al-Qura) |
| Fuseaux et heure d'été | `timezone` (base IANA complète `latest_all`) |
| Déclinaison magnétique | `geomag` (modèle WMM-2025) |
| GPS | `geolocator` |
| Base des villes | `sqflite` + base GeoNames embarquée |
| Réglages, favoris | `hive_ce` |
| Carte de secours | `flutter_map` + `latlong2` (OpenStreetMap) |
| Notifications | `flutter_local_notifications`, `permission_handler` |
| Tâche de fond | `workmanager` (WorkManager / BGTaskScheduler) |
| Widget d'écran d'accueil | `home_widget` (+ `PrayerWidgetProvider.kt`, `ios/PrayerWidget/`) |
| Export PDF | `pdf` (création), `printing` (partage, impression) |
| Traductions | `flutter_localizations`, `intl`, fichiers ARB |

La boussole n'utilise pas de paquet tiers : un petit canal natif fournit le cap
(`MainActivity.kt`, `AppDelegate.swift`). Android utilise le capteur « vecteur
de rotation » (fusion des capteurs) et iOS le cap calibré de `CLLocationManager`.
Les paquets de capteurs bruts lisent sur iOS un magnétomètre non calibré, peu
fiable pour une boussole.

### Choix notables

- **Fuseau du lieu, pas du téléphone** : chaque ville a son fuseau IANA. Les
  horaires d'une ville favorite à l'étranger sont donc justes, heure d'été
  comprise.
- **Méthode automatique selon le pays** (UOIF en France, Umm al-Qura en Arabie
  saoudite, Diyanet en Turquie, etc.), modifiable à tout moment.
- **Hautes latitudes, mode automatique** : règle « selon l'angle », qui ne
  modifie Fajr et Icha que lorsque le crépuscule dure toute la nuit (été en
  Europe du Nord). Une règle du « septième de la nuit » dès 48° décalait Fajr à
  Paris même à l'équinoxe : ce choix a été écarté.
- **Ramadan** : avec Umm al-Qura et Qatar, Icha passe automatiquement de 90 à
  120 minutes après le Maghrib.
- **Géocodage inverse hors ligne** : la ville est trouvée dans la base embarquée.
  Un score combine la distance et la population, pour afficher « Paris » plutôt
  que « Paris 04 », tout en gardant les vraies communes de banlieue.
- **Boussole** : lissage circulaire (sans saut à 359° → 0°), correction de la
  déclinaison WMM, alignement à ±3° avec hystérésis (pas de clignotement ni de
  vibrations répétées), détection des perturbations magnétiques.
- **Widget d'écran d'accueil sans calcul natif** : l'application enregistre une
  semaine d'horaires déjà calculés et formatés (JSON). Le widget choisit seul la
  prochaine prière selon l'heure, affiche un compte à rebours géré par le
  système et les cinq prières du jour. Android le redessine à chaque heure de
  prière (alarmes programmées par `home_widget`), iOS suit une « timeline »
  WidgetKit. Les données sont rafraîchies à l'ouverture, au retour dans
  l'application, à chaque changement de réglage et par la tâche de fond.
- **Export PDF hors ligne** : le calendrier du mois est créé sur le téléphone,
  en texte réel (sélectionnable, environ 20 à 30 Ko), avec les polices
  embarquées : Roboto pour l'alphabet latin étendu et Noto Naskh Arabic pour
  l'arabe (colonnes de droite à gauche). Vendredis surlignés, mois hégiriens,
  méthode et madhab rappelés en tête. Partage (Fichiers, e-mail...) ou
  impression depuis le menu du calendrier.
- **Notifications programmées une semaine à l'avance**, entièrement sur le
  téléphone (aucun serveur de push). iOS n'accepte que 64 notifications en
  attente : l'application en programme 60 au plus (les plus proches) et les
  reprogramme à chaque ouverture, à chaque retour dans l'application, à chaque
  changement de réglage et toutes les 12 h environ en arrière-plan.
- **La tâche de fond n'ouvre pas Hive** (non partageable entre isolates) : elle
  reçoit tout ce qu'il lui faut (lieu, réglages effectifs, langue) en JSON, et
  ces données sont mises à jour à chaque synchronisation.
- **Android** : un canal de notification par son (Android fixe le son d'un
  canal à sa création), alarmes exactes quand elles sont autorisées, sinon
  inexactes. Les Adhans sont joués sur le volume des alarmes. L'écran
  Notifications signale chaque autorisation manquante (notifications, alarmes
  exactes, optimisation de la batterie, mode « Ne pas déranger »).
- **Autorisation demandée au bon moment** : seulement quand l'utilisateur active
  les notifications, jamais au premier lancement.

## Installation

Prérequis : Flutter stable 3.50 ou plus récent (Dart 3.14). Pour Android :
Android Studio et le SDK Android. Pour iOS : un Mac avec Xcode.

```bash
flutter pub get
flutter gen-l10n
flutter test
flutter run
```

### Build Android

```bash
flutter build appbundle --release   # pour le Play Store
flutter build apk --release         # APK à installer directement
```

Avant publication : remplacer `applicationId` dans `android/app/build.gradle.kts`
et configurer une clé de signature (la configuration actuelle signe avec la
clé de débogage).

### Build iOS

```bash
cd ios && pod install && cd ..   # si CocoaPods est utilisé
flutter build ipa --release
```

Ouvrir `ios/Runner.xcworkspace` dans Xcode pour choisir l'équipe de signature
et l'identifiant du bundle.

## Installer sur iPhone (sans Mac)

Seule l'application iPhone peut prévenir **application fermée**, avec l'Adhan
(extrait de 30 secondes, limite d'Apple pour un son de notification). Elle est
compilée automatiquement par GitHub sur un Mac (`.github/workflows/ios.yml`) et
publiée, non signée, dans la version GitHub
[« ios-latest »](https://github.com/bredouan06400-jpg/heures-de-priere/releases/tag/ios-latest)
(fichier `HeuresDePriere.ipa`).

Apple n'autorise l'installation que d'une application signée. Deux possibilités :

**A. Gratuit, avec votre identifiant Apple et Sideloadly (Windows)**

1. Installer **iTunes** et **iCloud** depuis le site d'Apple (les versions
   « hors Microsoft Store » demandées par Sideloadly), puis **Sideloadly**
   depuis son site officiel, sideloadly.io.
2. Télécharger `HeuresDePriere.ipa` depuis la version « ios-latest ».
3. Brancher l'iPhone au PC en USB, le déverrouiller et toucher « Se fier à cet
   ordinateur ».
4. Ouvrir Sideloadly, glisser le fichier `.ipa`, saisir votre identifiant
   Apple, puis « Start ». Saisissez vous-même le mot de passe et le code de
   validation Apple dans Sideloadly.
5. Sur l'iPhone : Réglages › Confidentialité et sécurité › **Mode développeur**
   › activer (l'iPhone redémarre). Puis Réglages › Général › **VPN et gestion
   de l'appareil** › votre identifiant Apple › « Faire confiance ».
6. Ouvrir l'application, choisir la ville, puis la cloche › « Activer les
   notifications » et accepter la demande d'iOS.

Limites d'un identifiant Apple gratuit : l'application **expire au bout de
7 jours** (refaire l'étape 4, ou activer le renouvellement automatique de
Sideloadly avec le PC allumé sur le même Wi-Fi) et 3 applications au plus.

**B. Compte Apple Developer (99 $/an)** : pas d'expiration hebdomadaire,
installation par TestFlight. Il faut alors ajouter la signature au workflow
(certificat et profil dans les secrets GitHub).

Les alertes sont programmées à l'avance sur le téléphone (64 au plus, limite
d'iOS, soit une douzaine de jours) et reprogrammées à chaque ouverture de
l'application et par la tâche de fond d'iOS. Ouvrir l'application au moins une
fois par semaine garantit qu'aucune alerte ne manque.

## Aperçu web (GitHub Pages)

Pour essayer l'application sans rien installer, une version web est publiée
automatiquement sur GitHub Pages à chaque envoi sur `main`
(`.github/workflows/web.yml` : analyse, tests, compilation, publication).

Ce qui fonctionne dans le navigateur (`lib/core/platform/web_preview.dart`) :

- horaires, calendrier et export PDF, « Apprendre la prière », onglet
  « Partager » (QR code généré sur l'appareil) ;
- **boussole réelle** grâce aux capteurs d'orientation du navigateur
  (`lib/features/qibla/data/browser_compass_web.dart`) : `webkitCompassHeading`
  sur Safari (iOS, après autorisation donnée par un toucher sur « Activer la
  boussole »), `deviceorientationabsolute` sur Chrome (Android). Sans capteur
  (ordinateur), l'écran propose la carte au bout de 4 secondes. Le cap est
  traité comme magnétique et corrigé de la déclinaison (WMM), comme sur mobile ;
- **carte précise** : ligne du grand cercle depuis la position GPS exacte
  (bouton « Ma position exacte »), zoom jusqu'au niveau 19, rotation de la
  carte selon la boussole ;
- **Adhan et alertes uniquement quand l'application est ouverte**
  (`InAppAlertGateway`) : le planificateur prépare les mêmes alertes que sur
  mobile, l'application vérifie chaque seconde si une heure est arrivée et
  joue l'Adhan (retard toléré : 2 minutes). Safari n'autorise le son qu'après
  un toucher : le premier toucher « déverrouille » l'audio ;
- **notifications application fermée** grâce au serveur Cloudflare (voir
  ci-dessous), avec le son du téléphone : un toucher sur la notification
  ouvre l'application, qui propose « Écouter l'Adhan ».

Ne fonctionnent pas dans un navigateur : Adhan joué application fermée,
tâches de fond et widget d'écran d'accueil.

La base des villes est ouverte avec SQLite compilé en WebAssembly
(`web/sqlite3.wasm` et `web/sqflite_sw.js`, générés par
`dart run sqflite_common_ffi_web:setup`). Au premier lancement, le navigateur
télécharge la base (environ 7 Mo), puis la garde en mémoire.

L'aperçu s'installe sur l'écran d'accueil (« Ajouter à l'écran d'accueil » ou
« Installer l'application » dans le navigateur) grâce à `web/manifest.json`.
Le cache `web/offline_sw.js` lui permet ensuite de s'ouvrir hors connexion
(réseau d'abord pour recevoir les nouvelles versions, cache en secours). Les
horaires ne sont pas téléchargés : ils sont calculés sur l'appareil pour la
date du jour, à chaque ouverture et au passage de minuit. Les icônes
(croissant et étoile dorés sur fond vert) sont dans `web/icons/`.

La page `installer.html` (https://bredouan06400-jpg.github.io/heures-de-priere/installer.html)
affiche le QR code de l'application (`web/qr.svg`) et la marche à suivre :
l'ouvrir sur un ordinateur et la scanner avec le téléphone.

Essai local :

```bash
flutter build web
# puis servir build/web avec n'importe quel serveur de fichiers statiques
```

## Notifications application fermée (serveur Cloudflare)

Une page web ne peut pas programmer d'alerte : quand elle est fermée, seul un
serveur peut réveiller le téléphone (Web Push). Le serveur
`server/push-worker/` tourne sur Cloudflare Workers (offre gratuite) :

- l'application calcule elle-même les horaires et envoie au serveur la liste
  de ses prochaines alertes (heure, titre, texte) : **aucune position**,
  aucun compte, aucun cookie ; l'abonnement est identifié par une empreinte
  SHA-256 de son adresse de push ;
- base D1 (SQLite) : `migrations/0001_init.sql` ;
- une tâche planifiée chaque minute envoie les alertes dues (jusqu'30 s en
  avance, jamais plus de 5 min en retard) et supprime les abonnements
  expirés (réponse 404/410 du service de push) ;
- Web Push écrit sans dépendance avec WebCrypto (`src/webpush.js`) : signature
  VAPID (RFC 8292) et chiffrement `aes128gcm` (RFC 8291), vérifié avec le
  vecteur de test officiel de la RFC (`deno test test/`) ;
- seules les adresses des services de push des navigateurs (Apple, Google,
  Mozilla, Microsoft) sont acceptées, 200 alertes au plus par appareil.

Sur iPhone, il faut iOS 16.4 ou plus récent et l'application **ajoutée à
l'écran d'accueil**, puis ouverte depuis son icône. Le son est celui du
téléphone : iOS ne permet pas de jouer l'Adhan depuis une notification web.

### Mise en service (une seule fois)

1. Créer un compte gratuit sur https://dash.cloudflare.com, puis ouvrir
   **Workers & Pages** une fois (cela crée l'adresse `….workers.dev`).
2. **Mon profil → Jetons d'API → Créer un jeton**, modèle « Modifier les
   Workers Cloudflare », en ajoutant l'autorisation **Compte → D1 →
   Modifier**. Copier le jeton.
3. Noter l'**identifiant du compte** (page d'accueil de Workers & Pages,
   colonne de droite).
4. Sur GitHub : **Settings → Secrets and variables → Actions → New repository
   secret** : `CLOUDFLARE_API_TOKEN` (le jeton) et `CLOUDFLARE_ACCOUNT_ID`.
5. Onglet **Actions → Serveur de notifications → Run workflow**. Le
   workflow (`.github/workflows/push-server.yml`) teste le serveur, crée la
   base D1, déploie le Worker et génère la clé VAPID directement dans les
   secrets Cloudflare. Le résumé de l'exécution affiche l'adresse du serveur.
6. Enregistrer cette adresse dans la **variable** de dépôt `PUSH_SERVER_URL`
   (même page, onglet « Variables »), puis relancer « Aperçu web » : la
   version web l'utilise (`--dart-define=PUSH_SERVER_URL=…`). Sans cette
   variable, l'application garde les alertes « application ouverte ».

Sur le téléphone : Réglages → Notifications et Adhan → « Notifications
application fermée » → **Activer**.

## Tests

```bash
flutter test
```

- **Horaires** comparés à une implémentation indépendante (AlAdhan) pour
  Paris, La Mecque, Jakarta, Oslo et New York (±2 min ; ±6 min pour Asr à Oslo
  en janvier, où le soleil reste à ~9° au-dessus de l'horizon).
- Changement d'heure, hautes latitudes en été, madhab hanafite, ajustements,
  méthode personnalisée, Ramadan, prière en cours et prochaine prière.
- **Qibla** : valeurs de référence du projet Adhan (9 villes), cohérence avec la
  bibliothèque Adhan sur toute la planète, distance, tracé du grand cercle,
  coupure à l'antiméridien.
- **Hégirien** : 1er Mouharram 1447, 1er Chawwal 1446, 1er Ramadan 1447.
- **Base des villes** : recherche FR/EN/AR, géocodage inverse, favoris.
- **Notifications** : planification (prières passées ignorées, ordre, rappels,
  limite de 60 sur iOS), textes traduits, heure locale du lieu, sérialisation
  de la tâche de fond, langue de repli ; activation depuis l'écran avec un
  système de notifications simulé.
- **Widget** : semaine de données dans le fuseau du lieu, ordre des horaires,
  arabe, mises à jour programmées, synchronisation et effacement sans lieu,
  publication dès l'ouverture de l'application.
- **Export PDF** : mois complet avec passage à l'heure d'été, nom de fichier,
  document valide en FR/AR/EN, export depuis l'écran avec une sortie simulée.
  Pour voir les PDF d'exemple : définir `PDF_SAMPLE_DIR` (dossier existant)
  avant `flutter test test/prayer_times/calendar_pdf_test.dart`.
- **Apprendre** : chaque langue a tous les textes, chaque étape a au moins une
  source bien formée, l'arabe ne contient pas de lettres latines ; déroulé de
  chaque prière (17 rak'at par jour, tashahhud, voix haute ou basse) ; leçon et
  prière guidée parcourues de bout en bout dans l'interface.
- **Interface** : rendu des écrans sur un écran de téléphone, arabe en RTL avec
  texte agrandi, boussole avec un capteur simulé.

À faire sur de **vrais appareils** : la boussole dépend du matériel ; le canal
natif (Kotlin/Swift) n'est pas couvert par les tests automatiques. Même chose
pour les notifications et le widget : vérifier l'heure exacte d'arrivée, le son, le mode
« Ne pas déranger », le redémarrage du téléphone (Android) et la tâche de fond
(iOS : Xcode → Debug → Simulate Background Fetch).

## Base des villes

`assets/db/cities.db` (≈ 6,7 Mo, 34 246 villes de plus de 15 000 habitants) est
générée par `tool/build_cities_db.py` à partir de GeoNames
(https://download.geonames.org/export/dump/) :

```bash
pip install babel
# Dans un dossier : cities15000.txt (décompressé), countryInfo.txt,
# admin1CodesASCII.txt, alternateNamesV2.txt (décompressé)
python tool/build_cities_db.py <dossier> assets/db/cities.db
```

Après une régénération, incrémenter `CitiesDatabase.assetVersion` pour que
l'application recopie la nouvelle base. Licence GeoNames : CC BY 4.0
(l'attribution figure dans l'écran Réglages).

## Ajouter une langue

1. Copier `lib/l10n/app_en.arb` en `lib/l10n/app_<code>.arb` et traduire.
2. Ajouter le code à `AppSettings.supportedLanguages`
   (`lib/features/settings/application/app_settings_controller.dart`) et son
   nom dans `_languageName` (`settings_screen.dart`).
3. Ajouter les noms des mois hégiriens dans `hijri_date.dart`.
4. Lancer `flutter gen-l10n`.
5. Android : `android/app/src/main/res/values-<code>/strings.xml` ;
   iOS : ajouter le code à `CFBundleLocalizations` dans `Info.plist`.

## Ajouter un Adhan

Un Adhan sous licence libre est fourni et sert de son par défaut :
« The Adhan - Muslim Call to Prayer - Aaqib Azeez », enregistrement d'Atcovi
(Wikimedia Commons, **CC BY-SA 4.0**, voir `assets/audio/ADHAN-LICENSE.txt`).
Il est copié dans `assets/audio/adhan.mp3` (version web) et
`android/app/src/main/res/raw/adhan.mp3` (notifications Android). Le crédit est
affiché dans l'écran Notifications. **iOS natif** : un son de notification est
limité à 30 secondes et doit être en WAV, CAF ou AIFF ; l'extrait de 30 s
`ios/Runner/adhan.wav` (fondus, mono 22 kHz, même licence) est fourni et déclaré
dans le projet Xcode. Le carillon `beep` (`tool/generate_beep.py`) reste
disponible.

Pour ajouter un autre Adhan dont vous avez les droits (licence libre ou
autorisation du muezzin) :

1. Préparer un fichier **WAV** par son, nommé comme dans
   `lib/features/notifications/domain/notification_settings.dart`
   (`adhan_makkah.wav`, `adhan_madinah.wav`, `adhan_fajr.wav`). Sur iOS, un son
   de notification dure **30 secondes au maximum** : au-delà, iOS joue le son par
   défaut. Préparer une version courte pour iOS si besoin.
2. Android : copier le fichier dans `android/app/src/main/res/raw/`
   (minuscules, chiffres et `_` uniquement).
3. iOS : copier le fichier dans `ios/Runner/`, puis l'ajouter au projet dans
   Xcode (glisser dans le groupe Runner, cocher la cible Runner) pour qu'il soit
   copié dans le bundle.
4. Dans `notification_settings.dart`, passer `bundled` à `true` pour ce son.
   Le premier Adhan disponible devient le son par défaut.
5. Si le fichier d'un son déjà utilisé change, incrémenter le suffixe `_v1` des
   canaux dans `notification_gateway.dart` : Android ne relit pas le son d'un
   canal existant.

### Publication sur le Play Store

L'application déclare `SCHEDULE_EXACT_ALARM` (Android 12 et plus ; l'utilisateur
l'accorde dans les réglages) et `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`. Google
contrôle ces deux autorisations : une application d'heures de prière, dont les
alertes doivent arriver à la minute, fait partie des cas acceptés, mais il faut
le justifier dans la console Play. On peut aussi retirer la seconde : l'écran
Notifications renverra alors vers les réglages du téléphone.

## Widget iOS : ajout dans Xcode

Le code du widget iOS est prêt (`ios/PrayerWidget/PrayerWidget.swift`), mais une
extension WidgetKit doit être créée dans Xcode (modification du projet trop
risquée à la main). Sur un Mac :

1. Ouvrir `ios/Runner.xcworkspace`, puis **File → New → Target… → Widget
   Extension**. Nom : `PrayerWidget`. Décocher « Include Live Activity » et
   « Include Configuration App Intent ». Accepter d'activer le schéma.
2. Remplacer le fichier Swift généré par `ios/PrayerWidget/PrayerWidget.swift`
   (supprimer les autres fichiers Swift générés).
3. Cible **Runner** → Signing & Capabilities → **+ Capability → App Groups** →
   ajouter `group.com.heuresdepriere.heuresDePriere` (le fichier
   `ios/Runner/Runner.entitlements` contient déjà ce groupe).
4. Cible **PrayerWidget** : même capacité App Groups, même groupe.
5. Cible PrayerWidget → General → Minimum Deployments : iOS 14 ou plus.
6. Si l'identifiant du bundle change, mettre à jour le groupe dans
   `home_widget_gateway.dart` (`iosAppGroupId`), dans `PrayerWidget.swift` et
   dans les capacités.

Tant que ces étapes ne sont pas faites, l'application fonctionne normalement :
l'écriture des données du widget échoue sans conséquence.

Le widget Android, lui, est complet : `PrayerWidgetProvider.kt`,
`res/layout/prayer_widget.xml`, `res/xml/prayer_widget_info.xml`. Il s'ajoute
par un appui long sur l'écran d'accueil → Widgets → Heures de prière.

## Licences des polices

`assets/fonts/` contient Roboto (Apache 2.0, copiée du SDK Flutter) et Noto
Naskh Arabic (SIL Open Font License 1.1, dépôt officiel notofonts). Les textes
des licences sont à côté des fichiers. Les deux autorisent l'intégration dans
une application, y compris commerciale.

## Contenu religieux : relecture

Le module « Apprendre la prière » est **à faire relire par une personne
qualifiée** (imam, enseignant) avant publication. Tant que
`"reviewed": false` figure dans `assets/learn/common.json`, l'application affiche
un bandeau « Contenu en attente de relecture ».

- `assets/learn/common.json` : structure des leçons, postures, **texte arabe**
  des invocations, transcription et **sources**. Commun à toutes les langues :
  c'est le fichier à relire en priorité.
- `assets/learn/fr.json`, `ar.json`, `en.json` : titres, explications et
  traductions du sens (rédigées pour l'application, pas reprises d'une
  traduction publiée).
- Sources : `quran:1:1-7`, `bukhari:757`, `muslim:397`, `abudawud:775`,
  `consensus`. Numérotation des hadiths : celle de sunnah.com. Un test refuse
  une source mal écrite, une étape sans source ou un texte manquant.
- Le contenu décrit la prière telle qu'elle est couramment enseignée et signale
  que certains détails varient selon les écoles (position des mains, levée des
  mains). Le texte coranique est en écriture courante (imla'i) : à comparer à un
  texte de référence (par exemple celui du Complexe du roi Fahd) lors de la
  relecture.

Après relecture : corriger les fichiers, passer `reviewed` à `true` et
incrémenter `contentVersion`, puis lancer `flutter test`.

## Confidentialité

Pas de publicité, pas de traceur. Les applications Android et iPhone
n'utilisent aucun serveur : la seule connexion réseau possible est le
téléchargement des tuiles OpenStreetMap quand l'utilisateur ouvre la carte de
la Qibla. La version web, si l'utilisateur active les notifications
application fermée, envoie au serveur Cloudflare uniquement l'heure, le titre
et le texte de ses prochaines alertes (jamais sa position). La politique complète est intégrée à l'application
(Réglages → Politique de confidentialité).
