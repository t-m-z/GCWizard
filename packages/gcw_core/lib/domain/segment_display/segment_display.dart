/// Text ↔ Segmente für Anzeigen mit 7, 14 und 16 Segmenten (ARC-027).
///
/// Gemeinsame Logik mehrerer Tools (Segmentanzeigen, Beghilos, Multitool),
/// darum hier und nicht in einem `_common`-Ordner. Übernommen aus der alten App
/// (`science_and_technology/segment_display`); gleiche Eingaben liefern gleiche
/// Ergebnisse.
library;

import 'segment_characters.dart';
import 'segments.dart';

/// Steht im Text für eine Anzeige, die kein bekanntes Zeichen ergibt.
const unknownSegmentCharacter = '\u25a1';

/// Der Dezimalpunkt in der Grundbeschriftung.
const _dot = 'dp';

const _segments7 = ['a', 'b', 'c', 'd', 'e', 'f', 'g', _dot];
const _segments14 = [
  ...['a', 'b', 'c', 'd', 'e', 'f', 'g1', 'g2'],
  ...['h', 'i', 'j', 'k', 'l', 'm', _dot],
];
const _segments16 = [
  ...['a1', 'a2', 'b', 'c', 'd1', 'd2', 'e', 'f', 'g1', 'g2'],
  ...['h', 'i', 'j', 'k', 'l', 'm', _dot],
];

/// Bauart und Beschriftung einer Anzeige.
///
/// Hersteller beschriften dieselben Segmente verschieden. Die Zahl im Namen ist
/// die Zahl der Segmente, der Rest die Beschriftung der inneren Segmente.
/// `…Auto` rät die Beschriftung aus der Eingabe und gilt nur beim Entschlüsseln.
enum SegmentDisplayType {
  seven,
  sevenAuto,
  seven12345678,
  fourteen,
  fourteenAuto,
  fourteenHijG1g2Mlk,
  fourteenPghNjMlk,
  fourteenKmnG1g2Rst,
  fourteenGhjPkNmi,
  fourteenHjkG1g2Nml,
  fourteenHjkGmQpn,
  sixteen,
  sixteenAuto,
  sixteenKmnUpTsr;

  /// Dieselbe Bauart in Grundbeschriftung.
  SegmentDisplayType get base => switch (this) {
    seven || sevenAuto || seven12345678 => seven,
    sixteen || sixteenAuto || sixteenKmnUpTsr => sixteen,
    _ => fourteen,
  };

  bool get isAuto =>
      this == sevenAuto || this == fourteenAuto || this == sixteenAuto;

  Map<String, List<String>> get _segmentsByCharacter => switch (base) {
    seven => sevenSegmentsByCharacter,
    sixteen => sixteenSegmentsByCharacter,
    _ => fourteenSegmentsByCharacter,
  };

  Map<String, String> get _charactersBySegments => switch (base) {
    seven => sevenCharactersBySegments,
    sixteen => sixteenCharactersBySegments,
    _ => fourteenCharactersBySegments,
  };
}

/// Beschriftung → Grundbeschriftung. Die Reihenfolge entscheidet beim Raten
/// ([_detectLabels]): Bei Gleichstand gewinnt der frühere Eintrag.
final Map<SegmentDisplayType, Map<String, String>> _labels = {
  SegmentDisplayType.seven: {for (final s in _segments7) s: s},
  SegmentDisplayType.seven12345678: _pair('1 2 3 4 5 6 7 8', _segments7),
  SegmentDisplayType.fourteen: {for (final s in _segments14) s: s},
  SegmentDisplayType.fourteenHijG1g2Mlk: _pair(
    'a b c d e f g1 g2 h i j m l k dp',
    _segments14,
  ),
  SegmentDisplayType.fourteenPghNjMlk: _pair(
    'a b c d e f n j p g h m l k dp1',
    _segments14,
  ),
  SegmentDisplayType.fourteenKmnG1g2Rst: _pair(
    'a b c d e f g1 g2 k m n r s t dp',
    _segments14,
  ),
  SegmentDisplayType.fourteenGhjPkNmi: _pair(
    'a b c d e f p k g h j n m i dp',
    _segments14,
  ),
  SegmentDisplayType.fourteenHjkG1g2Nml: _pair(
    'a b c d e f g1 g2 h j k n m l dp',
    _segments14,
  ),
  SegmentDisplayType.fourteenHjkGmQpn: _pair(
    'a b c d e f g m h j k q p n dp',
    _segments14,
  ),
  SegmentDisplayType.sixteen: {for (final s in _segments16) s: s},
  SegmentDisplayType.sixteenKmnUpTsr: _pair(
    'a b c d e f g h u p k m n t s r dp',
    _segments16,
  ),
};

/// Ordnet die Namen in [labels] der Reihe nach den [segments] zu.
Map<String, String> _pair(String labels, List<String> segments) =>
    Map.fromIterables(labels.split(' '), segments);

/// Zeigt [input] auf einer Anzeige der Bauart [type].
///
/// Unbekannte Zeichen entfallen. Punkt und Komma leuchten in der Anzeige des
/// Zeichens davor, wenn deren Punkt noch frei ist.
Segments encodeSegment(String input, SegmentDisplayType type) {
  final toLabel = type.isAuto ? null : _toLabel(type);
  final displays = <List<String>>[];

  for (final character in input.toUpperCase().split('')) {
    if (character == '.' || character == ',') {
      if (displays.isEmpty || displays.last.contains(_dot)) {
        displays.add([_dot]);
      } else {
        displays.last.add(_dot);
      }
      continue;
    }
    final segments = type._segmentsByCharacter[character];
    if (segments == null || toLabel == null) continue;
    displays.add([for (final segment in segments) toLabel[segment]!]);
  }
  return Segments(displays);
}

/// Liest Segmentnamen aus [input] und übersetzt sie in Text.
///
/// Alles, was kein Segment von [type] ist, trennt zwei Anzeigen. Das Ergebnis
/// nennt die Segmente in Grundbeschriftung.
SegmentsText decodeSegment(String input, SegmentDisplayType type) {
  if (input.isEmpty) return const SegmentsText([], '');
  final labels = type.isAuto ? _detectLabels(input, type) : _labels[type]!;

  final displays = <List<String>>[];
  var current = <String>{};
  void finishDisplay() {
    if (current.isNotEmpty) displays.add(current.toList()..sort());
    current = {};
  }

  for (final segment in _readSegments(input.toLowerCase(), labels)) {
    if (segment == null) {
      finishDisplay();
    } else {
      current.add(segment);
    }
  }
  finishDisplay();

  final text = [for (final display in displays) _character(display, type)];
  return SegmentsText(displays, text.join());
}

String _character(List<String> display, SegmentDisplayType type) {
  if (display.length == 1 && display.single == _dot) return '.';
  final key = display.where((segment) => segment != _dot).join();
  final character = type._charactersBySegments[key];
  if (character == null) return unknownSegmentCharacter;
  return display.contains(_dot) ? '$character.' : character;
}

/// Die Bauart, die beim Lesen von [input] gilt; `…Auto` wird hier entschieden.
SegmentDisplayType resolveSegmentType(String input, SegmentDisplayType type) {
  if (!type.isAuto) return type;
  final labels = _detectLabels(input, type);
  return _labels.entries.firstWhere((e) => identical(e.value, labels)).key;
}

/// Grundbeschriftung → Beschriftung von [type], in fester Reihenfolge.
Map<String, String> segmentLabels(SegmentDisplayType type) =>
    _toLabel(type.isAuto ? type.base : type);

/// Übersetzt [segments] aus der Grundbeschriftung in die von [type].
Segments mapToVariant(Segments segments, SegmentDisplayType type) {
  if (type == type.base || type.isAuto) return segments;
  final toLabel = _toLabel(type);
  return Segments([
    for (final display in segments.displays)
      [for (final segment in display) toLabel[segment] ?? ''],
  ]);
}

/// Grundbeschriftung → Beschriftung von [type].
Map<String, String> _toLabel(SegmentDisplayType type) => {
  for (final entry in _labels[type]!.entries) entry.value: entry.key,
};

/// Die Beschriftung, in der [input] die meisten Segmente ergibt.
Map<String, String> _detectLabels(String input, SegmentDisplayType type) {
  var best = _labels[type.base]!;
  var bestCount = 0;
  for (final entry in _labels.entries) {
    if (entry.key.base != type.base) continue;
    final count = _readSegments(input, entry.value).nonNulls.length;
    if (count > bestCount) {
      bestCount = count;
      best = entry.value;
    }
  }
  return best;
}

final _digit = RegExp(r'^[0-9]$');

/// Zerlegt [input] in Segmente der Grundbeschriftung; `null` steht für alles,
/// was [labels] nicht kennt.
Iterable<String?> _readSegments(
  String input,
  Map<String, String> labels,
) sync* {
  for (var i = 0; i < input.length;) {
    var length = 1;
    if (input.startsWith('dp1', i) && labels.containsKey('dp1')) {
      length = 3;
    } else if (input.startsWith(_dot, i) && labels.containsKey(_dot)) {
      length = 2;
    } else if (!_digit.hasMatch(input[i]) &&
        input[i] != ' ' &&
        i + 1 < input.length &&
        (input[i + 1] == '1' || input[i + 1] == '2')) {
      // `a1` und `g2` sind Namen, auch wenn diese Anzeige sie nicht kennt.
      length = 2;
    }
    yield labels[input.substring(i, i + length)];
    i += length;
  }
}
