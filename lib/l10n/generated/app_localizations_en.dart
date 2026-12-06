// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Prayer Times';

  @override
  String get navTimes => 'Times';

  @override
  String get navQibla => 'Qibla';

  @override
  String get navLearn => 'Learn';

  @override
  String get navSettings => 'Settings';

  @override
  String get onboardingTitle => 'Welcome';

  @override
  String get onboardingSubtitle =>
      'To calculate prayer times and the Qibla direction, the app needs to know your city.';

  @override
  String get locateMe => 'Locate me automatically';

  @override
  String get locateMeExplanation =>
      'Your location is only used for calculations on your phone. It is never sent to a server.';

  @override
  String get chooseManually => 'Choose manually';

  @override
  String get locating => 'Locating…';

  @override
  String get gpsServiceDisabled =>
      'Location services are turned off on this phone.';

  @override
  String get gpsDenied => 'Location permission was denied.';

  @override
  String get gpsDeniedForever =>
      'Location is blocked for this app. You can allow it in the phone settings.';

  @override
  String get gpsTimeout =>
      'Could not get your position. Try again outdoors or near a window.';

  @override
  String get gpsError => 'An error occurred while locating.';

  @override
  String get gpsDeniedBrowser =>
      'The browser cannot access your location. On iPhone: Settings › Privacy & Security › Location Services › Safari Websites › “While Using the App”. On Android: allow location for this site in Chrome. You can also choose your city manually.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get retry => 'Try again';

  @override
  String get chooseCountry => 'Choose a country';

  @override
  String get searchCountry => 'Search for a country';

  @override
  String get chooseCity => 'Choose a city';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get searchCityAllCountries => 'Search for a city worldwide';

  @override
  String get noResults => 'No results';

  @override
  String get myPlaces => 'My places';

  @override
  String get addPlace => 'Add a city';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get removePlace => 'Remove';

  @override
  String removePlaceConfirm(String place) {
    return 'Remove $place from your places?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get currentPlace => 'Current place';

  @override
  String get detectedByGps => 'Detected by GPS';

  @override
  String get autoUpdateLocation => 'Update location automatically';

  @override
  String get autoUpdateLocationSubtitle =>
      'When you travel, the city is updated when you open the app.';

  @override
  String get changePlace => 'Change place';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer in';
  }

  @override
  String get currentPrayerLabel => 'Now';

  @override
  String get monthlyCalendar => 'Monthly calendar';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get dayColumn => 'Day';

  @override
  String timesShownIn(String place, String timezone) {
    return 'Local times for $place ($timezone)';
  }

  @override
  String methodUsed(String method) {
    return 'Method: $method';
  }

  @override
  String get qiblaTitle => 'Qibla direction';

  @override
  String qiblaBearing(String degrees) {
    return 'Qibla: $degrees° from north';
  }

  @override
  String distanceToMecca(String km) {
    return '$km km from Makkah';
  }

  @override
  String get qiblaAligned => 'You are facing the Qibla';

  @override
  String turnRight(String degrees) {
    return 'Turn $degrees° to the right';
  }

  @override
  String turnLeft(String degrees) {
    return 'Turn $degrees° to the left';
  }

  @override
  String get holdFlat => 'Hold the phone flat, screen facing up.';

  @override
  String compassAccuracy(String level) {
    return 'Compass accuracy: $level';
  }

  @override
  String get accuracyHigh => 'good';

  @override
  String get accuracyMedium => 'medium';

  @override
  String get accuracyLow => 'low';

  @override
  String get accuracyUnreliable => 'unreliable';

  @override
  String get accuracyUnknown => 'unknown';

  @override
  String get calibrate => 'Calibrate';

  @override
  String get calibrationTitle => 'Calibrate the compass';

  @override
  String get calibrationStep1 =>
      'Hold the phone in front of you and draw a figure 8 in the air several times, rotating your wrist.';

  @override
  String get calibrationStep2 =>
      'Move away from metal or magnetic objects: computer, speaker, car, magnetic case, steel beams.';

  @override
  String get calibrationStep3 =>
      'Remove the phone case if it contains a magnet.';

  @override
  String get calibrationStep4 =>
      'Then lay the phone flat and wait a few seconds.';

  @override
  String get interferenceWarning =>
      'Magnetic interference detected: move away from metal objects.';

  @override
  String get lowAccuracyWarning =>
      'The compass is not accurate. Calibrate it before relying on the direction.';

  @override
  String get compassUnavailable =>
      'No compass sensor is available on this device. Use the map.';

  @override
  String declinationInfo(String degrees) {
    return 'Magnetic declination corrected: $degrees°';
  }

  @override
  String get openQiblaMap => 'Show on map';

  @override
  String get qiblaMapTitle => 'Qibla on the map';

  @override
  String get qiblaMapExplanation =>
      'The line connects your position to the Kaaba along the shortest path. Spot a building or street in that direction.';

  @override
  String get qiblaMapPrivacy =>
      'The map downloads OpenStreetMap tiles: the map server sees the area displayed.';

  @override
  String get kaaba => 'Kaaba';

  @override
  String get yourPosition => 'Your position';

  @override
  String compassDialLabel(String heading, String qibla) {
    return 'Compass. The phone points to $heading°. The Qibla is at $qibla°.';
  }

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'W';

  @override
  String get learnTitle => 'Learn the prayer';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get sectionCalculation => 'Prayer time calculation';

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get methodAuto => 'Automatic by country';

  @override
  String methodAutoCurrent(String method) {
    return 'Automatic: $method';
  }

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodIsna => 'ISNA (North America)';

  @override
  String get methodEgypt => 'Egyptian General Authority';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Makkah)';

  @override
  String get methodKarachi => 'University of Karachi';

  @override
  String get methodUoif => 'UOIF (France, 12°)';

  @override
  String get methodDiyanet => 'Diyanet (Turkey)';

  @override
  String get methodGulf => 'Gulf region';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore / Southeast Asia';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodCustom => 'Custom';

  @override
  String get customAngles => 'Custom angles';

  @override
  String fajrAngle(String degrees) {
    return 'Fajr angle: $degrees°';
  }

  @override
  String ishaAngle(String degrees) {
    return 'Isha angle: $degrees°';
  }

  @override
  String get asrMadhab => 'Asr calculation';

  @override
  String get madhabStandard => 'Shafi\'i, Maliki, Hanbali';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get highLatitudeRule => 'High latitudes';

  @override
  String get highLatitudeAuto => 'Automatic (recommended)';

  @override
  String get highLatitudeMiddle => 'Middle of the night';

  @override
  String get highLatitudeSeventh => 'Seventh of the night';

  @override
  String get highLatitudeAngle => 'Angle based';

  @override
  String get adjustments => 'Manual adjustments';

  @override
  String get adjustmentsSubtitle =>
      'Shift a prayer by a few minutes to match your mosque.';

  @override
  String minutesValue(String minutes) {
    return '$minutes min';
  }

  @override
  String get hijriAdjustment => 'Hijri calendar adjustment';

  @override
  String daysValue(String days) {
    return '$days d';
  }

  @override
  String get sectionPlaces => 'Places';

  @override
  String get sectionAbout => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get dataSources => 'Data sources';

  @override
  String get dataSourcesBody =>
      'Cities: GeoNames (CC BY 4.0). Prayer times: Adhan library. Hijri calendar: Umm al-Qura. Magnetic declination: WMM-2025 model (NOAA/BGS). Map: © OpenStreetMap contributors.';

  @override
  String get privacyPolicyBody =>
      'This app contains no ads and no trackers, and requires no account.\n\n• Location: used only on your phone to calculate prayer times and the Qibla direction. It is never sent to any server.\n• Stored data: your settings and favourite cities stay on the device. Uninstalling the app deletes them.\n• Qibla map: if you open it, map images are downloaded from OpenStreetMap servers, which therefore receive the area displayed and your IP address, like any website.\n• Web version, notifications when the app is closed: if you enable them, the time, title and text of your upcoming alerts are sent to our notification server (Cloudflare), with your browser\'s push address. Never your location. Turning notifications off empties this list.\n• No other Internet connection is needed: times, cities and compass work offline.';

  @override
  String notifPrayerBody(String prayer, String place) {
    return 'It is time for $prayer prayer ($place).';
  }

  @override
  String notifSunriseBody(String place) {
    return 'Sunrise in $place: the time for Fajr has ended.';
  }

  @override
  String notifReminderTitle(String prayer, String minutes) {
    return '$prayer in $minutes min';
  }

  @override
  String notifReminderBody(String prayer, String time) {
    return '$prayer prayer is at $time.';
  }

  @override
  String get notificationsTitle => 'Notifications and Adhan';

  @override
  String get notificationsEnable => 'Enable notifications';

  @override
  String get notificationsEnableSubtitle =>
      'An alert at each prayer time, even when the app is closed.';

  @override
  String get notificationsPerPrayer => 'Prayers';

  @override
  String get notificationSound => 'Sound';

  @override
  String get soundSystem => 'Phone sound';

  @override
  String get soundBeep => 'Beep';

  @override
  String get soundSilent => 'Silent';

  @override
  String get soundAdhanMakkah => 'Adhan of Makkah';

  @override
  String get soundAdhanMadinah => 'Adhan of Madinah';

  @override
  String get soundAdhanFajr => 'Fajr Adhan';

  @override
  String get reminderBefore => 'Reminder before prayer';

  @override
  String get reminderNone => 'None';

  @override
  String get bypassDnd => 'Override Do Not Disturb';

  @override
  String get bypassDndSubtitle =>
      'The alert sounds even in Do Not Disturb mode (Android permission required).';

  @override
  String get testNotification => 'Test notification';

  @override
  String testNotificationBody(String prayer) {
    return 'This is the sound chosen for $prayer.';
  }

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String get permissionNotificationsMissing =>
      'Notifications are blocked. Allow them to receive alerts.';

  @override
  String get permissionExactMissing =>
      'Exact alarms are not allowed: alerts may arrive a few minutes late.';

  @override
  String get permissionBatteryMissing =>
      'Battery optimisation may delay alerts. Turn it off for this app.';

  @override
  String get permissionDndMissing =>
      'Do Not Disturb access has not been granted.';

  @override
  String get allow => 'Allow';

  @override
  String get adhanNotBundled =>
      'No Adhan is included in this version yet: the beep is used by default.';

  @override
  String get iosSoundLimit =>
      'On iPhone, a notification sound lasts 30 seconds at most.';

  @override
  String get notificationsScheduledInfo =>
      'Alerts for the next 7 days are scheduled and updated automatically.';

  @override
  String learnProgress(String done, String total) {
    return '$done of $total lessons completed';
  }

  @override
  String get learnReviewPending =>
      'This content is awaiting review by a qualified person. If in doubt, ask an imam.';

  @override
  String get learnLessons => 'Lessons';

  @override
  String get guidedPrayer => 'Guided prayer';

  @override
  String get guidedPrayerSubtitle =>
      'Follow a prayer position by position, at your own pace.';

  @override
  String guidedTimesDone(String count) {
    return 'Done $count times';
  }

  @override
  String rakaatCount(String count) {
    return '$count rak\'at';
  }

  @override
  String rakaaProgress(String current, String total) {
    return 'Rak\'a $current of $total';
  }

  @override
  String stepProgress(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get recitationsTitle => 'Prayer recitations';

  @override
  String get recitationsSubtitle =>
      'Arabic text, transliteration and translation.';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get lessonCompleted => 'Lesson completed';

  @override
  String get guidedCompleted => 'Prayer completed';

  @override
  String get recitedAloud => 'Aloud';

  @override
  String get recitedSilently => 'Silently';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String sourceQuran(String ref) {
    return 'Qur\'an $ref';
  }

  @override
  String sourceBukhari(String ref) {
    return 'Sahih al-Bukhari $ref';
  }

  @override
  String sourceMuslim(String ref) {
    return 'Sahih Muslim $ref';
  }

  @override
  String sourceAbuDawud(String ref) {
    return 'Sunan Abi Dawud $ref';
  }

  @override
  String get sourceConsensus => 'Scholarly consensus (ijma\')';

  @override
  String get postureStanding => 'Standing';

  @override
  String get postureTakbir => 'Standing, hands raised';

  @override
  String get postureBowing => 'Bowing';

  @override
  String get postureProstrating => 'Prostration';

  @override
  String get postureSitting => 'Sitting';

  @override
  String get postureSalam => 'Sitting, head turned';

  @override
  String get learnContentError => 'Could not load the content.';

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get hijriColumn => 'Hijri';

  @override
  String get exportPdf => 'Export as PDF';

  @override
  String get pdfShare => 'Share or save';

  @override
  String get pdfPrint => 'Print';

  @override
  String get pdfError => 'Could not create the PDF.';

  @override
  String get pdfFooter =>
      'Times calculated on the phone by the Prayer Times app. If in doubt, refer to your local mosque.';

  @override
  String pdfGenerated(String date) {
    return 'Created on $date';
  }

  @override
  String get timeZoneLabel => 'Time zone';

  @override
  String get widgetNextPrayer => 'Next prayer';

  @override
  String get widgetStale => 'Open the app to update the times.';

  @override
  String get compassEnable => 'Turn on the compass';

  @override
  String get compassPermissionInfo =>
      'To use the compass, allow access to the phone’s motion and orientation sensors.';

  @override
  String get compassPermissionDenied =>
      'Sensor access was denied. Close and reopen the app and accept the request, or use the map.';

  @override
  String get compassHeadingLabel => 'Phone';

  @override
  String get compassQiblaLabel => 'Qibla';

  @override
  String get compassDeltaLabel => 'Offset';

  @override
  String get compassPoints => 'N,NE,E,SE,S,SW,W,NW';

  @override
  String get mapFollowCompass => 'Rotate the map with the compass';

  @override
  String get mapPrecisePosition => 'My exact position';

  @override
  String get mapFromGps => 'Line drawn from your exact GPS position.';

  @override
  String mapFromCity(String city) {
    return 'Line drawn from the centre of $city. Tap “My exact position” for more precision.';
  }

  @override
  String get navShare => 'Share';

  @override
  String get shareTitle => 'Share the app';

  @override
  String get shareSubtitle =>
      'Scan this code with a phone camera to open the app.';

  @override
  String get shareCopy => 'Copy link';

  @override
  String get shareCopied => 'Link copied';

  @override
  String get shareButton => 'Share link';

  @override
  String get shareInstallHint =>
      'To install it: on iPhone, Safari › Share › Add to Home Screen; on Android, Chrome › ⋮ › Install app.';

  @override
  String shareMessage(String url) {
    return 'Prayer times, Qibla and learning to pray, with no ads: $url';
  }

  @override
  String get soundAdhan => 'Adhan';

  @override
  String get alertStop => 'Stop';

  @override
  String get adhanCredit =>
      'Adhan: recording by Atcovi (Wikimedia Commons), CC BY-SA 4.0 licence.';

  @override
  String get notificationsWebInfo =>
      'Web version: while the app is open, the Adhan plays at prayer time (tap the screen once after opening to allow sound). When the app is closed, a notification arrives with the phone’s sound if “app closed” notifications are enabled above; tap it to hear the Adhan.';

  @override
  String get notificationsEnableSubtitleWeb =>
      'Adhan at each prayer time, and a notification even when the app is closed.';

  @override
  String get pushTitle => 'Notifications when the app is closed';

  @override
  String get pushActive =>
      'Enabled on this device: a notification arrives at each prayer time, even when the app is closed.';

  @override
  String get pushInactive => 'Not enabled on this device yet.';

  @override
  String get pushNeedsHomeScreen =>
      'On iPhone: first add the app to the Home Screen (Share button → “Add to Home Screen”, iOS 16.4 or later), then open it from its icon.';

  @override
  String get pushDenied =>
      'Notifications blocked: allow them in the phone settings (Settings → Notifications → Prière).';

  @override
  String get pushUnsupported =>
      'This browser does not support notifications when the app is closed.';

  @override
  String get pushNotConfigured =>
      'Notification server not installed yet: alerts only play while the app is open.';

  @override
  String get pushError =>
      'Notification server unreachable. Check your connection and try again.';

  @override
  String get pushEnable => 'Enable';

  @override
  String get pushRetry => 'Retry';

  @override
  String get adhanOffer => 'It is time for prayer.';

  @override
  String get adhanPlay => 'Play the Adhan';

  @override
  String get adhanTapToPlay => 'Tap the screen to play the Adhan';
}
