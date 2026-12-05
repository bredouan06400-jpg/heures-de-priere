import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n_extensions.dart';
import '../domain/month_timetable.dart';
import '../domain/prayer_settings.dart';

/// Lecture d'un fichier de police (remplaçable dans les tests).
typedef PdfFontLoader = Future<ByteData> Function(String path);

/// Polices embarquées dans le PDF (aucun téléchargement : tout est hors ligne).
///
/// - Roboto (Apache 2.0) : alphabet latin étendu (Ł, İ, ğ...), chiffres.
/// - Noto Naskh Arabic (OFL) : arabe, chiffres arabes orientaux.
class CalendarPdfFonts {
  const CalendarPdfFonts({
    required this.latin,
    required this.latinBold,
    required this.arabic,
    required this.arabicBold,
  });

  static Future<CalendarPdfFonts> load(PdfFontLoader loader) async {
    Future<pw.Font> font(String name) async =>
        pw.Font.ttf(await loader('assets/fonts/$name.ttf'));
    return CalendarPdfFonts(
      latin: await font('Roboto-Regular'),
      latinBold: await font('Roboto-Bold'),
      arabic: await font('NotoNaskhArabic-Regular'),
      arabicBold: await font('NotoNaskhArabic-Bold'),
    );
  }

  final pw.Font latin;
  final pw.Font latinBold;
  final pw.Font arabic;
  final pw.Font arabicBold;
}

const _green = PdfColor.fromInt(0xFF14553A);
const _goldLight = PdfColor.fromInt(0xFFF6EDCB);
const _stripe = PdfColor.fromInt(0xFFF4F4F0);
const _grey = PdfColor.fromInt(0xFF6B6B6B);
const _meta = pw.TextStyle(fontSize: 9, color: _grey);

/// Lettres arabes (bloc Unicode U+0600 à U+06FF).
final _arabicScript = RegExp(
  '[${String.fromCharCode(0x0600)}-${String.fromCharCode(0x06FF)}]',
);

/// Nom de fichier sans accents ni espaces : `horaires-paris-2026-03.pdf`.
String calendarPdfFileName(MonthTimetable t) {
  final city = t.place.name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final month = t.month.toString().padLeft(2, '0');
  return 'horaires-${city.isEmpty ? 'ville' : city}-${t.year}-$month.pdf';
}

/// Construit le calendrier mensuel en PDF (A4, une page), dans la langue
/// demandée, de droite à gauche en arabe.
Future<Uint8List> buildCalendarPdf(
  MonthTimetable t, {
  required String languageCode,
  required CalendarPdfFonts fonts,
  required DateTime generatedAt,
}) {
  final lang = languageCode;
  final l = lookupAppLocalizations(Locale(lang));
  final isArabic = lang == 'ar';
  final theme = isArabic
      ? pw.ThemeData.withFont(
          base: fonts.arabic,
          bold: fonts.arabicBold,
          fontFallback: [fonts.latin],
        )
      : pw.ThemeData.withFont(
          base: fonts.latin,
          bold: fonts.latinBold,
          fontFallback: [fonts.arabic],
        );

  final monthLabel = DateFormat.yMMMM(lang).format(DateTime(t.year, t.month));
  final first = t.rows.first.hijri;
  final last = t.rows.last.hijri;
  // Année sans séparateur de milliers (« 1447 », pas « 1 447 »).
  String year(int y) => NumberFormat('0', lang).format(y);
  final hijriRange = first.month == last.month
      ? '${first.monthName(lang)} ${year(first.year)}'
      : '${first.monthName(lang)} – ${last.monthName(lang)} ${year(last.year)}';
  final madhab = switch (t.settings.madhab) {
    AsrMadhab.standard => l.madhabStandard,
    AsrMadhab.hanafi => l.madhabHanafi,
  };

  String time(DateTime d) => Formats.time(d, lang);

  // Les tableaux du paquet pdf ne s'inversent pas d'eux-mêmes : en arabe,
  // on inverse l'ordre des colonnes (le jour se retrouve à droite).
  List<String> ordered(List<String> cells) =>
      isArabic ? cells.reversed.toList() : cells;
  int col(int i) => isArabic ? 7 - i : i;

  final headers = [
    l.dayColumn,
    l.hijriColumn,
    for (final p in PrayerName.values) p.label(l),
  ];
  final data = [
    for (final r in t.rows)
      ordered([
        '${DateFormat.E(lang).format(r.date)} ${Formats.number(r.date.day, lang)}',
        // Nom du mois hégirien au premier jour du mois et en début de tableau.
        r.hijri.day == 1 || identical(r, t.rows.first)
            ? '${Formats.number(r.hijri.day, lang)} ${r.hijri.monthName(lang)}'
            : Formats.number(r.hijri.day, lang),
        for (final p in PrayerName.values) time(r.times[p]),
      ]),
  ];

  final doc = pw.Document(
    title: '${l.appTitle} · ${t.place.localizedName(lang)} · $monthLabel',
    creator: l.appTitle,
    theme: theme,
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 28),
      textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      header: (context) => context.pageNumber == 1
          ? pw.SizedBox()
          : pw.Text(
              '${t.place.localizedName(lang)} · $monthLabel',
              style: const pw.TextStyle(color: _grey, fontSize: 9),
            ),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Text(
                '${l.pdfFooter}\n'
                '${l.pdfGenerated(DateFormat.yMMMMd(lang).format(generatedAt))}',
                style: const pw.TextStyle(color: _grey, fontSize: 8),
              ),
            ),
            pw.Text(
              '${Formats.number(context.pageNumber, lang)} / '
              '${Formats.number(context.pagesCount, lang)}',
              style: const pw.TextStyle(color: _grey, fontSize: 8),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    t.place.localizedName(lang),
                    style: const pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: _green,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    '$monthLabel · $hijriRange',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            pw.Text(
              l.appTitle,
              style: const pw.TextStyle(color: _grey, fontSize: 10),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        // Une ligne par réglage. La valeur est un widget à part, écrit dans
        // son propre sens : un identifiant latin (Europe/Paris) ne doit pas
        // être inversé dans un document arabe.
        for (final (label, value) in [
          (l.timeZoneLabel, t.place.timeZone),
          (l.calculationMethod, t.settings.method.label(l)),
          (l.asrMadhab, madhab),
        ])
          pw.Row(
            children: [
              pw.Text('$label : ', style: _meta),
              pw.Flexible(
                child: _arabicScript.hasMatch(value)
                    ? pw.Text(
                        // Le moteur bidi du paquet pdf place mal les
                        // parenthèses autour d'un nombre : « (12°) » devient
                        // « – 12° ».
                        value.replaceAllMapped(
                          RegExp(r'\s*\(([^)]*)\)'),
                          (m) => ' – ${m[1]}',
                        ),
                        style: _meta,
                        textDirection: pw.TextDirection.rtl,
                      )
                    : pw.Text(
                        value,
                        style: _meta,
                        textDirection: pw.TextDirection.ltr,
                      ),
              ),
            ],
          ),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          context: context,
          headers: ordered(headers),
          data: data,
          border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(
              color: PdfColors.grey300,
              width: .5,
            ),
          ),
          headerDecoration: const pw.BoxDecoration(color: _green),
          headerStyle: const pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 9,
          ),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellHeight: 19,
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 3,
          ),
          cellAlignment: pw.Alignment.center,
          headerAlignment: pw.Alignment.center,
          columnWidths: {
            col(0): const pw.FlexColumnWidth(1.3),
            col(1): const pw.FlexColumnWidth(1.6),
          },
          defaultColumnWidth: const pw.FlexColumnWidth(),
          // Vendredis surlignés, une ligne sur deux grisée.
          cellDecoration: (index, data, rowNum) {
            if (rowNum == 0) return const pw.BoxDecoration();
            final row = t.rows[rowNum - 1];
            if (row.date.weekday == DateTime.friday) {
              return const pw.BoxDecoration(color: _goldLight);
            }
            return rowNum.isEven
                ? const pw.BoxDecoration(color: _stripe)
                : const pw.BoxDecoration();
          },
          cellFormat: (index, data) => data.toString(),
        ),
      ],
    ),
  );
  return doc.save();
}
