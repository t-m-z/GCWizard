/// Ausgabe eines Tools: Kopierwert und Anzeigewert getrennt (ADR-0046,
/// OUT-001…009).
///
/// Für Einsteiger:
/// - `copy` ist der **exakte** Wert (ungerundet, ohne Tausenderpunkte). Er geht in
///   die Zwischenablage, wird „Als Eingabe verwendet“ und im Server als `value`
///   ausgeliefert.
/// - `display` ist, was der Bildschirm zeigt. Er darf gerundet sein (212 statt
///   212.00000000000003). Standard: `display == copy`.
/// - Der Kern kennt keine Locale (OUT-004): Ein Dezimalkomma setzt die App aus
///   `display` zusammen.
/// - `sealed` sorgt dafür, dass jeder `switch` über eine Ausgabe alle Arten
///   behandeln muss (App-Darstellung, Server-JSON).
library;

import 'dart:typed_data';

import 'coordinate.dart';
import 'files.dart';
import 'map_scene.dart';
import 'painter_scene.dart';

/// Basis aller Ausgaben.
sealed class ToolOutput {
  const ToolOutput();

  /// Exakter Kopierwert. `null` heißt: kein Textwert (z. B. reine Grafik,
  /// OUT-006); die App blendet dann den Kopieren-Knopf aus.
  String? get copy;

  /// Anzeigewert für Bildschirm, Verlaufszeile und Tab-Vorschau (OUT-009).
  String get display;
}

/// Stelle in einem Text: von [start] bis vor [end].
typedef TextMark = ({int start, int end});

/// Leere Stellen entfallen, überlappende werden eine. Zeichen aus zwei
/// Codeeinheiten (Emojis) bleiben ganz.
List<TextMark> _joinMarks(String text, Iterable<TextMark> marks) {
  bool splitsPair(int at) =>
      at > 0 &&
      at < text.length &&
      text.codeUnitAt(at - 1) & 0xFC00 == 0xD800 &&
      text.codeUnitAt(at) & 0xFC00 == 0xDC00;
  final sorted = [
    for (final (:start, :end) in marks)
      if (end > start)
        (
          start: splitsPair(start) ? start - 1 : start,
          end: splitsPair(end) ? end + 1 : end,
        ),
  ]..sort((a, b) => a.start.compareTo(b.start));
  final joined = <TextMark>[];
  for (final mark in sorted) {
    if (joined.isNotEmpty && mark.start < joined.last.end) {
      final last = joined.removeLast();
      joined.add((
        start: last.start,
        end: mark.end > last.end ? mark.end : last.end,
      ));
    } else {
      joined.add(mark);
    }
  }
  return joined;
}

/// Ein Text. `display` weicht nur ab, wenn das Tool es ausdrücklich setzt.
final class TextOutput extends ToolOutput {
  final String value;
  final String? _display;

  /// Textschlüssel eines Hinweises zum Ergebnis. Er gehört nicht zum Text und
  /// wird nicht mitkopiert.
  final String? noticeKey;

  /// Hervorgehobene Stellen in [value], nach Anfang sortiert und ohne
  /// Überschneidung. Gefüllt nur durch [TextOutput.marked].
  final List<TextMark> marks;
  const TextOutput(this.value, {String? display, this.noticeKey})
    : _display = display,
      marks = const [];

  /// Die Eingabe noch einmal, mit Treffern hervorgehoben. Sie ist kein
  /// Ergebnis, darum lässt sie sich nicht kopieren (OUT-006).
  TextOutput.marked(this.value, Iterable<TextMark> marks)
    : _display = null,
      noticeKey = null,
      marks = _joinMarks(value, marks);

  @override
  String? get copy => marks.isEmpty ? value : null;

  @override
  String get display => _display ?? value;
}

/// Eine Zahl. `copy` ist verlustfrei rücklesbar, `display` auf höchstens 12
/// gültige Stellen gerundet (ohne Locale).
final class NumberOutput extends ToolOutput {
  final num value;
  const NumberOutput(this.value);

  @override
  String get copy => '$value'; // Dart liefert die kürzeste rücklesbare Form

  @override
  String get display => displayNumber(value);
}

/// Macht die Zellen der Spalte [column] zu Verweisen auf ein anderes Tool. Es
/// muss in `opensTools` stehen. [values] nennt zu jeder Zelle den Wert für
/// dessen Feld [field].
final class TableLinks {
  final int column;
  final String toolId;
  final String field;
  final Map<String, String> values;
  const TableLinks(this.toolId, this.field, this.values, {this.column = 0});
}

/// Tabelle als **Daten** (ADR-0020): Spaltenköpfe als Textschlüssel, Zellen als
/// Text. Kein Widget im Kern – die App zeichnet sie, der Server liefert sie als
/// JSON. Jede Zeile hat so viele Zellen wie es Spalten gibt.
///
/// `copy` = tabulatorgetrennter Text mit Kopfzeile (A-39). Die Kopfzeile
/// enthält die Textschlüssel, denn der Kern kennt keine Übersetzung.
final class TableOutput extends ToolOutput {
  final List<String> columnKeys;
  final List<List<String>> rows;

  /// Spalten, deren Zellen Textschlüssel sind, zum Beispiel Ländernamen. Die App
  /// übersetzt sie und sortiert die Tabelle nach der ersten davon, außer
  /// [sortTranslated] ist `false`; der Kern kennt die Sprache nicht.
  final Set<int> translatedColumns;

  /// Spalten mit Farbwerten wie `#FF8000`. Die App zeigt die Farbe daneben.
  final Set<int> colorColumns;

  /// Bilder zur ersten Spalte: Text der Zelle → PNG. Die App zeigt das Bild
  /// über dem Text.
  final Map<String, Uint8List> images;

  /// Verweise auf ein anderes Tool; nur für die App.
  final TableLinks? links;

  /// `false` behält die Reihenfolge der Zeilen auch bei übersetzten Spalten.
  final bool sortTranslated;

  TableOutput(
    this.columnKeys,
    this.rows, {
    this.translatedColumns = const {},
    this.colorColumns = const {},
    this.images = const {},
    this.links,
    this.sortTranslated = true,
  }) : assert(rows.every((row) => row.length == columnKeys.length));

  @override
  String get copy => [
    columnKeys.join('\t'),
    for (final row in rows) row.join('\t'),
  ].join('\n');

  /// Für Verlauf und Vorschau, ohne die unlesbaren Textschlüssel.
  @override
  String get display => translatedColumns.isEmpty
      ? copy
      : [
          for (final row in rows)
            [
              for (final (i, cell) in row.indexed)
                if (!translatedColumns.contains(i) && cell.isNotEmpty) cell,
            ].join(' '),
        ].join(', ');
}

/// Mehrere Ausgaben eines Laufs, je mit Überschrift (Textschlüssel). Jeder
/// Abschnitt hat sein eigenes `copy`/`display` (OUT-005).
///
/// „Alles kopieren“ = die Abschnitts-`copy` durch eine Leerzeile getrennt, ohne
/// Beschriftung (A-32). Abschnitte ohne Textwert (`copy == null`) entfallen.
final class SectionsOutput extends ToolOutput {
  final List<({String labelKey, ToolOutput output})> sections;
  const SectionsOutput(this.sections);

  @override
  String? get copy {
    final parts = [
      for (final s in sections)
        if (s.output.copy != null) s.output.copy!,
    ];
    return parts.isEmpty ? null : parts.join('\n\n');
  }

  @override
  String get display =>
      [for (final s in sections) s.output.display].join('\n\n');
}

/// Für `Tool.openActions`: liest einen Abschnitt des Ergebnisses.
extension SectionCopy on ToolOutput {
  /// `copy` des Abschnitts mit der Überschrift [labelKey]; `null`, wenn es ihn
  /// nicht gibt.
  String? section(String labelKey) {
    if (this case SectionsOutput(:final sections)) {
      for (final section in sections) {
        if (section.labelKey == labelKey) return section.output.copy;
      }
    }
    return null;
  }
}

/// Binärdaten, meist ein Bild (ADR-0052, OUT-010…012).
///
/// - `copy` ist **immer** `null` (A-33, OUT-006): Bytes haben keine Textform,
///   die App blendet „Kopieren“ aus.
/// - `display` beschreibt die Datei kurz (`name · 123 B`), ohne Locale
///   (OUT-004). Sie steht in Verlauf und Tab-Vorschau (OUT-009).
/// - `mime` bestimmt die Darstellung: `image/*` zeigt die App als Bild, alles
///   andere nur als Beschreibung.
/// - Server: `{"type":"binary","value":{"name","mime","size","data":<Base64>}}`.
final class BinaryOutput extends ToolOutput {
  final Uint8List bytes;
  final String mime;
  final String? name;
  final String? _display;

  BinaryOutput(this.bytes, {required this.mime, this.name, String? display})
    : _display = display;

  /// Soll die App die Bytes als Bild zeichnen?
  bool get isImage => mime.startsWith('image/');

  @override
  String? get copy => null;

  @override
  String get display => _display ?? '${name ?? mime} · ${bytes.length} B';

  /// Die Ausgabe als Datei, z. B. als Eingabe für ein anderes Tool
  /// (`OpenToolAction`, NAV-029).
  FileValue toFile() => FileValue(name ?? 'output', bytes, mime: mime);
}

/// Komplexe Ausgabe mit eigener Darstellung (z. B. Türme von Hanoi, OUT-007).
///
/// - `kind` wählt die registrierte Ausgabe-View der App (ADR-0047).
/// - `data` MUSS JSON-serialisierbar sein (Server, Tab, Verlauf).
/// - `copy`/`display` gelten wie bei jeder Ausgabe; bei einer Grafik ist `copy`
///   ein Text (Hanoi: die Zugliste) oder `null` (OUT-006).
final class CustomOutput extends ToolOutput {
  final String kind;
  final Map<String, Object?> data;
  @override
  final String? copy;
  final String? _display;

  const CustomOutput({
    required this.kind,
    required this.data,
    this.copy,
    String? display,
  }) : _display = display;

  @override
  String get display => _display ?? copy ?? '';
}

/// Zahl für die Anzeige: höchstens 12 gültige Stellen, ohne Nullen am Ende.
///
/// `100 °C → °F` ergibt in `double` `212.00000000000003`. Der exakte Wert bleibt
/// in `copy`; die Anzeige rundet (Q1: Anzeige und Kopie sind getrennt).
String displayNumber(num value) {
  if (value is int) return '$value';
  if (value.isNaN || value.isInfinite) return '$value';
  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  final text = value.toStringAsPrecision(12);
  if (text.contains('e')) return text;
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Zeichnungen als Daten (OUT-006, COMP-012), zum Beispiel eine Reihe von
/// Segmentanzeigen. Die App malt sie nebeneinander und bietet sie als Bild zum
/// Speichern an. Kopieren lässt sich daran nichts: Hat das Ergebnis auch einen
/// Text, liefert das Tool ihn als eigenen Abschnitt.
final class SceneOutput extends ToolOutput {
  final List<PainterScene> scenes;

  /// Dateiname ohne Endung beim Speichern.
  final String name;

  /// Was zu sehen ist, für Screenreader und Verlauf.
  @override
  final String display;

  /// Ein ganzes Bild statt kleiner Zeichen: Jede Zeichnung nutzt die Breite,
  /// die da ist.
  final bool large;

  const SceneOutput(
    this.scenes, {
    required this.name,
    required this.display,
    this.large = false,
  });

  @override
  String? get copy => null;
}

/// Eine Koordinate (BUILD-009). `copy` und `display` sind Dezimalgrad in einer
/// Zeile, das versteht jedes Kartenprogramm. Die App zeigt sie zusätzlich im
/// Format, das der Nutzer wählt (UI-219).
final class CoordinateOutput extends ToolOutput {
  final Coordinate coordinate;
  const CoordinateOutput(this.coordinate);

  @override
  String get copy {
    String number(double value) {
      final text = value.toStringAsFixed(10);
      return text.replaceFirst(RegExp(r'0{1,7}$'), '');
    }

    return '${number(coordinate.latitude)}, ${number(coordinate.longitude)}';
  }

  @override
  String get display => copy;
}

/// Mehrere gleichartige Koordinaten in fester Reihenfolge, zum Beispiel die
/// Teilpunkte einer Strecke. `copy` und `display`: eine Zeile je Koordinate.
final class CoordinateListOutput extends ToolOutput {
  final List<Coordinate> coordinates;

  /// Ein weiterer Wert je Koordinate, nur zur Ansicht.
  final ({String labelKey, List<String> values})? details;
  const CoordinateListOutput(this.coordinates, {this.details});

  @override
  String get copy =>
      [for (final c in coordinates) CoordinateOutput(c).copy].join('\n');

  @override
  String get display => copy;
}

/// Eine Karte zum Ergebnis. Zu kopieren gibt es nichts, die Werte stehen in
/// eigenen Abschnitten.
final class MapOutput extends ToolOutput {
  final MapScene scene;
  const MapOutput(this.scene);

  @override
  String? get copy => null;

  /// Die Punkte als Text, für Verlauf und Screenreader.
  @override
  String get display =>
      [for (final p in scene.points) CoordinateOutput(p.coordinate).copy]
          .join(' · ');
}
