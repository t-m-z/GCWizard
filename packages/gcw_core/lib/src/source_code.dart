/// Quelltext mit Befehlen aus einzelnen Zeichen, deren Platz in der Zeile zählt
/// (Befunge). Die App zeigt das Feld dann mit Zeilennummern und Farben
/// (`GcwCodeEditor`); der Wert bleibt normaler Text.
library;

/// Zeichen mit gleicher Aufgabe, je ein Text. Text in Anführungszeichen erkennt
/// die App selbst; andere Zeichen bleiben ohne Farbe.
final class CodeSigns {
  /// Wege, Verzweigungen und das Ende.
  final String flow;

  /// Rechnen, Vergleichen, Stapel und Speicher.
  final String compute;

  /// Ein- und Ausgabe.
  final String io;

  const CodeSigns({
    required this.flow,
    required this.compute,
    required this.io,
  });
}

/// Ein Tool, dessen `TextFieldKind` Quelltext enthält.
abstract interface class HasCodeSigns {
  /// Die Zeichen für das Feld [field] oder `null`. [values] sind die Rohwerte
  /// des Formulars, weil ein Feld je nach Richtung Quelltext oder Text ist.
  CodeSigns? codeSigns(String field, Map<String, Object?> values);
}
