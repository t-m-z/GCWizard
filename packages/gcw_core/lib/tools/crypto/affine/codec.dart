/// Affine Chiffre: `x → (a · x + b) mod 26` und zurück (TOOL-006). Übernommen
/// aus der alten App; gleiche Eingaben liefern gleiche Ergebnisse.
///
/// https://de.wikipedia.org/wiki/Affine_Chiffre
library;

import 'model.dart';

const _codeA = 0x41;

String encodeAffine(AffineModel model) =>
    _translate(model.input, (x) => model.keyA * x + model.keyB);

String decodeAffine(AffineModel model) {
  final inverse = model.keyA.modInverse(26);
  return _translate(model.input, (y) => inverse * (y - model.keyB));
}

/// Leerzeichen bleiben, alles andere außer A bis Z entfällt.
String _translate(String input, int Function(int) convert) =>
    input.toUpperCase().split('').map((char) {
      if (char == ' ') return char;
      final value = char.codeUnitAt(0) - _codeA;
      if (value < 0 || value > 25) return '';
      return String.fromCharCode(_codeA + convert(value) % 26);
    }).join();
