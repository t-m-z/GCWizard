/// Tasten unter einem Textfeld für Zeichen, die auf der Tastatur fehlen oder
/// mühsam zu finden sind (UI-406, `GcwKeyPad`).
///
/// Die Tasten sind Daten; das Tool liefert sie über [HasKeyPad]. Sie fügen Text
/// am Cursor ein, der Wert des Feldes bleibt normaler Text.
library;

/// Eine Taste, die [text] einfügt.
final class PadKey {
  final String text;

  /// Textschlüssel des Namens für Vorleser und Tooltip.
  final String? nameKey;

  /// Beschriftung statt [text]. Fehlt sie und ist [text] nur Leerraum, steht
  /// der Name auf der Taste.
  final String? label;

  const PadKey(this.text, {this.nameKey, this.label});

  static const space = PadKey(' ', nameKey: 'keypad.space');
}

/// Die Tasten eines Feldes. Eine Taste zum Löschen zeigt die App selbst.
final class KeyPad {
  /// Reihen von Tasten; `null` ist eine Lücke.
  final List<List<PadKey?>> rows;
  const KeyPad(this.rows);
}

/// Ein Tool, das zu einem `TextFieldKind` Tasten anbietet.
abstract interface class HasKeyPad {
  /// Tasten für das Feld [field] oder `null`. [values] sind die Rohwerte des
  /// Formulars, weil die Tasten von einer Auswahl abhängen können.
  KeyPad? keyPad(String field, Map<String, Object?> values);
}

/// Eine Reihe aus frei wählbaren Zeichen; leere und doppelte entfallen.
List<PadKey> padKeys(Iterable<Object?> texts) => [
  for (final text in texts.toSet())
    if (text is String && text.trim().isNotEmpty) PadKey(text),
];
