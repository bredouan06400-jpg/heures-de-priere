import 'dart:typed_data';

import 'package:heures_de_priere/features/prayer_times/application/calendar_export.dart';

/// Sortie PDF factice : garde le dernier document au lieu de l'envoyer.
class FakePdfOutput implements PdfOutput {
  Uint8List? bytes;
  String? name;
  String? action;

  @override
  Future<void> share(Uint8List bytes, String fileName) async {
    this.bytes = bytes;
    name = fileName;
    action = 'share';
  }

  @override
  Future<void> printPdf(Uint8List bytes, String name) async {
    this.bytes = bytes;
    this.name = name;
    action = 'print';
  }
}
