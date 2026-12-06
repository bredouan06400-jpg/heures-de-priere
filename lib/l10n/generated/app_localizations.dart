import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Heures de prière'**
  String get appTitle;

  /// No description provided for @navTimes.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get navTimes;

  /// No description provided for @navQibla.
  ///
  /// In fr, this message translates to:
  /// **'Qibla'**
  String get navQibla;

  /// No description provided for @navLearn.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre'**
  String get navLearn;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// No description provided for @onboardingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour calculer les heures de prière et la direction de la Qibla, l\'application a besoin de connaître votre ville.'**
  String get onboardingSubtitle;

  /// No description provided for @locateMe.
  ///
  /// In fr, this message translates to:
  /// **'Me localiser automatiquement'**
  String get locateMe;

  /// No description provided for @locateMeExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Votre position sert uniquement aux calculs, sur votre téléphone. Elle n\'est jamais envoyée à un serveur.'**
  String get locateMeExplanation;

  /// No description provided for @chooseManually.
  ///
  /// In fr, this message translates to:
  /// **'Choisir manuellement'**
  String get chooseManually;

  /// No description provided for @locating.
  ///
  /// In fr, this message translates to:
  /// **'Localisation en cours…'**
  String get locating;

  /// No description provided for @gpsServiceDisabled.
  ///
  /// In fr, this message translates to:
  /// **'La localisation est désactivée sur le téléphone.'**
  String get gpsServiceDisabled;

  /// No description provided for @gpsDenied.
  ///
  /// In fr, this message translates to:
  /// **'L\'autorisation de localisation a été refusée.'**
  String get gpsDenied;

  /// No description provided for @gpsDeniedForever.
  ///
  /// In fr, this message translates to:
  /// **'La localisation est bloquée pour cette application. Vous pouvez l\'autoriser dans les réglages du téléphone.'**
  String get gpsDeniedForever;

  /// No description provided for @gpsTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'obtenir la position. Réessayez à l\'extérieur ou près d\'une fenêtre.'**
  String get gpsTimeout;

  /// No description provided for @gpsError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue pendant la localisation.'**
  String get gpsError;

  /// No description provided for @gpsDeniedBrowser.
  ///
  /// In fr, this message translates to:
  /// **'Le navigateur n’a pas accès à votre position. Sur iPhone : Réglages › Confidentialité et sécurité › Service de localisation › Sites web Safari › « Lorsque l’app est active ». Sur Android : autorisez la position pour ce site dans Chrome. Vous pouvez aussi choisir votre ville manuellement.'**
  String get gpsDeniedBrowser;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get openSettings;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @chooseCountry.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un pays'**
  String get chooseCountry;

  /// No description provided for @searchCountry.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un pays'**
  String get searchCountry;

  /// No description provided for @chooseCity.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une ville'**
  String get chooseCity;

  /// No description provided for @searchCity.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une ville'**
  String get searchCity;

  /// No description provided for @searchCityAllCountries.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une ville dans le monde'**
  String get searchCityAllCountries;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noResults;

  /// No description provided for @myPlaces.
  ///
  /// In fr, this message translates to:
  /// **'Mes lieux'**
  String get myPlaces;

  /// No description provided for @addPlace.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ville'**
  String get addPlace;

  /// No description provided for @useMyLocation.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position'**
  String get useMyLocation;

  /// No description provided for @removePlace.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removePlace;

  /// No description provided for @removePlaceConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {place} de vos lieux ?'**
  String removePlaceConfirm(String place);

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @currentPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu actuel'**
  String get currentPlace;

  /// No description provided for @detectedByGps.
  ///
  /// In fr, this message translates to:
  /// **'Détectée par GPS'**
  String get detectedByGps;

  /// No description provided for @autoUpdateLocation.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour automatique de la position'**
  String get autoUpdateLocation;

  /// No description provided for @autoUpdateLocationSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand vous voyagez, la ville est mise à jour à l\'ouverture de l\'application.'**
  String get autoUpdateLocationSubtitle;

  /// No description provided for @changePlace.
  ///
  /// In fr, this message translates to:
  /// **'Changer de lieu'**
  String get changePlace;

  /// No description provided for @prayerFajr.
  ///
  /// In fr, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In fr, this message translates to:
  /// **'Shourouq'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In fr, this message translates to:
  /// **'Dhohr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In fr, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In fr, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In fr, this message translates to:
  /// **'Icha'**
  String get prayerIsha;

  /// No description provided for @nextPrayerIn.
  ///
  /// In fr, this message translates to:
  /// **'{prayer} dans'**
  String nextPrayerIn(String prayer);

  /// No description provided for @currentPrayerLabel.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get currentPrayerLabel;

  /// No description provided for @monthlyCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier du mois'**
  String get monthlyCalendar;

  /// No description provided for @previousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get nextMonth;

  /// No description provided for @dayColumn.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get dayColumn;

  /// No description provided for @timesShownIn.
  ///
  /// In fr, this message translates to:
  /// **'Heures locales de {place} ({timezone})'**
  String timesShownIn(String place, String timezone);

  /// No description provided for @methodUsed.
  ///
  /// In fr, this message translates to:
  /// **'Méthode : {method}'**
  String methodUsed(String method);

  /// No description provided for @qiblaTitle.
  ///
  /// In fr, this message translates to:
  /// **'Direction de la Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaBearing.
  ///
  /// In fr, this message translates to:
  /// **'Qibla : {degrees}° depuis le nord'**
  String qiblaBearing(String degrees);

  /// No description provided for @distanceToMecca.
  ///
  /// In fr, this message translates to:
  /// **'{km} km de La Mecque'**
  String distanceToMecca(String km);

  /// No description provided for @qiblaAligned.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes face à la Qibla'**
  String get qiblaAligned;

  /// No description provided for @turnRight.
  ///
  /// In fr, this message translates to:
  /// **'Tournez de {degrees}° vers la droite'**
  String turnRight(String degrees);

  /// No description provided for @turnLeft.
  ///
  /// In fr, this message translates to:
  /// **'Tournez de {degrees}° vers la gauche'**
  String turnLeft(String degrees);

  /// No description provided for @holdFlat.
  ///
  /// In fr, this message translates to:
  /// **'Tenez le téléphone à plat, écran vers le haut.'**
  String get holdFlat;

  /// No description provided for @compassAccuracy.
  ///
  /// In fr, this message translates to:
  /// **'Précision de la boussole : {level}'**
  String compassAccuracy(String level);

  /// No description provided for @accuracyHigh.
  ///
  /// In fr, this message translates to:
  /// **'bonne'**
  String get accuracyHigh;

  /// No description provided for @accuracyMedium.
  ///
  /// In fr, this message translates to:
  /// **'moyenne'**
  String get accuracyMedium;

  /// No description provided for @accuracyLow.
  ///
  /// In fr, this message translates to:
  /// **'faible'**
  String get accuracyLow;

  /// No description provided for @accuracyUnreliable.
  ///
  /// In fr, this message translates to:
  /// **'non fiable'**
  String get accuracyUnreliable;

  /// No description provided for @accuracyUnknown.
  ///
  /// In fr, this message translates to:
  /// **'inconnue'**
  String get accuracyUnknown;

  /// No description provided for @calibrate.
  ///
  /// In fr, this message translates to:
  /// **'Calibrer'**
  String get calibrate;

  /// No description provided for @calibrationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Calibrer la boussole'**
  String get calibrationTitle;

  /// No description provided for @calibrationStep1.
  ///
  /// In fr, this message translates to:
  /// **'Tenez le téléphone devant vous et dessinez plusieurs fois un « 8 » dans l\'air, en tournant le poignet.'**
  String get calibrationStep1;

  /// No description provided for @calibrationStep2.
  ///
  /// In fr, this message translates to:
  /// **'Éloignez-vous des objets métalliques ou magnétiques : ordinateur, haut-parleur, voiture, étui aimanté, poutres en acier.'**
  String get calibrationStep2;

  /// No description provided for @calibrationStep3.
  ///
  /// In fr, this message translates to:
  /// **'Retirez l\'étui du téléphone s\'il contient un aimant.'**
  String get calibrationStep3;

  /// No description provided for @calibrationStep4.
  ///
  /// In fr, this message translates to:
  /// **'Posez ensuite le téléphone à plat et attendez quelques secondes.'**
  String get calibrationStep4;

  /// No description provided for @interferenceWarning.
  ///
  /// In fr, this message translates to:
  /// **'Perturbation magnétique détectée : éloignez-vous des objets métalliques.'**
  String get interferenceWarning;

  /// No description provided for @lowAccuracyWarning.
  ///
  /// In fr, this message translates to:
  /// **'La boussole est peu précise. Calibrez-la avant de vous fier à la direction.'**
  String get lowAccuracyWarning;

  /// No description provided for @compassUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun capteur de boussole n\'est disponible sur cet appareil. Utilisez la carte.'**
  String get compassUnavailable;

  /// No description provided for @declinationInfo.
  ///
  /// In fr, this message translates to:
  /// **'Déclinaison magnétique corrigée : {degrees}°'**
  String declinationInfo(String degrees);

  /// No description provided for @openQiblaMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get openQiblaMap;

  /// No description provided for @qiblaMapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qibla sur la carte'**
  String get qiblaMapTitle;

  /// No description provided for @qiblaMapExplanation.
  ///
  /// In fr, this message translates to:
  /// **'La ligne relie votre position à la Kaaba par le plus court chemin. Repérez un bâtiment ou une rue dans cette direction.'**
  String get qiblaMapExplanation;

  /// No description provided for @qiblaMapPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'La carte télécharge des tuiles OpenStreetMap : le serveur de cartes voit la zone affichée.'**
  String get qiblaMapPrivacy;

  /// No description provided for @kaaba.
  ///
  /// In fr, this message translates to:
  /// **'Kaaba'**
  String get kaaba;

  /// No description provided for @yourPosition.
  ///
  /// In fr, this message translates to:
  /// **'Votre position'**
  String get yourPosition;

  /// No description provided for @compassDialLabel.
  ///
  /// In fr, this message translates to:
  /// **'Boussole. Le téléphone pointe à {heading}°. La Qibla est à {qibla}°.'**
  String compassDialLabel(String heading, String qibla);

  /// No description provided for @cardinalN.
  ///
  /// In fr, this message translates to:
  /// **'N'**
  String get cardinalN;

  /// No description provided for @cardinalE.
  ///
  /// In fr, this message translates to:
  /// **'E'**
  String get cardinalE;

  /// No description provided for @cardinalS.
  ///
  /// In fr, this message translates to:
  /// **'S'**
  String get cardinalS;

  /// No description provided for @cardinalW.
  ///
  /// In fr, this message translates to:
  /// **'O'**
  String get cardinalW;

  /// No description provided for @learnTitle.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre la prière'**
  String get learnTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get sectionAppearance;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageSystem;

  /// No description provided for @textSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSize;

  /// No description provided for @textSizeNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In fr, this message translates to:
  /// **'Très grande'**
  String get textSizeExtraLarge;

  /// No description provided for @sectionCalculation.
  ///
  /// In fr, this message translates to:
  /// **'Calcul des horaires'**
  String get sectionCalculation;

  /// No description provided for @calculationMethod.
  ///
  /// In fr, this message translates to:
  /// **'Méthode de calcul'**
  String get calculationMethod;

  /// No description provided for @methodAuto.
  ///
  /// In fr, this message translates to:
  /// **'Automatique selon le pays'**
  String get methodAuto;

  /// No description provided for @methodAutoCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Automatique : {method}'**
  String methodAutoCurrent(String method);

  /// No description provided for @methodMwl.
  ///
  /// In fr, this message translates to:
  /// **'Ligue islamique mondiale'**
  String get methodMwl;

  /// No description provided for @methodIsna.
  ///
  /// In fr, this message translates to:
  /// **'ISNA (Amérique du Nord)'**
  String get methodIsna;

  /// No description provided for @methodEgypt.
  ///
  /// In fr, this message translates to:
  /// **'Autorité égyptienne'**
  String get methodEgypt;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In fr, this message translates to:
  /// **'Umm al-Qura (La Mecque)'**
  String get methodUmmAlQura;

  /// No description provided for @methodKarachi.
  ///
  /// In fr, this message translates to:
  /// **'Université de Karachi'**
  String get methodKarachi;

  /// No description provided for @methodUoif.
  ///
  /// In fr, this message translates to:
  /// **'UOIF (France, 12°)'**
  String get methodUoif;

  /// No description provided for @methodDiyanet.
  ///
  /// In fr, this message translates to:
  /// **'Diyanet (Turquie)'**
  String get methodDiyanet;

  /// No description provided for @methodGulf.
  ///
  /// In fr, this message translates to:
  /// **'Région du Golfe'**
  String get methodGulf;

  /// No description provided for @methodKuwait.
  ///
  /// In fr, this message translates to:
  /// **'Koweït'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In fr, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In fr, this message translates to:
  /// **'Singapour / Asie du Sud-Est'**
  String get methodSingapore;

  /// No description provided for @methodMoonsighting.
  ///
  /// In fr, this message translates to:
  /// **'Moonsighting Committee'**
  String get methodMoonsighting;

  /// No description provided for @methodCustom.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisée'**
  String get methodCustom;

  /// No description provided for @customAngles.
  ///
  /// In fr, this message translates to:
  /// **'Angles personnalisés'**
  String get customAngles;

  /// No description provided for @fajrAngle.
  ///
  /// In fr, this message translates to:
  /// **'Angle de Fajr : {degrees}°'**
  String fajrAngle(String degrees);

  /// No description provided for @ishaAngle.
  ///
  /// In fr, this message translates to:
  /// **'Angle d\'Icha : {degrees}°'**
  String ishaAngle(String degrees);

  /// No description provided for @asrMadhab.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de Asr'**
  String get asrMadhab;

  /// No description provided for @madhabStandard.
  ///
  /// In fr, this message translates to:
  /// **'Chaféite, malékite, hanbalite'**
  String get madhabStandard;

  /// No description provided for @madhabHanafi.
  ///
  /// In fr, this message translates to:
  /// **'Hanafite'**
  String get madhabHanafi;

  /// No description provided for @highLatitudeRule.
  ///
  /// In fr, this message translates to:
  /// **'Hautes latitudes'**
  String get highLatitudeRule;

  /// No description provided for @highLatitudeAuto.
  ///
  /// In fr, this message translates to:
  /// **'Automatique (recommandé)'**
  String get highLatitudeAuto;

  /// No description provided for @highLatitudeMiddle.
  ///
  /// In fr, this message translates to:
  /// **'Milieu de la nuit'**
  String get highLatitudeMiddle;

  /// No description provided for @highLatitudeSeventh.
  ///
  /// In fr, this message translates to:
  /// **'Septième de la nuit'**
  String get highLatitudeSeventh;

  /// No description provided for @highLatitudeAngle.
  ///
  /// In fr, this message translates to:
  /// **'Selon l\'angle'**
  String get highLatitudeAngle;

  /// No description provided for @adjustments.
  ///
  /// In fr, this message translates to:
  /// **'Ajustements manuels'**
  String get adjustments;

  /// No description provided for @adjustmentsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Décalez une prière de quelques minutes pour suivre votre mosquée.'**
  String get adjustmentsSubtitle;

  /// No description provided for @minutesValue.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(String minutes);

  /// No description provided for @hijriAdjustment.
  ///
  /// In fr, this message translates to:
  /// **'Décalage du calendrier hégirien'**
  String get hijriAdjustment;

  /// No description provided for @daysValue.
  ///
  /// In fr, this message translates to:
  /// **'{days} j'**
  String daysValue(String days);

  /// No description provided for @sectionPlaces.
  ///
  /// In fr, this message translates to:
  /// **'Lieux'**
  String get sectionPlaces;

  /// No description provided for @sectionAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get sectionAbout;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @dataSources.
  ///
  /// In fr, this message translates to:
  /// **'Sources des données'**
  String get dataSources;

  /// No description provided for @dataSourcesBody.
  ///
  /// In fr, this message translates to:
  /// **'Villes : GeoNames (CC BY 4.0). Horaires : bibliothèque Adhan. Calendrier hégirien : Umm al-Qura. Déclinaison magnétique : modèle WMM-2025 (NOAA/BGS). Carte : © contributeurs OpenStreetMap.'**
  String get dataSourcesBody;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette application ne contient ni publicité ni traceur, et ne crée aucun compte.\n\n• Position : utilisée uniquement sur votre téléphone pour calculer les horaires et la direction de la Qibla. Elle n\'est jamais envoyée à un serveur.\n• Données enregistrées : vos réglages et vos villes favorites restent sur l\'appareil. Désinstaller l\'application les supprime.\n• Carte de la Qibla : si vous l\'ouvrez, les images de la carte sont téléchargées depuis les serveurs d\'OpenStreetMap, qui reçoivent donc la zone affichée et votre adresse IP, comme pour tout site web.\n• Version web, notifications application fermée : si vous les activez, l\'heure, le titre et le texte de vos prochaines alertes sont envoyés à notre serveur de notifications (Cloudflare), avec l\'adresse de notification de votre navigateur. Jamais votre position. Désactiver les notifications vide cette liste.\n• Aucune autre connexion à Internet n\'est nécessaire : horaires, villes et boussole fonctionnent hors ligne.'**
  String get privacyPolicyBody;

  /// No description provided for @notifPrayerBody.
  ///
  /// In fr, this message translates to:
  /// **'C\'est l\'heure de la prière de {prayer} ({place}).'**
  String notifPrayerBody(String prayer, String place);

  /// No description provided for @notifSunriseBody.
  ///
  /// In fr, this message translates to:
  /// **'Lever du soleil à {place} : fin du temps de Fajr.'**
  String notifSunriseBody(String place);

  /// No description provided for @notifReminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'{prayer} dans {minutes} min'**
  String notifReminderTitle(String prayer, String minutes);

  /// No description provided for @notifReminderBody.
  ///
  /// In fr, this message translates to:
  /// **'La prière de {prayer} est à {time}.'**
  String notifReminderBody(String prayer, String time);

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications et Adhan'**
  String get notificationsTitle;

  /// No description provided for @notificationsEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer les notifications'**
  String get notificationsEnable;

  /// No description provided for @notificationsEnableSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Une alerte à l\'heure de chaque prière, même quand l\'application est fermée.'**
  String get notificationsEnableSubtitle;

  /// No description provided for @notificationsPerPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prières'**
  String get notificationsPerPrayer;

  /// No description provided for @notificationSound.
  ///
  /// In fr, this message translates to:
  /// **'Son'**
  String get notificationSound;

  /// No description provided for @soundSystem.
  ///
  /// In fr, this message translates to:
  /// **'Son du téléphone'**
  String get soundSystem;

  /// No description provided for @soundBeep.
  ///
  /// In fr, this message translates to:
  /// **'Bip'**
  String get soundBeep;

  /// No description provided for @soundSilent.
  ///
  /// In fr, this message translates to:
  /// **'Silencieux'**
  String get soundSilent;

  /// No description provided for @soundAdhanMakkah.
  ///
  /// In fr, this message translates to:
  /// **'Adhan de La Mecque'**
  String get soundAdhanMakkah;

  /// No description provided for @soundAdhanMadinah.
  ///
  /// In fr, this message translates to:
  /// **'Adhan de Médine'**
  String get soundAdhanMadinah;

  /// No description provided for @soundAdhanFajr.
  ///
  /// In fr, this message translates to:
  /// **'Adhan de Fajr'**
  String get soundAdhanFajr;

  /// No description provided for @reminderBefore.
  ///
  /// In fr, this message translates to:
  /// **'Rappel avant la prière'**
  String get reminderBefore;

  /// No description provided for @reminderNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get reminderNone;

  /// No description provided for @bypassDnd.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer le mode Ne pas déranger'**
  String get bypassDnd;

  /// No description provided for @bypassDndSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'L\'alerte sonne même en mode Ne pas déranger (autorisation Android nécessaire).'**
  String get bypassDndSubtitle;

  /// No description provided for @testNotification.
  ///
  /// In fr, this message translates to:
  /// **'Tester la notification'**
  String get testNotification;

  /// No description provided for @testNotificationBody.
  ///
  /// In fr, this message translates to:
  /// **'Voici le son choisi pour {prayer}.'**
  String testNotificationBody(String prayer);

  /// No description provided for @permissionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisations'**
  String get permissionsTitle;

  /// No description provided for @permissionNotificationsMissing.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont bloquées. Autorisez-les pour recevoir les alertes.'**
  String get permissionNotificationsMissing;

  /// No description provided for @permissionExactMissing.
  ///
  /// In fr, this message translates to:
  /// **'Les alarmes exactes ne sont pas autorisées : les alertes peuvent arriver avec quelques minutes de retard.'**
  String get permissionExactMissing;

  /// No description provided for @permissionBatteryMissing.
  ///
  /// In fr, this message translates to:
  /// **'L\'optimisation de la batterie peut retarder les alertes. Désactivez-la pour cette application.'**
  String get permissionBatteryMissing;

  /// No description provided for @permissionDndMissing.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès au mode Ne pas déranger n\'est pas accordé.'**
  String get permissionDndMissing;

  /// No description provided for @allow.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get allow;

  /// No description provided for @adhanNotBundled.
  ///
  /// In fr, this message translates to:
  /// **'Aucun Adhan n\'est encore intégré à cette version : le bip est utilisé par défaut.'**
  String get adhanNotBundled;

  /// No description provided for @iosSoundLimit.
  ///
  /// In fr, this message translates to:
  /// **'Sur iPhone, un son de notification dure 30 secondes au maximum.'**
  String get iosSoundLimit;

  /// No description provided for @notificationsScheduledInfo.
  ///
  /// In fr, this message translates to:
  /// **'Les alertes des 7 prochains jours sont programmées et mises à jour automatiquement.'**
  String get notificationsScheduledInfo;

  /// No description provided for @learnProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} leçon(s) terminée(s) sur {total}'**
  String learnProgress(String done, String total);

  /// No description provided for @learnReviewPending.
  ///
  /// In fr, this message translates to:
  /// **'Contenu en attente de relecture par une personne qualifiée. En cas de doute, demandez conseil à un imam.'**
  String get learnReviewPending;

  /// No description provided for @learnLessons.
  ///
  /// In fr, this message translates to:
  /// **'Leçons'**
  String get learnLessons;

  /// No description provided for @guidedPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prière guidée'**
  String get guidedPrayer;

  /// No description provided for @guidedPrayerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivez une prière position par position, à votre rythme.'**
  String get guidedPrayerSubtitle;

  /// No description provided for @guidedTimesDone.
  ///
  /// In fr, this message translates to:
  /// **'Faite {count} fois'**
  String guidedTimesDone(String count);

  /// No description provided for @rakaatCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} rak\'at'**
  String rakaatCount(String count);

  /// No description provided for @rakaaProgress.
  ///
  /// In fr, this message translates to:
  /// **'Rak\'a {current} sur {total}'**
  String rakaaProgress(String current, String total);

  /// No description provided for @stepProgress.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String stepProgress(String current, String total);

  /// No description provided for @recitationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Invocations de la prière'**
  String get recitationsTitle;

  /// No description provided for @recitationsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Texte arabe, transcription et traduction.'**
  String get recitationsSubtitle;

  /// No description provided for @previous.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get finish;

  /// No description provided for @lessonCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Leçon terminée'**
  String get lessonCompleted;

  /// No description provided for @guidedCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Prière terminée'**
  String get guidedCompleted;

  /// No description provided for @recitedAloud.
  ///
  /// In fr, this message translates to:
  /// **'À voix haute'**
  String get recitedAloud;

  /// No description provided for @recitedSilently.
  ///
  /// In fr, this message translates to:
  /// **'À voix basse'**
  String get recitedSilently;

  /// No description provided for @sourcesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sources'**
  String get sourcesLabel;

  /// No description provided for @sourceQuran.
  ///
  /// In fr, this message translates to:
  /// **'Coran {ref}'**
  String sourceQuran(String ref);

  /// No description provided for @sourceBukhari.
  ///
  /// In fr, this message translates to:
  /// **'Sahih al-Bukhari, n° {ref}'**
  String sourceBukhari(String ref);

  /// No description provided for @sourceMuslim.
  ///
  /// In fr, this message translates to:
  /// **'Sahih Muslim, n° {ref}'**
  String sourceMuslim(String ref);

  /// No description provided for @sourceAbuDawud.
  ///
  /// In fr, this message translates to:
  /// **'Sunan Abi Dawud, n° {ref}'**
  String sourceAbuDawud(String ref);

  /// No description provided for @sourceConsensus.
  ///
  /// In fr, this message translates to:
  /// **'Consensus des savants (ijmâ\')'**
  String get sourceConsensus;

  /// No description provided for @postureStanding.
  ///
  /// In fr, this message translates to:
  /// **'Debout'**
  String get postureStanding;

  /// No description provided for @postureTakbir.
  ///
  /// In fr, this message translates to:
  /// **'Debout, mains levées'**
  String get postureTakbir;

  /// No description provided for @postureBowing.
  ///
  /// In fr, this message translates to:
  /// **'Inclinaison'**
  String get postureBowing;

  /// No description provided for @postureProstrating.
  ///
  /// In fr, this message translates to:
  /// **'Prosternation'**
  String get postureProstrating;

  /// No description provided for @postureSitting.
  ///
  /// In fr, this message translates to:
  /// **'Assis'**
  String get postureSitting;

  /// No description provided for @postureSalam.
  ///
  /// In fr, this message translates to:
  /// **'Assis, la tête tournée'**
  String get postureSalam;

  /// No description provided for @learnContentError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le contenu.'**
  String get learnContentError;

  /// No description provided for @resetProgress.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la progression'**
  String get resetProgress;

  /// No description provided for @hijriColumn.
  ///
  /// In fr, this message translates to:
  /// **'Hégire'**
  String get hijriColumn;

  /// No description provided for @exportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF'**
  String get exportPdf;

  /// No description provided for @pdfShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager ou enregistrer'**
  String get pdfShare;

  /// No description provided for @pdfPrint.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get pdfPrint;

  /// No description provided for @pdfError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer le PDF.'**
  String get pdfError;

  /// No description provided for @pdfFooter.
  ///
  /// In fr, this message translates to:
  /// **'Horaires calculés sur le téléphone par l\'application Heures de prière. En cas de doute, référez-vous à votre mosquée.'**
  String get pdfFooter;

  /// No description provided for @pdfGenerated.
  ///
  /// In fr, this message translates to:
  /// **'Créé le {date}'**
  String pdfGenerated(String date);

  /// No description provided for @timeZoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fuseau horaire'**
  String get timeZoneLabel;

  /// No description provided for @widgetNextPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine prière'**
  String get widgetNextPrayer;

  /// No description provided for @widgetStale.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez l\'application pour mettre à jour les horaires.'**
  String get widgetStale;

  /// No description provided for @compassEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer la boussole'**
  String get compassEnable;

  /// No description provided for @compassPermissionInfo.
  ///
  /// In fr, this message translates to:
  /// **'Pour utiliser la boussole, autorisez l’accès aux capteurs de mouvement et d’orientation du téléphone.'**
  String get compassPermissionInfo;

  /// No description provided for @compassPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'L’accès aux capteurs a été refusé. Fermez puis rouvrez l’application et acceptez la demande, ou utilisez la carte.'**
  String get compassPermissionDenied;

  /// No description provided for @compassHeadingLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get compassHeadingLabel;

  /// No description provided for @compassQiblaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Qibla'**
  String get compassQiblaLabel;

  /// No description provided for @compassDeltaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Écart'**
  String get compassDeltaLabel;

  /// No description provided for @compassPoints.
  ///
  /// In fr, this message translates to:
  /// **'N,NE,E,SE,S,SO,O,NO'**
  String get compassPoints;

  /// No description provided for @mapFollowCompass.
  ///
  /// In fr, this message translates to:
  /// **'Orienter la carte avec la boussole'**
  String get mapFollowCompass;

  /// No description provided for @mapPrecisePosition.
  ///
  /// In fr, this message translates to:
  /// **'Ma position exacte'**
  String get mapPrecisePosition;

  /// No description provided for @mapFromGps.
  ///
  /// In fr, this message translates to:
  /// **'Ligne tracée depuis votre position GPS exacte.'**
  String get mapFromGps;

  /// No description provided for @mapFromCity.
  ///
  /// In fr, this message translates to:
  /// **'Ligne tracée depuis le centre de {city}. Touchez « Ma position exacte » pour plus de précision.'**
  String mapFromCity(String city);

  /// No description provided for @navShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get navShare;

  /// No description provided for @shareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Partager l’application'**
  String get shareTitle;

  /// No description provided for @shareSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Faites scanner ce code avec l’appareil photo d’un téléphone pour ouvrir l’application.'**
  String get shareSubtitle;

  /// No description provided for @shareCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get shareCopy;

  /// No description provided for @shareCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get shareCopied;

  /// No description provided for @shareButton.
  ///
  /// In fr, this message translates to:
  /// **'Partager le lien'**
  String get shareButton;

  /// No description provided for @shareInstallHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour l’installer : sur iPhone, Safari › Partager › Sur l’écran d’accueil ; sur Android, Chrome › ⋮ › Installer l’application.'**
  String get shareInstallHint;

  /// No description provided for @shareMessage.
  ///
  /// In fr, this message translates to:
  /// **'Heures de prière, Qibla et apprentissage de la prière, sans publicité : {url}'**
  String shareMessage(String url);

  /// No description provided for @soundAdhan.
  ///
  /// In fr, this message translates to:
  /// **'Adhan'**
  String get soundAdhan;

  /// No description provided for @alertStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get alertStop;

  /// No description provided for @adhanCredit.
  ///
  /// In fr, this message translates to:
  /// **'Adhan : enregistrement d’Atcovi (Wikimedia Commons), licence CC BY-SA 4.0.'**
  String get adhanCredit;

  /// No description provided for @notificationsWebInfo.
  ///
  /// In fr, this message translates to:
  /// **'Version web : application ouverte, l’Adhan se joue à l’heure de la prière (touchez l’écran une fois après l’ouverture pour autoriser le son). Application fermée, une notification arrive avec le son du téléphone si les notifications « application fermée » sont activées ci-dessus ; touchez-la pour écouter l’Adhan.'**
  String get notificationsWebInfo;

  /// No description provided for @notificationsEnableSubtitleWeb.
  ///
  /// In fr, this message translates to:
  /// **'Adhan à l’heure de chaque prière, et notification même application fermée.'**
  String get notificationsEnableSubtitleWeb;

  /// No description provided for @pushTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications application fermée'**
  String get pushTitle;

  /// No description provided for @pushActive.
  ///
  /// In fr, this message translates to:
  /// **'Activées sur cet appareil : une notification arrive à l’heure de chaque prière, même application fermée.'**
  String get pushActive;

  /// No description provided for @pushInactive.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore activées sur cet appareil.'**
  String get pushInactive;

  /// No description provided for @pushNeedsHomeScreen.
  ///
  /// In fr, this message translates to:
  /// **'Sur iPhone : ajoutez d’abord l’application à l’écran d’accueil (bouton Partager → « Sur l’écran d’accueil », iOS 16.4 ou plus), puis ouvrez-la depuis son icône.'**
  String get pushNeedsHomeScreen;

  /// No description provided for @pushDenied.
  ///
  /// In fr, this message translates to:
  /// **'Notifications refusées : autorisez-les dans les réglages du téléphone (Réglages → Notifications → Prière).'**
  String get pushDenied;

  /// No description provided for @pushUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Ce navigateur ne permet pas les notifications application fermée.'**
  String get pushUnsupported;

  /// No description provided for @pushNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Serveur de notifications pas encore installé : les alertes sonnent seulement application ouverte.'**
  String get pushNotConfigured;

  /// No description provided for @pushError.
  ///
  /// In fr, this message translates to:
  /// **'Serveur de notifications injoignable. Vérifiez la connexion puis réessayez.'**
  String get pushError;

  /// No description provided for @pushEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get pushEnable;

  /// No description provided for @pushRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get pushRetry;

  /// No description provided for @adhanOffer.
  ///
  /// In fr, this message translates to:
  /// **'C’est l’heure de la prière.'**
  String get adhanOffer;

  /// No description provided for @adhanPlay.
  ///
  /// In fr, this message translates to:
  /// **'Écouter l’Adhan'**
  String get adhanPlay;

  /// No description provided for @adhanTapToPlay.
  ///
  /// In fr, this message translates to:
  /// **'Touchez l’écran pour écouter l’Adhan'**
  String get adhanTapToPlay;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
