/// Sicherung im heutigen Format (STATE-020, ui:ST-207 bis ST-232): Bereiche
/// mit den versionierten Datensätzen des Speichers, unverschlüsseltes JSON.
///
/// [readBackup] prüft die ganze Datei und schreibt nichts, [applyBackup]
/// schreibt alles oder nichts. Nie gesichert werden Tabs und `v1/meta/`.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

/// Bereich einer Sicherung. Die Namen stehen in der Datei.
enum BackupSection {
  settings(['settings/']),
  favorites(['favorites']),
  usage(['usage/', 'usage.searches']),
  history(['history/']),
  toolData(['tool_data/']);

  const BackupSection(this._prefixes);

  /// Anfänge der Schlüssel ohne `v1/`.
  final List<String> _prefixes;

  static BackupSection? of(String key) =>
      values.where((s) => s._prefixes.any(key.startsWith)).firstOrNull;
}

/// `replace` ersetzt die Bereiche, `merge` ergänzt sie.
enum BackupMode { replace, merge }

enum BackupProblem {
  /// Keine Sicherung von GC Wizard.
  invalid,
  tooLarge,

  /// Aus einer neueren App.
  newer,
}

final class BackupException implements Exception {
  const BackupException(this.problem);
  final BackupProblem problem;

  @override
  String toString() => 'BackupException(${problem.name})';
}

/// Größe, ab der eine Datei abgelehnt wird (ui:ST-213).
const backupMaxBytes = 8 * 1024 * 1024;

const _format = 'gcwizard-backup';
const _root = 'v1/';
const _favorites = 'favorites';
const _historyIndex = 'history/index';
const _searches = 'usage.searches';
const _clipboard = 'tool_data/clipboard';
const _map = 'tool_data/coords_openmap';

/// Diese Schlüssel halten eine Liste von Texten, alle anderen einen Text.
const _listKeys = {_favorites, _historyIndex};

/// Datensätze je Bereich: Schlüssel ohne `v1/` → `{v, data}`, Text oder Liste.
typedef BackupData = Map<BackupSection, Map<String, Object>>;

/// Wie viele Einträge [section] in der Datei hat (Vorschau, ui:ST-221).
int backupCount(BackupData backup, BackupSection section) {
  final records = backup[section] ?? const {};
  return switch (section) {
    BackupSection.favorites => _texts(records[_favorites]).length,
    BackupSection.history => _texts(records[_historyIndex]).length,
    _ => records.length,
  };
}

/// Der Inhalt der Datei. Die Zwischenablage kommt nur mit [clipboard] hinein.
Future<List<int>> writeBackup(
  KeyValueStore store, {
  required Set<BackupSection> sections,
  required bool clipboard,
  required DateTime now,
  String? appVersion,
}) async {
  final BackupData data = {for (final section in sections) section: {}};
  for (final key in (await _keys(store)).toList()..sort()) {
    final section = data[BackupSection.of(key)];
    if (section == null || key == _clipboard && !clipboard) continue;
    if (await _read(store, key) case final value?) {
      section[key] = _toFile(value);
    }
  }
  final bytes = utf8.encode(
    jsonEncode({
      'format': _format,
      'version': 1,
      'createdAt': now.toUtc().toIso8601String(),
      'app': {'version': ?appVersion, 'schema': 1},
      'sections': {
        for (final MapEntry(:key, :value) in data.entries) key.name: value,
      },
    }),
  );
  if (bytes.length > backupMaxBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  return bytes;
}

/// Liest und prüft eine Datei; `null`, wenn sie nicht das heutige Format hat.
/// Datensätze, die zu keinem Bereich gehören oder kaputt sind, entfallen.
BackupData? readBackup(List<int> bytes) {
  if (bytes.length > backupMaxBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
  if (json is! Map<String, Object?> || json['format'] != _format) return null;
  final version = json['version'];
  if (version is int && version > 1) {
    throw const BackupException(BackupProblem.newer);
  }
  final sections = json['sections'];
  if (version != 1 || sections is! Map<String, Object?>) {
    throw const BackupException(BackupProblem.invalid);
  }
  return {
    for (final section in BackupSection.values)
      if (sections[section.name] case final Map<String, Object?> records)
        section: _checked(section, records),
  };
}

Map<String, Object> _checked(
  BackupSection section,
  Map<String, Object?> records,
) {
  final checked = <String, Object>{};
  for (final MapEntry(:key, :value) in records.entries) {
    if (BackupSection.of(key) != section) continue;
    if (_listKeys.contains(key)) {
      if (value is List<Object?>) checked[key] = _texts(value);
    } else if (value is String) {
      // Schlichte Texte gibt es nur in den Einstellungen.
      if (section == BackupSection.settings) checked[key] = value;
    } else if (value case {'v': final int v, 'data': Object()}) {
      if (v > 1) throw const BackupException(BackupProblem.newer);
      checked[key] = value;
    }
  }
  if (section == BackupSection.history) {
    checked[_historyIndex] = [
      for (final id in _texts(checked[_historyIndex]))
        if (checked.containsKey('history/$id')) id,
    ];
  }
  return checked;
}

/// Schreibt die [sections] aus [backup]. Scheitert etwas, stehen danach wieder
/// die alten Werte da, und der Fehler geht weiter (ui:ST-222).
Future<void> applyBackup(
  KeyValueStore store,
  BackupData backup, {
  required Set<BackupSection> sections,
  required BackupMode mode,
}) async {
  final before = <String, Object>{
    for (final key in await _keys(store))
      if (sections.contains(BackupSection.of(key)))
        key: ?await _read(store, key),
  };
  final after = <String, Object>{};
  for (final section in sections) {
    final records = backup[section];
    if (records == null) continue;
    final old = {
      for (final MapEntry(:key, :value) in before.entries)
        if (BackupSection.of(key) == section) key: value,
    };
    after.addAll(switch (mode) {
      // Fehlt die Zwischenablage in der Datei, bleibt die vorhandene.
      BackupMode.replace => {_clipboard: ?old[_clipboard], ...records},
      BackupMode.merge => _merge(section, old, records),
    });
  }
  final touched = {
    for (final section in sections)
      if (backup.containsKey(section)) section,
  };
  final done = <String>[];
  try {
    for (final MapEntry(:key, :value) in after.entries) {
      done.add(key);
      await _write(store, key, value);
    }
    for (final key in before.keys) {
      if (after.containsKey(key)) continue;
      if (!touched.contains(BackupSection.of(key))) continue;
      done.add(key);
      await store.remove('$_root$key');
    }
  } on Object {
    // Erst entfernen, dann schreiben: So reicht der Platz im Speicher.
    for (final key in done) {
      await store.remove('$_root$key');
    }
    for (final key in done) {
      if (before[key] case final value?) await _write(store, key, value);
    }
    rethrow;
  }
}

/// Alles löschen, was diese App gespeichert hat (STATE-021).
Future<void> eraseAll(KeyValueStore store) async {
  for (final key in await _keys(store)) {
    await store.remove('$_root$key');
  }
}

Map<String, Object> _merge(
  BackupSection section,
  Map<String, Object> old,
  Map<String, Object> added,
) => {
  ...old,
  ...switch (section) {
    BackupSection.settings => added,
    BackupSection.favorites => {
      _favorites: {
        ..._texts(old[_favorites]),
        ..._texts(added[_favorites]),
      }.toList(),
    },
    BackupSection.usage => {
      for (final MapEntry(:key, :value) in added.entries)
        key: key == _searches
            ? _mergeSearches(old[key], value)
            : _mergeUsage(old[key], value),
    },
    BackupSection.history => {
      ...added,
      _historyIndex: _mergeHistory({...old, ...added}),
    },
    BackupSection.toolData => {
      for (final MapEntry(:key, :value) in added.entries)
        key: _mergeToolData(key, old[key], value),
    },
  },
};

/// Je Tool der höhere Zähler und die spätere Zeit.
Object _mergeUsage(Object? old, Object added) {
  final (a, b) = (_data(old), _data(added));
  if (a is! Map<String, Object?>) return added;
  if (b is! Map<String, Object?>) return old!;
  final counts = [a['count'], b['count']].whereType<int>().toList()..sort();
  final times = [
    for (final time in [a['lastUsed'], b['lastUsed']])
      if (time is String) ?DateTime.tryParse(time),
  ]..sort();
  return _record({
    'count': ?counts.lastOrNull,
    'lastUsed': ?times.lastOrNull?.toIso8601String(),
  });
}

/// Eigene Begriffe zuerst. Wie viele bleiben, entscheidet `RecentSearches`.
Object _mergeSearches(Object? old, Object added) {
  final seen = <String>{};
  return _record({
    'items': [
      for (final data in [_data(old), _data(added)])
        if (data case {'items': final List<Object?> items})
          for (final term in items.whereType<String>())
            if (seen.add(term.toLowerCase())) term,
    ],
  });
}

/// Alle Einträge, neueste zuerst. Ohne lesbare Zeit steht einer am Ende.
List<String> _mergeHistory(Map<String, Object> records) {
  DateTime time(String id) => switch (_data(records['history/$id'])) {
    {'at': final String at} => DateTime.tryParse(at) ?? DateTime(0),
    _ => DateTime(0),
  };
  final ids = [
    for (final key in records.keys)
      if (key != _historyIndex) key.substring('history/'.length),
  ];
  final times = {for (final id in ids) id: time(id)};
  return ids..sort((a, b) => times[b]!.compareTo(times[a]!));
}

Object _mergeToolData(String key, Object? old, Object added) {
  final (a, b) = (_data(old), _data(added));
  if (a == null) return added;
  if (key == _map) {
    final drawing = readDrawing(a), more = readDrawing(b);
    if (drawing == null || more == null) return added;
    drawing
      ..addAll(more)
      ..mergeEqual();
    return _record(jsonDecode(writeDrawing(drawing)));
  }
  if (a is! List<Object?> || b is! List<Object?>) return added;
  final mine = a.whereType<Map<String, Object?>>().toList();
  final theirs = b.whereType<Map<String, Object?>>().toList();
  bool all(String field) =>
      [...mine, ...theirs].every((item) => item[field] is String);
  if (key == _clipboard) return _record(_mergeClipboard(mine, theirs));
  if (all('name')) return _record(_mergeNamed(mine, theirs));
  // Ohne Namen ist die Liste eine Einheit, etwa die Auswahl des Multi-Decoders.
  return added;
}

/// Gleicher Name: Die Sicherung gewinnt, die übrigen bleiben. Die Nummern
/// gelten nur auf einem Gerät und taugen nicht zum Vergleich.
List<Object?> _mergeNamed(
  List<Map<String, Object?>> mine,
  List<Map<String, Object?>> theirs,
) {
  final items = [...mine];
  final ids = {for (final item in mine) item['id']};
  for (final item in theirs) {
    final name = item['name']! as String;
    final i = name.isEmpty
        ? -1
        : items.indexWhere((other) => other['name'] == name);
    if (i >= 0) {
      items[i] = {...item, 'id': ?items[i]['id']};
      continue;
    }
    var id = item['id'];
    if (id is int) {
      while (!ids.add(id)) {
        id = (id! as int) + 1;
      }
    }
    items.add({...item, 'id': ?id});
  }
  return items;
}

/// Neueste zuerst, jeder Text einmal.
List<Object?> _mergeClipboard(
  List<Map<String, Object?>> mine,
  List<Map<String, Object?>> theirs,
) {
  int created(Map<String, Object?> item) => switch (item['created']) {
    final int ms => ms,
    _ => 0,
  };
  final items = [...mine, ...theirs]
    ..sort((a, b) => created(b).compareTo(created(a)));
  final texts = <Object?>{}, ids = <Object?>{};
  return [
    for (final item in items)
      if (texts.add(item['text']))
        ids.add(item['id']) ? item : {...item, 'id': '${item['id']}-2'},
  ];
}

Future<Iterable<String>> _keys(KeyValueStore store) async => [
  for (final key in await store.keys())
    if (key.startsWith(_root)) key.substring(_root.length),
];

/// Rohwert des Speichers: Text oder Liste von Texten.
Future<Object?> _read(KeyValueStore store, String key) =>
    _listKeys.contains(key)
    ? store.readStringList('$_root$key')
    : store.readString('$_root$key');

Future<void> _write(KeyValueStore store, String key, Object value) =>
    switch (value) {
      final List<String> texts => store.writeStringList('$_root$key', texts),
      final String text => store.writeString('$_root$key', text),
      _ => store.writeString('$_root$key', jsonEncode(value)),
    };

/// Datensätze stehen als JSON in der Datei, nicht als Text im Text.
Object _toFile(Object value) {
  if (value is! String) return value;
  try {
    if (jsonDecode(value) case final Map<String, Object?> record
        when record['v'] is int && record['data'] != null) {
      return record;
    }
  } on FormatException {
    // schlichter Text, zum Beispiel eine Einstellung
  }
  return value;
}

Object _record(Object? data) => {'v': 1, 'data': data};

/// `data` eines Datensatzes aus Speicher oder Datei.
Object? _data(Object? value) => switch (value == null ? null : _toFile(value)) {
  {'v': 1, 'data': final Object data} => data,
  _ => null,
};

List<String> _texts(Object? value) =>
    value is List<Object?> ? value.whereType<String>().toList() : const [];
