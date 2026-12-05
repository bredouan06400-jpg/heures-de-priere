import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/prayer_times/domain/hijri_date.dart';

void main() {
  group('Conversion hégirienne (Umm al-Qura)', () {
    test('1er Mouharram 1447 = 26 juin 2025', () {
      expect(
        HijriDate.fromGregorian(DateTime(2025, 6, 26)),
        const HijriDate(1447, 1, 1),
      );
    });

    test('1er Chawwal 1446 (Aïd al-Fitr) = 30 mars 2025', () {
      expect(
        HijriDate.fromGregorian(DateTime(2025, 3, 30)),
        const HijriDate(1446, 10, 1),
      );
    });

    test('1er Ramadan 1447 = 18 février 2026', () {
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 18)),
        const HijriDate(1447, 9, 1),
      );
    });

    test('Décalage manuel d\'un jour', () {
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 17), adjustmentDays: 1),
        const HijriDate(1447, 9, 1),
      );
      // Chaabane 1447 compte 29 jours dans le calendrier Umm al-Qura.
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 18), adjustmentDays: -1),
        const HijriDate(1447, 8, 29),
      );
    });
  });

  test('Formatage', () {
    const d = HijriDate(1447, 9, 17);
    expect(d.format('fr'), '17 Ramadan 1447 H');
    expect(d.format('en'), '17 Ramadan 1447 AH');
    expect(d.format('ar'), '١٧ رمضان ١٤٤٧ هـ');
  });
}
