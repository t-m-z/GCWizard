/// Die eigene Auswahl von Decodern: Reihenfolge, Einstellungen, Speicher.
library;

import 'package:gcw_core/gcw_core.dart';

import '../../../src/tool_data.dart';

/// Ein Decoder der Auswahl mit fester Nummer (EXT-029).
typedef SelectedDecoder = ({int id, MultiToolInstance instance});

/// So steht die Auswahl im Feld `decoders`.
String textOf(List<SelectedDecoder> items) =>
    items.map((item) => '${item.instance}').join('\n');

/// Liest das Feld `decoders`; `null`, wenn eine Zeile nicht stimmt.
List<SelectedDecoder>? selectionOf(String text) {
  final items = <SelectedDecoder>[];
  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    final instance = MultiToolInstance.read(line, multiToolMembers);
    if (instance == null) return null;
    items.add((id: items.length + 1, instance: instance));
  }
  return items;
}

/// Die Standardauswahl der alten App.
List<SelectedDecoder> standardSelection() => [
  for (final (i, instance) in standardInstances(multiToolMembers).indexed)
    (id: i + 1, instance: instance),
];

int freeId(List<SelectedDecoder> items) =>
    items.fold(0, (id, item) => item.id > id ? item.id : id) + 1;

/// Speichert die Auswahl unter `v1/tool_data/multi_tool`. Leer heißt:
/// Standardauswahl.
final class SelectionStore {
  SelectionStore(this._data);

  final ToolDataStore _data;
  Future<void> _last = Future.value();

  /// Einträge, die diese App nicht kennt, fehlen im Ergebnis.
  Future<List<SelectedDecoder>> load() async => switch (await _data.read()) {
    final List<Object?> items => [for (final item in items) ?_read(item)],
    null => [],
    _ => throw const FormatException('multi_tool'),
  };

  static SelectedDecoder? _read(Object? data) {
    if (data case {
      'id': final int id,
      'member': final String member,
      'options': final Map<String, Object?> options,
    }) {
      final instance = MultiToolInstance.read(
        [
          member,
          for (final MapEntry(:key, :value) in options.entries) '$key=$value',
        ].join(' '),
        multiToolMembers,
      );
      if (instance != null) return (id: id, instance: instance);
    }
    return null;
  }

  /// Schreibt nacheinander, damit der letzte Stand gewinnt.
  Future<void> save(List<SelectedDecoder> items) {
    final result = _last.then(
      (_) => _data.write([
        for (final (:id, :instance) in items)
          {'id': id, 'member': instance.member.id, 'options': instance.values},
      ]),
    );
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}
