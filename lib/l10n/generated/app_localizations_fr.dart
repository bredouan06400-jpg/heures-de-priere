// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Heures de prière';

  @override
  String get navTimes => 'Horaires';

  @override
  String get navQibla => 'Qibla';

  @override
  String get navLearn => 'Apprendre';

  @override
  String get navSettings => 'Réglages';

  @override
  String get onboardingTitle => 'Bienvenue';

  @override
  String get onboardingSubtitle =>
      'Pour calculer les heures de prière et la direction de la Qibla, l\'application a besoin de connaître votre ville.';

  @override
  String get locateMe => 'Me localiser automatiquement';

  @override
  String get locateMeExplanation =>
      'Votre position sert uniquement aux calculs, sur votre téléphone. Elle n\'est jamais envoyée à un serveur.';

  @override
  String get chooseManually => 'Choisir manuellement';

  @override
  String get locating => 'Localisation en cours…';

  @override
  String get gpsServiceDisabled =>
      'La localisation est désactivée sur le téléphone.';

  @override
  String get gpsDenied => 'L\'autorisation de localisation a été refusée.';

  @override
  String get gpsDeniedForever =>
      'La localisation est bloquée pour cette application. Vous pouvez l\'autoriser dans les réglages du téléphone.';

  @override
  String get gpsTimeout =>
      'Impossible d\'obtenir la position. Réessayez à l\'extérieur ou près d\'une fenêtre.';

  @override
  String get gpsError => 'Une erreur est survenue pendant la localisation.';

  @override
  String get gpsDeniedBrowser =>
      'Le navigateur n’a pas accès à votre position. Sur iPhone : Réglages › Confidentialité et sécurité › Service de localisation › Sites web Safari › « Lorsque l’app est active ». Sur Android : autorisez la position pour ce site dans Chrome. Vous pouvez aussi choisir votre ville manuellement.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get retry => 'Réessayer';

  @override
  String get chooseCountry => 'Choisir un pays';

  @override
  String get searchCountry => 'Rechercher un pays';

  @override
  String get chooseCity => 'Choisir une ville';

  @override
  String get searchCity => 'Rechercher une ville';

  @override
  String get searchCityAllCountries => 'Rechercher une ville dans le monde';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get myPlaces => 'Mes lieux';

  @override
  String get addPlace => 'Ajouter une ville';

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get removePlace => 'Retirer';

  @override
  String removePlaceConfirm(String place) {
    return 'Retirer $place de vos lieux ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get currentPlace => 'Lieu actuel';

  @override
  String get detectedByGps => 'Détectée par GPS';

  @override
  String get autoUpdateLocation => 'Mise à jour automatique de la position';

  @override
  String get autoUpdateLocationSubtitle =>
      'Quand vous voyagez, la ville est mise à jour à l\'ouverture de l\'application.';

  @override
  String get changePlace => 'Changer de lieu';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Shourouq';

  @override
  String get prayerDhuhr => 'Dhohr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Icha';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer dans';
  }

  @override
  String get currentPrayerLabel => 'En cours';

  @override
  String get monthlyCalendar => 'Calendrier du mois';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get dayColumn => 'Jour';

  @override
  String timesShownIn(String place, String timezone) {
    return 'Heures locales de $place ($timezone)';
  }

  @override
  String methodUsed(String method) {
    return 'Méthode : $method';
  }

  @override
  String get qiblaTitle => 'Direction de la Qibla';

  @override
  String qiblaBearing(String degrees) {
    return 'Qibla : $degrees° depuis le nord';
  }

  @override
  String distanceToMecca(String km) {
    return '$km km de La Mecque';
  }

  @override
  String get qiblaAligned => 'Vous êtes face à la Qibla';

  @override
  String turnRight(String degrees) {
    return 'Tournez de $degrees° vers la droite';
  }

  @override
  String turnLeft(String degrees) {
    return 'Tournez de $degrees° vers la gauche';
  }

  @override
  String get holdFlat => 'Tenez le téléphone à plat, écran vers le haut.';

  @override
  String compassAccuracy(String level) {
    return 'Précision de la boussole : $level';
  }

  @override
  String get accuracyHigh => 'bonne';

  @override
  String get accuracyMedium => 'moyenne';

  @override
  String get accuracyLow => 'faible';

  @override
  String get accuracyUnreliable => 'non fiable';

  @override
  String get accuracyUnknown => 'inconnue';

  @override
  String get calibrate => 'Calibrer';

  @override
  String get calibrationTitle => 'Calibrer la boussole';

  @override
  String get calibrationStep1 =>
      'Tenez le téléphone devant vous et dessinez plusieurs fois un « 8 » dans l\'air, en tournant le poignet.';

  @override
  String get calibrationStep2 =>
      'Éloignez-vous des objets métalliques ou magnétiques : ordinateur, haut-parleur, voiture, étui aimanté, poutres en acier.';

  @override
  String get calibrationStep3 =>
      'Retirez l\'étui du téléphone s\'il contient un aimant.';

  @override
  String get calibrationStep4 =>
      'Posez ensuite le téléphone à plat et attendez quelques secondes.';

  @override
  String get interferenceWarning =>
      'Perturbation magnétique détectée : éloignez-vous des objets métalliques.';

  @override
  String get lowAccuracyWarning =>
      'La boussole est peu précise. Calibrez-la avant de vous fier à la direction.';

  @override
  String get compassUnavailable =>
      'Aucun capteur de boussole n\'est disponible sur cet appareil. Utilisez la carte.';

  @override
  String declinationInfo(String degrees) {
    return 'Déclinaison magnétique corrigée : $degrees°';
  }

  @override
  String get openQiblaMap => 'Voir sur la carte';

  @override
  String get qiblaMapTitle => 'Qibla sur la carte';

  @override
  String get qiblaMapExplanation =>
      'La ligne relie votre position à la Kaaba par le plus court chemin. Repérez un bâtiment ou une rue dans cette direction.';

  @override
  String get qiblaMapPrivacy =>
      'La carte télécharge des tuiles OpenStreetMap : le serveur de cartes voit la zone affichée.';

  @override
  String get kaaba => 'Kaaba';

  @override
  String get yourPosition => 'Votre position';

  @override
  String compassDialLabel(String heading, String qibla) {
    return 'Boussole. Le téléphone pointe à $heading°. La Qibla est à $qibla°.';
  }

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'O';

  @override
  String get learnTitle => 'Apprendre la prière';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Très grande';

  @override
  String get sectionCalculation => 'Calcul des horaires';

  @override
  String get calculationMethod => 'Méthode de calcul';

  @override
  String get methodAuto => 'Automatique selon le pays';

  @override
  String methodAutoCurrent(String method) {
    return 'Automatique : $method';
  }

  @override
  String get methodMwl => 'Ligue islamique mondiale';

  @override
  String get methodIsna => 'ISNA (Amérique du Nord)';

  @override
  String get methodEgypt => 'Autorité égyptienne';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (La Mecque)';

  @override
  String get methodKarachi => 'Université de Karachi';

  @override
  String get methodUoif => 'UOIF (France, 12°)';

  @override
  String get methodDiyanet => 'Diyanet (Turquie)';

  @override
  String get methodGulf => 'Région du Golfe';

  @override
  String get methodKuwait => 'Koweït';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapour / Asie du Sud-Est';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodCustom => 'Personnalisée';

  @override
  String get customAngles => 'Angles personnalisés';

  @override
  String fajrAngle(String degrees) {
    return 'Angle de Fajr : $degrees°';
  }

  @override
  String ishaAngle(String degrees) {
    return 'Angle d\'Icha : $degrees°';
  }

  @override
  String get asrMadhab => 'Calcul de Asr';

  @override
  String get madhabStandard => 'Chaféite, malékite, hanbalite';

  @override
  String get madhabHanafi => 'Hanafite';

  @override
  String get highLatitudeRule => 'Hautes latitudes';

  @override
  String get highLatitudeAuto => 'Automatique (recommandé)';

  @override
  String get highLatitudeMiddle => 'Milieu de la nuit';

  @override
  String get highLatitudeSeventh => 'Septième de la nuit';

  @override
  String get highLatitudeAngle => 'Selon l\'angle';

  @override
  String get adjustments => 'Ajustements manuels';

  @override
  String get adjustmentsSubtitle =>
      'Décalez une prière de quelques minutes pour suivre votre mosquée.';

  @override
  String minutesValue(String minutes) {
    return '$minutes min';
  }

  @override
  String get hijriAdjustment => 'Décalage du calendrier hégirien';

  @override
  String daysValue(String days) {
    return '$days j';
  }

  @override
  String get sectionPlaces => 'Lieux';

  @override
  String get sectionAbout => 'À propos';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get dataSources => 'Sources des données';

  @override
  String get dataSourcesBody =>
      'Villes : GeoNames (CC BY 4.0). Horaires : bibliothèque Adhan. Calendrier hégirien : Umm al-Qura. Déclinaison magnétique : modèle WMM-2025 (NOAA/BGS). Carte : © contributeurs OpenStreetMap.';

  @override
  String get privacyPolicyBody =>
      'Cette application ne contient ni publicité ni traceur, et ne crée aucun compte.\n\n• Position : utilisée uniquement sur votre téléphone pour calculer les horaires et la direction de la Qibla. Elle n\'est jamais envoyée à un serveur.\n• Données enregistrées : vos réglages et vos villes favorites restent sur l\'appareil. Désinstaller l\'application les supprime.\n• Carte de la Qibla : si vous l\'ouvrez, les images de la carte sont téléchargées depuis les serveurs d\'OpenStreetMap, qui reçoivent donc la zone affichée et votre adresse IP, comme pour tout site web.\n• Version web, notifications application fermée : si vous les activez, l\'heure, le titre et le texte de vos prochaines alertes sont envoyés à notre serveur de notifications (Cloudflare), avec l\'adresse de notification de votre navigateur. Jamais votre position. Désactiver les notifications vide cette liste.\n• Aucune autre connexion à Internet n\'est nécessaire : horaires, villes et boussole fonctionnent hors ligne.';

  @override
  String notifPrayerBody(String prayer, String place) {
    return 'C\'est l\'heure de la prière de $prayer ($place).';
  }

  @override
  String notifSunriseBody(String place) {
    return 'Lever du soleil à $place : fin du temps de Fajr.';
  }

  @override
  String notifReminderTitle(String prayer, String minutes) {
    return '$prayer dans $minutes min';
  }

  @override
  String notifReminderBody(String prayer, String time) {
    return 'La prière de $prayer est à $time.';
  }

  @override
  String get notificationsTitle => 'Notifications et Adhan';

  @override
  String get notificationsEnable => 'Activer les notifications';

  @override
  String get notificationsEnableSubtitle =>
      'Une alerte à l\'heure de chaque prière, même quand l\'application est fermée.';

  @override
  String get notificationsPerPrayer => 'Prières';

  @override
  String get notificationSound => 'Son';

  @override
  String get soundSystem => 'Son du téléphone';

  @override
  String get soundBeep => 'Bip';

  @override
  String get soundSilent => 'Silencieux';

  @override
  String get soundAdhanMakkah => 'Adhan de La Mecque';

  @override
  String get soundAdhanMadinah => 'Adhan de Médine';

  @override
  String get soundAdhanFajr => 'Adhan de Fajr';

  @override
  String get reminderBefore => 'Rappel avant la prière';

  @override
  String get reminderNone => 'Aucun';

  @override
  String get bypassDnd => 'Ignorer le mode Ne pas déranger';

  @override
  String get bypassDndSubtitle =>
      'L\'alerte sonne même en mode Ne pas déranger (autorisation Android nécessaire).';

  @override
  String get testNotification => 'Tester la notification';

  @override
  String testNotificationBody(String prayer) {
    return 'Voici le son choisi pour $prayer.';
  }

  @override
  String get permissionsTitle => 'Autorisations';

  @override
  String get permissionNotificationsMissing =>
      'Les notifications sont bloquées. Autorisez-les pour recevoir les alertes.';

  @override
  String get permissionExactMissing =>
      'Les alarmes exactes ne sont pas autorisées : les alertes peuvent arriver avec quelques minutes de retard.';

  @override
  String get permissionBatteryMissing =>
      'L\'optimisation de la batterie peut retarder les alertes. Désactivez-la pour cette application.';

  @override
  String get permissionDndMissing =>
      'L\'accès au mode Ne pas déranger n\'est pas accordé.';

  @override
  String get allow => 'Autoriser';

  @override
  String get adhanNotBundled =>
      'Aucun Adhan n\'est encore intégré à cette version : le bip est utilisé par défaut.';

  @override
  String get iosSoundLimit =>
      'Sur iPhone, un son de notification dure 30 secondes au maximum.';

  @override
  String get notificationsScheduledInfo =>
      'Les alertes des 7 prochains jours sont programmées et mises à jour automatiquement.';

  @override
  String learnProgress(String done, String total) {
    return '$done leçon(s) terminée(s) sur $total';
  }

  @override
  String get learnReviewPending =>
      'Contenu en attente de relecture par une personne qualifiée. En cas de doute, demandez conseil à un imam.';

  @override
  String get learnLessons => 'Leçons';

  @override
  String get guidedPrayer => 'Prière guidée';

  @override
  String get guidedPrayerSubtitle =>
      'Suivez une prière position par position, à votre rythme.';

  @override
  String guidedTimesDone(String count) {
    return 'Faite $count fois';
  }

  @override
  String rakaatCount(String count) {
    return '$count rak\'at';
  }

  @override
  String rakaaProgress(String current, String total) {
    return 'Rak\'a $current sur $total';
  }

  @override
  String stepProgress(String current, String total) {
    return 'Étape $current sur $total';
  }

  @override
  String get recitationsTitle => 'Invocations de la prière';

  @override
  String get recitationsSubtitle => 'Texte arabe, transcription et traduction.';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get finish => 'Terminer';

  @override
  String get lessonCompleted => 'Leçon terminée';

  @override
  String get guidedCompleted => 'Prière terminée';

  @override
  String get recitedAloud => 'À voix haute';

  @override
  String get recitedSilently => 'À voix basse';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String sourceQuran(String ref) {
    return 'Coran $ref';
  }

  @override
  String sourceBukhari(String ref) {
    return 'Sahih al-Bukhari, n° $ref';
  }

  @override
  String sourceMuslim(String ref) {
    return 'Sahih Muslim, n° $ref';
  }

  @override
  String sourceAbuDawud(String ref) {
    return 'Sunan Abi Dawud, n° $ref';
  }

  @override
  String get sourceConsensus => 'Consensus des savants (ijmâ\')';

  @override
  String get postureStanding => 'Debout';

  @override
  String get postureTakbir => 'Debout, mains levées';

  @override
  String get postureBowing => 'Inclinaison';

  @override
  String get postureProstrating => 'Prosternation';

  @override
  String get postureSitting => 'Assis';

  @override
  String get postureSalam => 'Assis, la tête tournée';

  @override
  String get learnContentError => 'Impossible de charger le contenu.';

  @override
  String get resetProgress => 'Réinitialiser la progression';

  @override
  String get hijriColumn => 'Hégire';

  @override
  String get exportPdf => 'Exporter en PDF';

  @override
  String get pdfShare => 'Partager ou enregistrer';

  @override
  String get pdfPrint => 'Imprimer';

  @override
  String get pdfError => 'Impossible de créer le PDF.';

  @override
  String get pdfFooter =>
      'Horaires calculés sur le téléphone par l\'application Heures de prière. En cas de doute, référez-vous à votre mosquée.';

  @override
  String pdfGenerated(String date) {
    return 'Créé le $date';
  }

  @override
  String get timeZoneLabel => 'Fuseau horaire';

  @override
  String get widgetNextPrayer => 'Prochaine prière';

  @override
  String get widgetStale =>
      'Ouvrez l\'application pour mettre à jour les horaires.';

  @override
  String get compassEnable => 'Activer la boussole';

  @override
  String get compassPermissionInfo =>
      'Pour utiliser la boussole, autorisez l’accès aux capteurs de mouvement et d’orientation du téléphone.';

  @override
  String get compassPermissionDenied =>
      'L’accès aux capteurs a été refusé. Fermez puis rouvrez l’application et acceptez la demande, ou utilisez la carte.';

  @override
  String get compassHeadingLabel => 'Téléphone';

  @override
  String get compassQiblaLabel => 'Qibla';

  @override
  String get compassDeltaLabel => 'Écart';

  @override
  String get compassPoints => 'N,NE,E,SE,S,SO,O,NO';

  @override
  String get mapFollowCompass => 'Orienter la carte avec la boussole';

  @override
  String get mapPrecisePosition => 'Ma position exacte';

  @override
  String get mapFromGps => 'Ligne tracée depuis votre position GPS exacte.';

  @override
  String mapFromCity(String city) {
    return 'Ligne tracée depuis le centre de $city. Touchez « Ma position exacte » pour plus de précision.';
  }

  @override
  String get navShare => 'Partager';

  @override
  String get shareTitle => 'Partager l’application';

  @override
  String get shareSubtitle =>
      'Faites scanner ce code avec l’appareil photo d’un téléphone pour ouvrir l’application.';

  @override
  String get shareCopy => 'Copier le lien';

  @override
  String get shareCopied => 'Lien copié';

  @override
  String get shareButton => 'Partager le lien';

  @override
  String get shareInstallHint =>
      'Pour l’installer : sur iPhone, Safari › Partager › Sur l’écran d’accueil ; sur Android, Chrome › ⋮ › Installer l’application.';

  @override
  String shareMessage(String url) {
    return 'Heures de prière, Qibla et apprentissage de la prière, sans publicité : $url';
  }

  @override
  String get soundAdhan => 'Adhan';

  @override
  String get alertStop => 'Arrêter';

  @override
  String get adhanCredit =>
      'Adhan : enregistrement d’Atcovi (Wikimedia Commons), licence CC BY-SA 4.0.';

  @override
  String get notificationsWebInfo =>
      'Version web : application ouverte, l’Adhan se joue à l’heure de la prière (touchez l’écran une fois après l’ouverture pour autoriser le son). Application fermée, une notification arrive avec le son du téléphone si les notifications « application fermée » sont activées ci-dessus ; touchez-la pour écouter l’Adhan.';

  @override
  String get notificationsEnableSubtitleWeb =>
      'Adhan à l’heure de chaque prière, et notification même application fermée.';

  @override
  String get pushTitle => 'Notifications application fermée';

  @override
  String get pushActive =>
      'Activées sur cet appareil : une notification arrive à l’heure de chaque prière, même application fermée.';

  @override
  String get pushInactive => 'Pas encore activées sur cet appareil.';

  @override
  String get pushNeedsHomeScreen =>
      'Sur iPhone : ajoutez d’abord l’application à l’écran d’accueil (bouton Partager → « Sur l’écran d’accueil », iOS 16.4 ou plus), puis ouvrez-la depuis son icône.';

  @override
  String get pushDenied =>
      'Notifications refusées : autorisez-les dans les réglages du téléphone (Réglages → Notifications → Prière).';

  @override
  String get pushUnsupported =>
      'Ce navigateur ne permet pas les notifications application fermée.';

  @override
  String get pushNotConfigured =>
      'Serveur de notifications pas encore installé : les alertes sonnent seulement application ouverte.';

  @override
  String get pushError =>
      'Serveur de notifications injoignable. Vérifiez la connexion puis réessayez.';

  @override
  String get pushEnable => 'Activer';

  @override
  String get pushRetry => 'Réessayer';

  @override
  String get adhanOffer => 'C’est l’heure de la prière.';

  @override
  String get adhanPlay => 'Écouter l’Adhan';

  @override
  String get adhanTapToPlay => 'Touchez l’écran pour écouter l’Adhan';
}
