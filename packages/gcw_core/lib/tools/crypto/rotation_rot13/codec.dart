/// ROT-13: die beiden reinen Codec-Funktionen (TOOL-006).
///
/// Zur Demonstration von Tabellenausgaben liefert das Tool **zwei** Ausgaben
/// (`SectionsOutput`): das Ergebnis als Text und eine Tabelle mit allen 26
/// Rotationen (`TableOutput`). Die Tabelle ist reine Daten – Spaltenköpfe
/// als Textschlüssel, Zellen als Text. Wie sie aussieht, entscheidet die App
/// (`GcwResult`), wie sie als JSON erscheint, der Server (ADR-0020).
library;

import '../../../src/output.dart';
import '../../../src/result.dart';
import '../_common/rot13.dart';
import 'model.dart';

Result<ToolOutput> encodeRot13(Rot13Model model) => Ok(_output(model.input));

/// ROT-13 ist symmetrisch: Decode ist dieselbe Funktion.
Result<ToolOutput> decodeRot13(Rot13Model model) => Ok(_output(model.input));

SectionsOutput _output(String input) => SectionsOutput([
  (labelKey: 'result', output: TextOutput(rotate13(input))),
  (labelKey: 'rotation_rot13.all_rotations', output: allRotations(input)),
]);

/// Alle 26 Rotationen als Tabelle: Verschiebung und Text.
TableOutput allRotations(String input) => TableOutput(
  ['rotation_rot13.col_shift', 'rotation_rot13.col_text'],
  [
    for (var shift = 0; shift < 26; shift++) ['$shift', rotate(input, shift)],
  ],
);
