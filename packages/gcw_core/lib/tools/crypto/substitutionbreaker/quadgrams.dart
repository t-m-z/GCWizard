/// Häufigkeit von vier Buchstaben hintereinander, je Sprache eine Datei.
///
/// Gepackt mit GZip. Inhalt nach dem Entpacken: ein Wert je Folge aus dem Alphabet, die letzte
/// Stelle läuft am schnellsten; erst alle niederen, dann alle hohen Bytes.
/// Erzeugt aus den Dateien der alten App.
library;

import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../src/result.dart';
import '../../../src/run_contract.dart';

const quadgramLetters = {
  'de': _latin,
  'en': _latin,
  'es': _latin,
  'fr': _latin,
  'nl': _latin,
  'pl': _latin,
  'el': 'αβγδεζηθικλμνξοπρστυφχψω',
  'ru': 'абвгдежзиклмнопрстуфхцчшэюя',
};
const _latin = 'abcdefghijklmnopqrstuvwxyz';

/// Werte einer Sprache. Der Platz ist aus vier Buchstaben zu je fünf Bit
/// zusammengesetzt, damit die Suche ohne Multiplikation auskommt.
Future<Result<Uint16List>> loadQuadgrams(
  String language,
  RunContext ctx,
) async {
  const error = Err<Uint16List>(
    AppException('error_substitutionbreaker_asset', kind: ErrorKind.io),
  );
  final assets = ctx.assets;
  if (assets == null) return error;
  final Uint8List bytes;
  try {
    bytes = const GZipDecoder().decodeBytes(
      await assets.loadBytes(
        'lib/tools/crypto/substitutionbreaker/assets/$language.bin',
      ),
    );
  } on Object {
    // Bewusst breit wie bei den Zahlenfolgen: App und Dateisystem melden eine
    // fehlende Datei mit verschiedenen Klassen.
    return error;
  }
  final count = quadgramLetters[language]!.length;
  final values = Uint16List(count << 15);
  final half = bytes.length ~/ 2;
  var from = 0;
  for (var a = 0; a < count; a++) {
    for (var b = 0; b < count; b++) {
      for (var c = 0; c < count; c++) {
        final row = (a << 15) | (b << 10) | (c << 5);
        for (var d = 0; d < count; d++, from++) {
          values[row | d] = bytes[from] | bytes[from + half] << 8;
        }
      }
    }
  }
  return Ok(values);
}
