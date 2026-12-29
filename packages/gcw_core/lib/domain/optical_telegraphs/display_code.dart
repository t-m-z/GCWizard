/// Codetabelle für Zeichen aus Segmenten, Klappen, Armen oder Punkten.
library;

/// Ein Zeichen aus der Tabelle: der Text und die gesetzten Segmente, durch
/// Leerzeichen getrennt.
typedef DisplaySign = (String text, String segments);

/// Steht im Text für ein Zeichen, das die Tabelle nicht kennt.
const unknownDisplay = '\u25a1';

final class DisplayCode {
  final Map<String, List<String>> _segments = {};
  final Map<String, List<String>> _texts = {};
  late final List<String> _longestFirst;

  /// [readOnly] sind weitere Zeichen, die nur beim Lesen gelten.
  DisplayCode(
    List<DisplaySign> signs, {
    List<DisplaySign> readOnly = const [],
  }) {
    for (final (text, segments) in signs) {
      _segments[text] = _split(segments);
    }
    for (final (text, segments) in [...signs, ...readOnly]) {
      _texts.putIfAbsent(_key(_split(segments)), () => []).add(text);
    }
    _longestFirst = _segments.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
  }

  static List<String> _split(String segments) =>
      segments.isEmpty ? const [] : segments.split(' ');

  /// Die Reihenfolge der Segmente spielt keine Rolle.
  static String _key(Iterable<String> segments) =>
      (segments.toList()..sort()).join(' ');

  /// Segmente eines Zeichens; `null`, wenn es die Tabelle nicht kennt.
  List<String>? segmentsOf(String text) => _segments[text];

  /// Alle Bedeutungen; die übliche steht zuletzt.
  List<String> textsOf(Iterable<String> segments) =>
      _texts[_key(segments)] ?? const [];

  /// Schreibt [text]; was die Tabelle nicht kennt, entfällt. Mit [words] gelten
  /// auch Zeichen aus mehreren Buchstaben wie `SCH`.
  List<List<String>> encode(String text, {bool words = false}) {
    final input = text.toUpperCase();
    final displays = <List<String>>[];
    for (var i = 0; i < input.length;) {
      final sign = _longestFirst
          .where((s) => words || s.length == 1)
          .where((s) => input.startsWith(s, i))
          .firstOrNull;
      if (sign != null) displays.add(_segments[sign]!);
      i += sign?.length ?? 1;
    }
    return displays;
  }
}
