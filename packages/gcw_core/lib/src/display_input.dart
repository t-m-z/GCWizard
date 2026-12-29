/// Eingabe durch Antippen: Zeichen aus leuchtenden Segmenten, Klappen, Armen
/// oder Punkten (`DisplayFieldKind`, COMP-012, ADR-0015).
///
/// Der Wert des Feldes ist lesbarer Text: je Zeichen die Namen der gesetzten
/// Segmente, getrennt durch Leerzeichen, `-` für ein Zeichen ohne Segment.
/// Darum funktionieren Tabs, Verlauf, Links und Server ohne Sonderfall, und man
/// kann statt zu tippen auch schreiben.
library;

import 'painter_scene.dart';

/// Ein Zeichen ohne gesetztes Segment.
const emptyDisplay = '-';

/// Codes statt Segmentnamen. [read] liefert `null` für alles, was kein Code ist,
/// [write] für Zeichen ohne Code. [example] steht in der Fehlermeldung.
typedef DisplayNotation = ({
  Set<String>? Function(String token) read,
  String? Function(Set<String> lit) write,
  String example,
});

/// Beschreibt, was in einem `DisplayFieldKind` zu sehen ist und was ein Tippen
/// bewirkt.
final class DisplayInput {
  /// Namen aller Segmente (Kleinbuchstaben und Ziffern); in dieser Reihenfolge
  /// stehen sie im Text.
  final List<String> segments;

  /// Zeichnung mit den gesetzten Segmenten. Jede Trefferzone trägt den Namen
  /// ihres Segments.
  final PainterScene Function(Set<String> lit) scene;

  /// Welche Segmente nach dem Tippen auf [segment] gesetzt sind.
  final Set<String> Function(Set<String> lit, String segment) tap;

  /// Kürzere Schreibweise eines Zeichens, etwa `703`; ohne sie stehen die Namen
  /// der Segmente im Text.
  final DisplayNotation? notation;

  /// Länge der längeren Seite der Zeichnung in logischen Pixeln.
  final double side;

  const DisplayInput({
    required this.segments,
    required this.scene,
    this.tap = toggleSegment,
    this.notation,
    this.side = 240,
  });

  /// Schaltet genau ein Segment um.
  static Set<String> toggleSegment(Set<String> lit, String segment) =>
      lit.contains(segment) ? lit.difference({segment}) : {...lit, segment};

  /// Liest ein Zeichen; `null`, wenn etwas kein Segment ist.
  Set<String>? readDisplay(String token) {
    if (token == emptyDisplay) return const {};
    if (notation?.read(token) case final lit?) return lit;
    final longestFirst = [...segments]
      ..sort((a, b) => b.length.compareTo(a.length));
    final text = token.toLowerCase().replaceAll(',', '');
    final lit = <String>{};
    for (var i = 0; i < text.length;) {
      final name = longestFirst
          .where((name) => text.startsWith(name, i))
          .firstOrNull;
      if (name == null) return null;
      lit.add(name);
      i += name.length;
    }
    return lit.isEmpty ? null : lit;
  }

  /// Schreibt ein Zeichen.
  String writeDisplay(Iterable<String> lit) {
    final on = lit.toSet();
    if (notation case final notation?) {
      final code = notation.write(on);
      // Nur wenn der Code genau dieses Zeichen ergibt.
      final back = code == null ? null : notation.read(code);
      if (back != null && back.length == on.length && back.containsAll(on)) {
        return code!;
      }
    }
    final text = segments.where(on.contains).join();
    return text.isEmpty ? emptyDisplay : text;
  }

  String write(Iterable<Iterable<String>> displays) =>
      displays.map(writeDisplay).join(' ');

  /// Liest den ganzen Text; `unreadable` nennt das erste unlesbare Zeichen.
  ({List<Set<String>> displays, String? unreadable}) read(String text) {
    final displays = <Set<String>>[];
    for (final token in displayTokens(text)) {
      final display = readDisplay(token);
      if (display == null) return (displays: displays, unreadable: token);
      displays.add(display);
    }
    return (displays: displays, unreadable: null);
  }

  /// Das Zeichen, an dem gerade getippt wird: das letzte, nach einem
  /// Leerzeichen ein neues.
  Set<String> current(String text) => readDisplay(_last(text)) ?? const {};

  /// Der Text nach dem Tippen auf [segment]. Was sich nicht lesen lässt, bleibt
  /// stehen; dahinter beginnt ein neues Zeichen.
  String tapped(String text, String segment) {
    final last = _last(text);
    final display = readDisplay(last);
    if (display == null && last.isNotEmpty) {
      return '$text ${writeDisplay(tap(const {}, segment))}';
    }
    final next = tap(display ?? const {}, segment);
    final before = text.substring(0, text.length - last.length);
    // Ein leeres Zeichen am Ende steht erst da, wenn das nächste beginnt.
    return next.isEmpty ? before : '$before${writeDisplay(next)}';
  }

  /// Schließt das letzte Zeichen ab.
  static String next(String text) =>
      _last(text).isEmpty ? '$text$emptyDisplay ' : '$text ';

  /// Entfernt das letzte Zeichen.
  static String removeLast(String text) {
    final trimmed = text.trimRight();
    return trimmed.substring(0, trimmed.length - _last(trimmed).length);
  }

  static String _last(String text) => text.split(_space).last;
}

final _space = RegExp(r'\s');

/// Die einzelnen Zeichen eines Feldwerts.
List<String> displayTokens(String text) => [
  for (final token in text.split(_space))
    if (token.isNotEmpty) token,
];

/// Ein Tool mit `DisplayFieldKind`. Eine schmale Schnittstelle statt eines
/// Feldes in jedem `Tool` (ISP); die Definition bleibt reine Daten.
abstract interface class HasDisplayInput {
  /// [values] sind die Rohwerte des Formulars, weil die Zeichnung von einer
  /// Auswahl abhängen kann.
  DisplayInput displayInput(Map<String, Object?> values);
}
