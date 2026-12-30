/// Eigene Sammlung eines Tools, zum Beispiel gespeicherte Formelgruppen
/// (STATE-005/008): `v1/tool_data/<toolId>` mit `{"v": 1, "data": …}`.
///
/// Feldwerte gehören nicht hierher, die stehen im Tab und im Verlauf.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

final class ToolDataStore {
  ToolDataStore(this._store, String toolId) : _key = 'v1/tool_data/$toolId';

  final KeyValueStore _store;
  final String _key;

  /// Die gespeicherten Daten oder `null`. Kaputte Daten und solche aus einer
  /// neueren App werfen eine `FormatException`; der Aufrufer darf sie dann
  /// nicht überschreiben (STATE-011).
  Future<Object?> read() async {
    final raw = await _store.readString(_key);
    if (raw == null) return null;
    if (jsonDecode(raw) case {'v': 1, 'data': final Object data}) return data;
    throw const FormatException('tool_data');
  }

  Future<void> write(Object data) =>
      _store.writeString(_key, jsonEncode({'v': 1, 'data': data}));
}
