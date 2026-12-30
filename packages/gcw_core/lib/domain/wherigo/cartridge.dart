/// Was in einer Wherigo-Cartridge steckt, in der Form, in der es die App
/// anzeigt. Lässt sich als JSON weitergeben.
library;

/// Zeile einer Angabe: Name (Textschlüssel `wherigo.<name>`) und Inhalt.
typedef CartridgeRow = ({String name, String value});

/// Ein Punkt als geografische Breite und Länge.
typedef CartridgePoint = ({double latitude, double longitude});

/// Was eine Cartridge an einer Stelle tut oder zeigt.
enum CartridgeStepKind {
  /// Text einer Meldung.
  text,

  /// Bild einer Meldung; der Inhalt ist der Lua-Name des Mediums.
  image,

  /// Ton, der gespielt wird; der Inhalt ist der Lua-Name des Mediums.
  sound,

  /// Beschriftung eines Knopfs.
  button,

  /// Bedingung, unter der die folgenden, weiter eingerückten Schritte laufen.
  condition,

  /// Sonstiger Befehl in Lua.
  command,
}

/// [depth] zählt die Bedingungen, in denen der Schritt steckt.
typedef CartridgeStep = ({CartridgeStepKind kind, String text, int depth});

enum CartridgeAnswerKind {
  /// Eine bestimmte Antwort. Mit [CartridgeAnswer.hash] ist nur ihr Hash
  /// bekannt.
  answer,

  /// Alle übrigen Antworten.
  otherwise,

  /// Unabhängig von der Antwort.
  always,
}

/// Eine Antwort auf eine Frage und was dann geschieht.
final class CartridgeAnswer {
  const CartridgeAnswer({
    required this.kind,
    this.texts = const [],
    this.hashes = const [],
    this.steps = const [],
  });

  final CartridgeAnswerKind kind;

  /// Antworten im Klartext, auch Vergleiche wie `> 5`.
  final List<String> texts;

  /// Hashwerte von Urwigo mit Antworten, die dazu passen.
  final List<({int hash, List<String> matches})> hashes;
  final List<CartridgeStep> steps;
}

/// Zone, Gegenstand, Person, Aufgabe, Frage, Medium, Meldung oder Variable.
final class CartridgeEntry {
  const CartridgeEntry({
    required this.lua,
    this.name = '',
    this.rows = const [],
    this.details = const [],
    this.points = const [],
    this.center,
    this.media = const [],
    this.answers = const [],
    this.steps = const [],
    this.object,
  });

  /// Name im Lua-Code.
  final String lua;

  /// Name im Spiel.
  final String name;

  /// Angaben für alle und technische Angaben.
  final List<CartridgeRow> rows;
  final List<CartridgeRow> details;

  /// Ecken einer Zone.
  final List<CartridgePoint> points;

  /// Mittelpunkt einer Zone oder Ort eines Gegenstands.
  final CartridgePoint? center;

  /// Lua-Namen von Bild und Symbol.
  final List<String> media;

  final List<CartridgeAnswer> answers;

  /// Inhalt einer Meldung.
  final List<CartridgeStep> steps;

  /// Bei Medien: wo die Datei in der Cartridge steht.
  final ({int offset, int length, String type})? object;
}

/// Die Listen einer Cartridge, in der Reihenfolge der Anzeige.
enum CartridgeSection {
  zones,
  characters,
  items,
  tasks,
  inputs,
  messages,
  timers,
  media,
  variables,
  obfuscation,
}

/// Der gesamte Inhalt einer Cartridge.
final class CartridgeContent {
  const CartridgeContent({
    required this.rows,
    required this.details,
    required this.start,
    required this.sections,
    required this.size,
    required this.bytecode,
    required this.lua,
    required this.readableLua,
    required this.problem,
  });

  final List<CartridgeRow> rows;
  final List<CartridgeRow> details;
  final CartridgePoint? start;
  final Map<CartridgeSection, List<CartridgeEntry>> sections;

  /// Größe der Cartridge in Bytes. Daran erkennt die App, ob eine Datei noch
  /// zu diesem Inhalt gehört.
  final int size;

  /// Wo der übersetzte Lua-Code in der Cartridge steht.
  final ({int offset, int length})? bytecode;

  /// Der Lua-Code, wie er in der Cartridge steht, und mit lesbaren Texten.
  final String lua;
  final String readableLua;

  /// Textschlüssel, wenn sich der Lua-Code nicht oder nicht ganz lesen ließ.
  final String? problem;

  factory CartridgeContent.fromJson(Map<String, Object?> json) =>
      CartridgeContent(
        rows: _rows(json['rows']),
        details: _rows(json['details']),
        start: _point(json['start']),
        sections: {
          for (final section in CartridgeSection.values)
            section: [
              for (final entry in _maps(json[section.name])) _entry(entry),
            ],
        },
        size: json['size']! as int,
        bytecode: switch (json['bytecode']) {
          {'offset': final int offset, 'length': final int length} => (
            offset: offset,
            length: length,
          ),
          _ => null,
        },
        lua: json['lua']! as String,
        readableLua: json['readableLua']! as String,
        problem: json['problem'] as String?,
      );

  Map<String, Object?> toJson() => {
    'rows': _rowsJson(rows),
    'details': _rowsJson(details),
    'start': _pointJson(start),
    for (final MapEntry(:key, :value) in sections.entries)
      key.name: [for (final entry in value) _entryJson(entry)],
    'size': size,
    'bytecode': switch (bytecode) {
      (:final offset, :final length) => {'offset': offset, 'length': length},
      null => null,
    },
    'lua': lua,
    'readableLua': readableLua,
    'problem': problem,
  };
}

Iterable<Map<String, Object?>> _maps(Object? json) =>
    (json as List<Object?>? ?? const []).cast<Map<String, Object?>>();

List<String> _strings(Object? json) =>
    (json as List<Object?>? ?? const []).cast<String>();

List<CartridgeRow> _rows(Object? json) => [
  for (final row in _maps(json))
    (name: row['name']! as String, value: row['value']! as String),
];

List<Map<String, Object?>> _rowsJson(List<CartridgeRow> rows) => [
  for (final (:name, :value) in rows) {'name': name, 'value': value},
];

CartridgePoint? _point(Object? json) => switch (json) {
  {'lat': final num latitude, 'lon': final num longitude} => (
    latitude: latitude.toDouble(),
    longitude: longitude.toDouble(),
  ),
  _ => null,
};

Map<String, Object?>? _pointJson(CartridgePoint? point) =>
    point == null ? null : {'lat': point.latitude, 'lon': point.longitude};

List<CartridgeStep> _steps(Object? json) => [
  for (final step in _maps(json))
    (
      kind: CartridgeStepKind.values.byName(step['kind']! as String),
      text: step['text']! as String,
      depth: step['depth'] as int? ?? 0,
    ),
];

List<Map<String, Object?>> _stepsJson(List<CartridgeStep> steps) => [
  for (final (:kind, :text, :depth) in steps)
    {'kind': kind.name, 'text': text, if (depth > 0) 'depth': depth},
];

CartridgeEntry _entry(Map<String, Object?> json) => CartridgeEntry(
  lua: json['lua']! as String,
  name: json['name'] as String? ?? '',
  rows: _rows(json['rows']),
  details: _rows(json['details']),
  points: [for (final point in _maps(json['points'])) ?_point(point)],
  center: _point(json['center']),
  media: _strings(json['media']),
  answers: [
    for (final answer in _maps(json['answers']))
      CartridgeAnswer(
        kind: CartridgeAnswerKind.values.byName(answer['kind']! as String),
        texts: _strings(answer['texts']),
        hashes: [
          for (final hash in _maps(answer['hashes']))
            (hash: hash['hash']! as int, matches: _strings(hash['matches'])),
        ],
        steps: _steps(answer['steps']),
      ),
  ],
  steps: _steps(json['steps']),
  object: switch (json['object']) {
    {
      'offset': final int offset,
      'length': final int length,
      'type': final String type,
    } =>
      (offset: offset, length: length, type: type),
    _ => null,
  },
);

/// Leeres fehlt, damit die Ausgabe des Servers klein bleibt.
Map<String, Object?> _entryJson(CartridgeEntry entry) => {
  'lua': entry.lua,
  if (entry.name.isNotEmpty) 'name': entry.name,
  if (entry.rows.isNotEmpty) 'rows': _rowsJson(entry.rows),
  if (entry.details.isNotEmpty) 'details': _rowsJson(entry.details),
  if (entry.points.isNotEmpty)
    'points': [for (final point in entry.points) _pointJson(point)],
  if (entry.center != null) 'center': _pointJson(entry.center),
  if (entry.media.isNotEmpty) 'media': entry.media,
  if (entry.answers.isNotEmpty)
    'answers': [
      for (final answer in entry.answers)
        {
          'kind': answer.kind.name,
          if (answer.texts.isNotEmpty) 'texts': answer.texts,
          if (answer.hashes.isNotEmpty)
            'hashes': [
              for (final (:hash, :matches) in answer.hashes)
                {'hash': hash, 'matches': matches},
            ],
          if (answer.steps.isNotEmpty) 'steps': _stepsJson(answer.steps),
        },
    ],
  if (entry.steps.isNotEmpty) 'steps': _stepsJson(entry.steps),
  if (entry.object case final object?)
    'object': {
      'offset': object.offset,
      'length': object.length,
      'type': object.type,
    },
};
