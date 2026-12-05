import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'calendar_pdf.dart';

/// Envoi du PDF au système (remplaçable dans les tests).
abstract class PdfOutput {
  /// Feuille de partage : enregistrer dans Fichiers, envoyer, imprimer...
  Future<void> share(Uint8List bytes, String fileName);

  /// Aperçu avant impression du système.
  Future<void> printPdf(Uint8List bytes, String name);
}

class PrintingPdfOutput implements PdfOutput {
  const PrintingPdfOutput();

  @override
  Future<void> share(Uint8List bytes, String fileName) =>
      Printing.sharePdf(bytes: bytes, filename: fileName);

  @override
  Future<void> printPdf(Uint8List bytes, String name) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: name);
}

final pdfOutputProvider = Provider<PdfOutput>(
  (ref) => const PrintingPdfOutput(),
);

final pdfFontLoaderProvider = Provider<PdfFontLoader>((ref) => rootBundle.load);

/// Polices chargées une seule fois, à la première exportation.
final calendarPdfFontsProvider = FutureProvider<CalendarPdfFonts>(
  (ref) => CalendarPdfFonts.load(ref.watch(pdfFontLoaderProvider)),
);
