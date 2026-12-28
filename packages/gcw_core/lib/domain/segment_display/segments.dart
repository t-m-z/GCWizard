/// Ergebnisse von Tools, die Zeichen als leuchtende Segmente zeigen (ARC-027).
///
/// Segmentanzeigen, Telegrafen, Braille, Maya-Zahlen und andere teilen sich
/// diese Form: je Zeichen eine Liste der Segmente, die leuchten. Die Datei
/// kennt kein Zeichnen; das ist Sache der Szene (ADR-0015).
library;

/// Eine Folge von Anzeigen; jede Anzeige nennt ihre leuchtenden Segmente.
class Segments {
  final List<List<String>> displays;
  const Segments(this.displays);

  static const empty = Segments([]);

  /// Je Anzeige die Segmentnamen ohne Trenner, zum Beispiel `bcdp`.
  List<String> get names => [for (final display in displays) display.join()];
}

/// Anzeigen mit dem Text, den sie zusammen ergeben.
class SegmentsText extends Segments {
  final String text;
  const SegmentsText(super.displays, this.text);
}

/// Anzeigen mit einem Eintrag je Zeichen, der auch mehrere Buchstaben haben
/// darf.
class SegmentsChars extends Segments {
  final List<String> chars;
  const SegmentsChars(super.displays, this.chars);
}
