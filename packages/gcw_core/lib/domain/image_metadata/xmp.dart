/// XMP: Angaben als XML, wie sie Bildprogramme in die Datei schreiben.
library;

import 'exif.dart';

/// Längere XMP-Texte liest das Tool nicht.
const xmpLimit = 2000000;

final _tag = RegExp(
  r'''<!--[\s\S]*?-->|<[?!][^>]*>|<(/?)([\w:.-]+)((?:[^>"'/]|"[^"]*"|'[^']*'|/(?!>))*)(/?)>''',
);
final _attribute = RegExp(r'''([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
final _entity = RegExp('&(#x[0-9a-fA-F]{1,6}|#[0-9]{1,7}|[a-z]+);');

/// Alle Angaben aus [xml] in ihrer Reihenfolge. Mehrere Werte einer Liste stehen
/// mit Komma hintereinander.
List<MetadataEntry> readXmp(String xml) {
  final values = <String, List<String>>{};
  void add(String name, String text) {
    final value = _plain(text).trim();
    if (value.isNotEmpty) (values[name] ??= []).add(value);
  }

  // Offene Elemente. Listen (`rdf:Bag`, `rdf:li` …) gehören zu dem Element
  // darüber.
  final open = <String>[];
  var textStart = 0;
  for (final tag in _tag.allMatches(xml)) {
    final name = tag[2];
    if (name == null) continue;
    if (tag[1] == '/') {
      final owner = open.lastWhere((n) => !_isFrame(n), orElse: () => '');
      // Leerraum zwischen zwei Endmarken fällt in `add` weg.
      if (owner.isNotEmpty) add(owner, xml.substring(textStart, tag.start));
      final at = open.lastIndexOf(name);
      if (at >= 0) open.length = at;
    } else {
      for (final a in _attribute.allMatches(tag[3]!)) {
        final key = a[1]!;
        if (!_isFrame(key)) add(key, a[2] ?? a[3]!);
      }
      if (tag[4] != '/') open.add(name);
    }
    textStart = tag.end;
  }
  return [
    for (final MapEntry(:key, :value) in values.entries)
      (name: key, value: value.join(', ')),
  ];
}

/// Gerüst ohne eigene Bedeutung.
bool _isFrame(String name) =>
    name.startsWith('rdf:') ||
    name.startsWith('x:') ||
    name.startsWith('xmlns') ||
    name.startsWith('xml:');

String _plain(String text) => text.replaceAllMapped(_entity, (m) {
  final name = m[1]!;
  if (name.startsWith('#')) {
    final code = name.startsWith('#x')
        ? int.parse(name.substring(2), radix: 16)
        : int.parse(name.substring(1));
    return code > 0 && code <= 0x10FFFF ? String.fromCharCode(code) : m[0]!;
  }
  return const {
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
      }[name] ??
      m[0]!;
});

final _angle = RegExp(
  r'^(\d{1,3}),(\d{1,2}(?:\.\d+)?)(?:,(\d{1,2}(?:\.\d+)?))?([NSEW])$',
);

/// Position aus `exif:GPSLatitude` und `exif:GPSLongitude`, zum Beispiel
/// `37,53.1N`.
({double latitude, double longitude})? xmpPosition(List<MetadataEntry> xmp) {
  double? read(String name, String negative) {
    for (final entry in xmp) {
      if (entry.name != name) continue;
      final match = _angle.firstMatch(entry.value);
      if (match == null) return null;
      final value =
          double.parse(match[1]!) +
          double.parse(match[2]!) / 60 +
          double.parse(match[3] ?? '0') / 3600;
      return match[4] == negative ? -value : value;
    }
    return null;
  }

  return position(
    read('exif:GPSLatitude', 'S'),
    read('exif:GPSLongitude', 'W'),
  );
}
