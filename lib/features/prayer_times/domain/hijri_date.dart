import 'package:hijri/hijri_calendar.dart';

/// Date du calendrier hégirien (calendrier Umm al-Qura).
///
/// La conversion utilise les tables Umm al-Qura du package `hijri`. Le début
/// des mois pouvant dépendre de l'observation locale du croissant, un
/// décalage de quelques jours est réglable par l'utilisateur.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  factory HijriDate.fromGregorian(DateTime date, {int adjustmentDays = 0}) {
    final d = DateTime(date.year, date.month, date.day + adjustmentDays);
    final h = HijriCalendar.fromDate(d);
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  final int year;
  final int month; // 1 = Mouharram … 9 = Ramadan … 12 = Dhou al-Hijja
  final int day;

  String monthName(String languageCode) =>
      (_monthNames[languageCode] ?? _monthNames['en']!)[month - 1];

  /// Ex. « 17 Ramadan 1447 », « ١٧ رمضان ١٤٤٧ ».
  String format(String languageCode) {
    if (languageCode == 'ar') {
      return '${_arabicDigits(day)} ${monthName('ar')} ${_arabicDigits(year)} هـ';
    }
    final suffix = languageCode == 'fr' ? 'H' : 'AH';
    return '$day ${monthName(languageCode)} $year $suffix';
  }

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

String _arabicDigits(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => digits[int.parse(c)]).join();
}

const Map<String, List<String>> _monthNames = {
  'fr': [
    'Mouharram',
    'Safar',
    'Rabi al-awal',
    'Rabi ath-thani',
    'Joumada al-oula',
    'Joumada ath-thania',
    'Rajab',
    'Chaabane',
    'Ramadan',
    'Chawwal',
    'Dhou al-qi\'da',
    'Dhou al-hijja',
  ],
  'en': [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ],
  'ar': [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ],
};
