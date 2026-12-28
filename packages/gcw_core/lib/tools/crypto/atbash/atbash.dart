/// Atbasch: das Alphabet rückwärts. Übernommen aus der alten App; gleiche
/// Eingaben liefern gleiche Ergebnisse.
library;

import '../../../domain/text/text.dart';
import 'model.dart';

/// Umschrift des hebräischen Atbasch. Mehrdeutiges steht als `(A|N)`.
const _historicHebrew = {
  'A': 'T',
  'B': 'S',
  'C': '',
  'D': 'Q',
  'G': 'R',
  'H': '(Z|O)',
  'I': 'M',
  'J': 'M',
  'K': 'L',
  'L': 'K',
  'M': '(I|J)',
  'N': 'T',
  'O': 'H',
  'P': 'W',
  'Q': 'D',
  'R': 'G',
  'S': 'B',
  'T': '(A|N)',
  'W': 'P',
  'Z': 'Z',
  "'": 'Z',
};

const _codeA = 0x41;
const _codeZ = 0x5A;

/// Umlaute und Akzente werden vorher aufgelöst; unbekannte Zeichen bleiben.
String atbash(AtbashModel model) =>
    removeAccents(model.input).toUpperCase().split('').map((char) {
      if (model.historic) return _historicHebrew[char] ?? char;
      final code = char.codeUnitAt(0);
      if (code < _codeA || code > _codeZ) return char;
      return String.fromCharCode(_codeA + _codeZ - code);
    }).join();
