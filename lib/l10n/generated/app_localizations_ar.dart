// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مواقيت الصلاة';

  @override
  String get navTimes => 'المواقيت';

  @override
  String get navQibla => 'القبلة';

  @override
  String get navLearn => 'تعلّم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get onboardingTitle => 'مرحبًا بك';

  @override
  String get onboardingSubtitle =>
      'لحساب مواقيت الصلاة واتجاه القبلة، يحتاج التطبيق إلى معرفة مدينتك.';

  @override
  String get locateMe => 'تحديد موقعي تلقائيًا';

  @override
  String get locateMeExplanation =>
      'يُستخدم موقعك للحسابات فقط على هاتفك، ولا يُرسل أبدًا إلى أي خادم.';

  @override
  String get chooseManually => 'الاختيار يدويًا';

  @override
  String get locating => 'جارٍ تحديد الموقع…';

  @override
  String get gpsServiceDisabled => 'خدمة الموقع متوقفة على الهاتف.';

  @override
  String get gpsDenied => 'تم رفض إذن الوصول إلى الموقع.';

  @override
  String get gpsDeniedForever =>
      'الوصول إلى الموقع محظور لهذا التطبيق. يمكنك السماح به من إعدادات الهاتف.';

  @override
  String get gpsTimeout =>
      'تعذّر الحصول على الموقع. حاول مجددًا في الخارج أو بالقرب من نافذة.';

  @override
  String get gpsError => 'حدث خطأ أثناء تحديد الموقع.';

  @override
  String get gpsDeniedBrowser =>
      'لا يمكن للمتصفح الوصول إلى موقعك. على iPhone: الإعدادات › الخصوصية والأمن › خدمات الموقع › مواقع Safari › «أثناء استخدام التطبيق». على Android: اسمح بالموقع لهذا الموقع في Chrome. يمكنك أيضًا اختيار مدينتك يدويًا.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get chooseCountry => 'اختر الدولة';

  @override
  String get searchCountry => 'ابحث عن دولة';

  @override
  String get chooseCity => 'اختر المدينة';

  @override
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get searchCityAllCountries => 'ابحث عن مدينة في العالم';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get myPlaces => 'أماكني';

  @override
  String get addPlace => 'إضافة مدينة';

  @override
  String get useMyLocation => 'استخدام موقعي';

  @override
  String get removePlace => 'حذف';

  @override
  String removePlaceConfirm(String place) {
    return 'حذف $place من أماكنك؟';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get currentPlace => 'المكان الحالي';

  @override
  String get detectedByGps => 'محددة بواسطة GPS';

  @override
  String get autoUpdateLocation => 'تحديث الموقع تلقائيًا';

  @override
  String get autoUpdateLocationSubtitle =>
      'عند السفر، تُحدَّث المدينة عند فتح التطبيق.';

  @override
  String get changePlace => 'تغيير المكان';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer بعد';
  }

  @override
  String get currentPrayerLabel => 'الوقت الحالي';

  @override
  String get monthlyCalendar => 'تقويم الشهر';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get dayColumn => 'اليوم';

  @override
  String timesShownIn(String place, String timezone) {
    return 'التوقيت المحلي لـ $place ($timezone)';
  }

  @override
  String methodUsed(String method) {
    return 'طريقة الحساب: $method';
  }

  @override
  String get qiblaTitle => 'اتجاه القبلة';

  @override
  String qiblaBearing(String degrees) {
    return 'القبلة: $degrees° من الشمال';
  }

  @override
  String distanceToMecca(String km) {
    return '$km كم عن مكة المكرمة';
  }

  @override
  String get qiblaAligned => 'أنت متجه نحو القبلة';

  @override
  String turnRight(String degrees) {
    return 'استدر $degrees° إلى اليمين';
  }

  @override
  String turnLeft(String degrees) {
    return 'استدر $degrees° إلى اليسار';
  }

  @override
  String get holdFlat => 'أمسك الهاتف بشكل أفقي والشاشة إلى الأعلى.';

  @override
  String compassAccuracy(String level) {
    return 'دقة البوصلة: $level';
  }

  @override
  String get accuracyHigh => 'جيدة';

  @override
  String get accuracyMedium => 'متوسطة';

  @override
  String get accuracyLow => 'ضعيفة';

  @override
  String get accuracyUnreliable => 'غير موثوقة';

  @override
  String get accuracyUnknown => 'غير معروفة';

  @override
  String get calibrate => 'معايرة';

  @override
  String get calibrationTitle => 'معايرة البوصلة';

  @override
  String get calibrationStep1 =>
      'أمسك الهاتف أمامك وارسم في الهواء رقم 8 عدة مرات مع تدوير المعصم.';

  @override
  String get calibrationStep2 =>
      'ابتعد عن الأجسام المعدنية أو المغناطيسية: الحاسوب، مكبر الصوت، السيارة، الغطاء المغناطيسي، العوارض الفولاذية.';

  @override
  String get calibrationStep3 => 'انزع غطاء الهاتف إذا كان يحتوي على مغناطيس.';

  @override
  String get calibrationStep4 => 'ثم ضع الهاتف بشكل أفقي وانتظر بضع ثوانٍ.';

  @override
  String get interferenceWarning =>
      'تم رصد تشويش مغناطيسي: ابتعد عن الأجسام المعدنية.';

  @override
  String get lowAccuracyWarning =>
      'دقة البوصلة ضعيفة. قم بمعايرتها قبل الاعتماد على الاتجاه.';

  @override
  String get compassUnavailable =>
      'لا يوجد مستشعر بوصلة في هذا الجهاز. استخدم الخريطة.';

  @override
  String declinationInfo(String degrees) {
    return 'تم تصحيح الانحراف المغناطيسي: $degrees°';
  }

  @override
  String get openQiblaMap => 'عرض على الخريطة';

  @override
  String get qiblaMapTitle => 'القبلة على الخريطة';

  @override
  String get qiblaMapExplanation =>
      'يربط الخط موقعك بالكعبة عبر أقصر طريق. حدّد مبنى أو شارعًا في هذا الاتجاه.';

  @override
  String get qiblaMapPrivacy =>
      'تُحمّل الخريطة صورًا من OpenStreetMap، فيرى خادم الخرائط المنطقة المعروضة.';

  @override
  String get kaaba => 'الكعبة';

  @override
  String get yourPosition => 'موقعك';

  @override
  String compassDialLabel(String heading, String qibla) {
    return 'البوصلة. يتجه الهاتف إلى $heading°. القبلة عند $qibla°.';
  }

  @override
  String get cardinalN => 'ش';

  @override
  String get cardinalE => 'شر';

  @override
  String get cardinalS => 'ج';

  @override
  String get cardinalW => 'غ';

  @override
  String get learnTitle => 'تعلّم الصلاة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الهاتف';

  @override
  String get textSize => 'حجم النص';

  @override
  String get textSizeNormal => 'عادي';

  @override
  String get textSizeLarge => 'كبير';

  @override
  String get textSizeExtraLarge => 'كبير جدًا';

  @override
  String get sectionCalculation => 'حساب المواقيت';

  @override
  String get calculationMethod => 'طريقة الحساب';

  @override
  String get methodAuto => 'تلقائي حسب الدولة';

  @override
  String methodAutoCurrent(String method) {
    return 'تلقائي: $method';
  }

  @override
  String get methodMwl => 'رابطة العالم الإسلامي';

  @override
  String get methodIsna => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get methodEgypt => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodUmmAlQura => 'أم القرى (مكة المكرمة)';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية بكراتشي';

  @override
  String get methodUoif => 'اتحاد المنظمات الإسلامية بفرنسا (12°)';

  @override
  String get methodDiyanet => 'رئاسة الشؤون الدينية التركية';

  @override
  String get methodGulf => 'منطقة الخليج';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodSingapore => 'سنغافورة / جنوب شرق آسيا';

  @override
  String get methodMoonsighting => 'لجنة رؤية الهلال';

  @override
  String get methodCustom => 'مخصصة';

  @override
  String get customAngles => 'زوايا مخصصة';

  @override
  String fajrAngle(String degrees) {
    return 'زاوية الفجر: $degrees°';
  }

  @override
  String ishaAngle(String degrees) {
    return 'زاوية العشاء: $degrees°';
  }

  @override
  String get asrMadhab => 'حساب العصر';

  @override
  String get madhabStandard => 'الشافعي، المالكي، الحنبلي';

  @override
  String get madhabHanafi => 'الحنفي';

  @override
  String get highLatitudeRule => 'خطوط العرض العليا';

  @override
  String get highLatitudeAuto => 'تلقائي (موصى به)';

  @override
  String get highLatitudeMiddle => 'منتصف الليل';

  @override
  String get highLatitudeSeventh => 'سُبع الليل';

  @override
  String get highLatitudeAngle => 'حسب الزاوية';

  @override
  String get adjustments => 'تعديلات يدوية';

  @override
  String get adjustmentsSubtitle => 'قدّم أو أخّر صلاة بضع دقائق لتوافق مسجدك.';

  @override
  String minutesValue(String minutes) {
    return '$minutes د';
  }

  @override
  String get hijriAdjustment => 'تعديل التقويم الهجري';

  @override
  String daysValue(String days) {
    return '$days يوم';
  }

  @override
  String get sectionPlaces => 'الأماكن';

  @override
  String get sectionAbout => 'حول التطبيق';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get dataSources => 'مصادر البيانات';

  @override
  String get dataSourcesBody =>
      'المدن: GeoNames (CC BY 4.0). المواقيت: مكتبة Adhan. التقويم الهجري: أم القرى. الانحراف المغناطيسي: النموذج WMM-2025 (NOAA/BGS). الخريطة: © مساهمو OpenStreetMap.';

  @override
  String get privacyPolicyBody =>
      'لا يحتوي هذا التطبيق على إعلانات ولا أدوات تتبع، ولا يتطلب إنشاء حساب.\n\n• الموقع: يُستخدم فقط على هاتفك لحساب المواقيت واتجاه القبلة، ولا يُرسل أبدًا إلى أي خادم.\n• البيانات المحفوظة: تبقى إعداداتك ومدنك المفضلة على الجهاز، وتُحذف عند إزالة التطبيق.\n• خريطة القبلة: عند فتحها، تُحمَّل صور الخريطة من خوادم OpenStreetMap التي تتلقى المنطقة المعروضة وعنوان IP الخاص بك، كأي موقع ويب.\n• نسخة الويب، الإشعارات والتطبيق مغلق: إذا فعّلتها، يُرسَل وقت تنبيهاتك القادمة وعنوانها ونصها إلى خادم الإشعارات الخاص بنا (Cloudflare)، مع عنوان الإشعارات الخاص بمتصفحك، ولا يُرسَل موقعك أبدًا. إيقاف الإشعارات يفرغ هذه القائمة.\n• لا حاجة لأي اتصال آخر بالإنترنت: المواقيت والمدن والبوصلة تعمل دون اتصال.';

  @override
  String notifPrayerBody(String prayer, String place) {
    return 'حان الآن موعد صلاة $prayer ($place).';
  }

  @override
  String notifSunriseBody(String place) {
    return 'شروق الشمس في $place: انتهى وقت الفجر.';
  }

  @override
  String notifReminderTitle(String prayer, String minutes) {
    return '$prayer بعد $minutes د';
  }

  @override
  String notifReminderBody(String prayer, String time) {
    return 'صلاة $prayer في الساعة $time.';
  }

  @override
  String get notificationsTitle => 'الإشعارات والأذان';

  @override
  String get notificationsEnable => 'تفعيل الإشعارات';

  @override
  String get notificationsEnableSubtitle =>
      'تنبيه عند دخول وقت كل صلاة، حتى عندما يكون التطبيق مغلقًا.';

  @override
  String get notificationsPerPrayer => 'الصلوات';

  @override
  String get notificationSound => 'الصوت';

  @override
  String get soundSystem => 'صوت الهاتف';

  @override
  String get soundBeep => 'صفارة';

  @override
  String get soundSilent => 'صامت';

  @override
  String get soundAdhanMakkah => 'أذان مكة المكرمة';

  @override
  String get soundAdhanMadinah => 'أذان المدينة المنورة';

  @override
  String get soundAdhanFajr => 'أذان الفجر';

  @override
  String get reminderBefore => 'تذكير قبل الصلاة';

  @override
  String get reminderNone => 'بدون';

  @override
  String get bypassDnd => 'تجاهل وضع عدم الإزعاج';

  @override
  String get bypassDndSubtitle =>
      'يرن التنبيه حتى في وضع عدم الإزعاج (يتطلب إذنًا في أندرويد).';

  @override
  String get testNotification => 'تجربة الإشعار';

  @override
  String testNotificationBody(String prayer) {
    return 'هذا هو الصوت المختار لصلاة $prayer.';
  }

  @override
  String get permissionsTitle => 'الأذونات';

  @override
  String get permissionNotificationsMissing =>
      'الإشعارات محظورة. اسمح بها لتلقي التنبيهات.';

  @override
  String get permissionExactMissing =>
      'المنبهات الدقيقة غير مسموح بها: قد تتأخر التنبيهات بضع دقائق.';

  @override
  String get permissionBatteryMissing =>
      'قد يؤخر تحسين البطارية التنبيهات. أوقفه لهذا التطبيق.';

  @override
  String get permissionDndMissing => 'لم يُمنح الوصول إلى وضع عدم الإزعاج.';

  @override
  String get allow => 'السماح';

  @override
  String get adhanNotBundled =>
      'لم يُضمَّن أي أذان في هذا الإصدار بعد: تُستخدم الصفارة افتراضيًا.';

  @override
  String get iosSoundLimit => 'على آيفون، لا يتجاوز صوت الإشعار 30 ثانية.';

  @override
  String get notificationsScheduledInfo =>
      'تمت جدولة تنبيهات الأيام السبعة القادمة، وتُحدَّث تلقائيًا.';

  @override
  String learnProgress(String done, String total) {
    return 'أُنجز $done من $total دروس';
  }

  @override
  String get learnReviewPending =>
      'هذا المحتوى في انتظار مراجعة شخص مؤهل. وعند الشك، اسأل إمامًا.';

  @override
  String get learnLessons => 'الدروس';

  @override
  String get guidedPrayer => 'الصلاة الموجَّهة';

  @override
  String get guidedPrayerSubtitle => 'اتبع الصلاة هيئةً بعد هيئة، على مهلك.';

  @override
  String guidedTimesDone(String count) {
    return 'أُدّيت $count مرة';
  }

  @override
  String rakaatCount(String count) {
    return '$count ركعات';
  }

  @override
  String rakaaProgress(String current, String total) {
    return 'الركعة $current من $total';
  }

  @override
  String stepProgress(String current, String total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get recitationsTitle => 'أذكار الصلاة';

  @override
  String get recitationsSubtitle => 'النصوص العربية مع مصادرها.';

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get finish => 'إنهاء';

  @override
  String get lessonCompleted => 'اكتمل الدرس';

  @override
  String get guidedCompleted => 'تمت الصلاة';

  @override
  String get recitedAloud => 'جهرًا';

  @override
  String get recitedSilently => 'سرًّا';

  @override
  String get sourcesLabel => 'المصادر';

  @override
  String sourceQuran(String ref) {
    return 'القرآن الكريم $ref';
  }

  @override
  String sourceBukhari(String ref) {
    return 'صحيح البخاري $ref';
  }

  @override
  String sourceMuslim(String ref) {
    return 'صحيح مسلم $ref';
  }

  @override
  String sourceAbuDawud(String ref) {
    return 'سنن أبي داود $ref';
  }

  @override
  String get sourceConsensus => 'الإجماع';

  @override
  String get postureStanding => 'القيام';

  @override
  String get postureTakbir => 'القيام مع رفع اليدين';

  @override
  String get postureBowing => 'الركوع';

  @override
  String get postureProstrating => 'السجود';

  @override
  String get postureSitting => 'الجلوس';

  @override
  String get postureSalam => 'الجلوس مع الالتفات';

  @override
  String get learnContentError => 'تعذّر تحميل المحتوى.';

  @override
  String get resetProgress => 'إعادة تعيين التقدم';

  @override
  String get hijriColumn => 'هجري';

  @override
  String get exportPdf => 'تصدير بصيغة PDF';

  @override
  String get pdfShare => 'مشاركة أو حفظ';

  @override
  String get pdfPrint => 'طباعة';

  @override
  String get pdfError => 'تعذّر إنشاء ملف PDF.';

  @override
  String get pdfFooter =>
      'مواقيت محسوبة على الهاتف بواسطة تطبيق مواقيت الصلاة. وعند الشك، ارجع إلى مسجدك.';

  @override
  String pdfGenerated(String date) {
    return 'أُنشئ في $date';
  }

  @override
  String get timeZoneLabel => 'المنطقة الزمنية';

  @override
  String get widgetNextPrayer => 'الصلاة القادمة';

  @override
  String get widgetStale => 'افتح التطبيق لتحديث المواقيت.';

  @override
  String get compassEnable => 'تفعيل البوصلة';

  @override
  String get compassPermissionInfo =>
      'لاستخدام البوصلة، اسمح بالوصول إلى مستشعرات الحركة والاتجاه في الهاتف.';

  @override
  String get compassPermissionDenied =>
      'تم رفض الوصول إلى المستشعرات. أغلق التطبيق وأعد فتحه واقبل الطلب، أو استخدم الخريطة.';

  @override
  String get compassHeadingLabel => 'الهاتف';

  @override
  String get compassQiblaLabel => 'القبلة';

  @override
  String get compassDeltaLabel => 'الفرق';

  @override
  String get compassPoints =>
      'شمال,شمال شرق,شرق,جنوب شرق,جنوب,جنوب غرب,غرب,شمال غرب';

  @override
  String get mapFollowCompass => 'تدوير الخريطة مع البوصلة';

  @override
  String get mapPrecisePosition => 'موقعي الدقيق';

  @override
  String get mapFromGps => 'الخط مرسوم من موقعك الدقيق عبر GPS.';

  @override
  String mapFromCity(String city) {
    return 'الخط مرسوم من وسط $city. اضغط «موقعي الدقيق» لدقة أكبر.';
  }

  @override
  String get navShare => 'مشاركة';

  @override
  String get shareTitle => 'مشاركة التطبيق';

  @override
  String get shareSubtitle => 'امسح هذا الرمز بكاميرا الهاتف لفتح التطبيق.';

  @override
  String get shareCopy => 'نسخ الرابط';

  @override
  String get shareCopied => 'تم نسخ الرابط';

  @override
  String get shareButton => 'مشاركة الرابط';

  @override
  String get shareInstallHint =>
      'للتثبيت: على iPhone، Safari › مشاركة › إضافة إلى الشاشة الرئيسية؛ على Android، Chrome › ⋮ › تثبيت التطبيق.';

  @override
  String shareMessage(String url) {
    return 'أوقات الصلاة والقبلة وتعلّم الصلاة، بدون إعلانات: $url';
  }

  @override
  String get soundAdhan => 'الأذان';

  @override
  String get alertStop => 'إيقاف';

  @override
  String get adhanCredit =>
      'الأذان: تسجيل Atcovi (ويكيميديا كومنز)، رخصة CC BY-SA 4.0.';

  @override
  String get notificationsWebInfo =>
      'نسخة الويب: عندما يكون التطبيق مفتوحًا يُشغَّل الأذان عند وقت الصلاة (المس الشاشة مرة بعد الفتح للسماح بالصوت). وعندما يكون مغلقًا يصل إشعار بصوت الهاتف إذا فُعّلت إشعارات «التطبيق مغلق» أعلاه؛ المسه للاستماع إلى الأذان.';

  @override
  String get notificationsEnableSubtitleWeb =>
      'الأذان عند وقت كل صلاة، وإشعار حتى عندما يكون التطبيق مغلقًا.';

  @override
  String get pushTitle => 'الإشعارات والتطبيق مغلق';

  @override
  String get pushActive =>
      'مفعّلة على هذا الجهاز: يصل إشعار عند وقت كل صلاة حتى والتطبيق مغلق.';

  @override
  String get pushInactive => 'غير مفعّلة بعد على هذا الجهاز.';

  @override
  String get pushNeedsHomeScreen =>
      'على iPhone: أضف التطبيق أولًا إلى الشاشة الرئيسية (زر المشاركة ← «إضافة إلى الشاشة الرئيسية»، iOS 16.4 أو أحدث)، ثم افتحه من أيقونته.';

  @override
  String get pushDenied =>
      'الإشعارات مرفوضة: اسمح بها من إعدادات الهاتف (الإعدادات ← الإشعارات ← Prière).';

  @override
  String get pushUnsupported => 'هذا المتصفح لا يدعم الإشعارات والتطبيق مغلق.';

  @override
  String get pushNotConfigured =>
      'خادم الإشعارات غير مثبَّت بعد: التنبيهات تعمل فقط والتطبيق مفتوح.';

  @override
  String get pushError =>
      'تعذّر الوصول إلى خادم الإشعارات. تحقّق من الاتصال ثم أعد المحاولة.';

  @override
  String get pushEnable => 'تفعيل';

  @override
  String get pushRetry => 'إعادة المحاولة';

  @override
  String get adhanOffer => 'حان وقت الصلاة.';

  @override
  String get adhanPlay => 'استمع إلى الأذان';

  @override
  String get adhanTapToPlay => 'المس الشاشة للاستماع إلى الأذان';
}
