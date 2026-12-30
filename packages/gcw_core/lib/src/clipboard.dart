/// App-Zwischenablage (UI-Spec 06 ST-131–137, STATE-030, STATE-039).
///
/// **Warum eine eigene Zwischenablage neben der des Systems?** Beim Rätseln
/// kopiert man viele Zwischenergebnisse. Die Systemzwischenablage hält nur den
/// letzten Text, und im Web braucht Lesen eine Browser-Berechtigung. Die
/// App-Zwischenablage merkt sich die letzten Einträge, funktioniert ohne
/// Berechtigung und **ergänzt** das System-Einfügen, statt es zu ersetzen (D7).
///
/// Reines Dart im Kern: Die Liste, die Grenzen und die Ablage sind Logik ohne
/// Flutter (testbar, auch im Server nutzbar). Das System-Clipboard bedient nur
/// die App (`ui_kit/gcw_text_input.dart`, `ui_kit/gcw_result.dart`).
library;

import 'dart:convert';

import 'key_value_store.dart';
import 'retention.dart';

/// Ein Eintrag: stabile `id`, Text, Zeitpunkt (ms UTC).
final class ClipboardEntry {
  final String id;
  final String text;
  final DateTime created;
  const ClipboardEntry(this.id, this.text, this.created);

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'created': created.toUtc().millisecondsSinceEpoch,
  };

  /// `null` bei kaputten Daten (ERR-004: nichts erfinden).
  static ClipboardEntry? fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'text': final String text,
      'created': final int ms,
    }) {
      return ClipboardEntry(
        id,
        text,
        DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      );
    }
    return null;
  }
}

final class ClipboardService {
  ClipboardService(
    this._store, {
    required DateTime Function() now,
    required String Function() newId,
  }) : _now = now,
       _newId = newId;

  final KeyValueStore _store;
  final DateTime Function() _now;
  final String Function() _newId;

  static const _key = 'v1/tool_data/clipboard';

  /// Stand im Speicher: dd liest die Ablage nur beim ersten Mal und parst
  /// sie nie bei jedem Kopieren neu (STATE-047 sinngemäß, ADR-0050).
  List<ClipboardEntry>? _cache;

  /// Einträge, neueste zuerst. Aufgeräumt wird nur in [cleanUp], nicht hier.
  Future<List<ClipboardEntry>> load() async => _cache = await _read();

  /// Merkt sich einen kopierten Text. Doppelte Texte rücken nach vorn,
  /// statt zweimal zu erscheinen. Leere Texte werden ignoriert.
  Future<List<ClipboardEntry>> add(String text) async {
    if (text.isEmpty) return load();
    final entries = [
      ClipboardEntry(_newId(), text, _now()),
      ...(_cache ??= await _read()).where((e) => e.text != text),
    ];
    return _write(entries);
  }

  /// Nimmt [added] mit ihrem Zeitpunkt auf, zum Beispiel aus einer Sicherung.
  /// Bei gleichem Text bleibt der vorhandene Eintrag.
  Future<List<ClipboardEntry>> addAll(Iterable<ClipboardEntry> added) async {
    final entries = [...await load()];
    final texts = {'', for (final e in entries) e.text};
    for (final entry in added) {
      if (texts.add(entry.text)) entries.add(entry);
    }
    entries.sort((a, b) => b.created.compareTo(a.created));
    return _write(entries);
  }

  /// Ersetzt den Text eines Eintrags; Platz und Zeitpunkt bleiben. Ein anderer
  /// Eintrag mit demselben Text entfällt. Leerer Text ändert nichts.
  Future<List<ClipboardEntry>> update(String id, String text) async {
    final all = await load();
    if (text.isEmpty) return all;
    return _write([
      for (final e in all)
        if (e.id == id)
          ClipboardEntry(id, text, e.created)
        else if (e.text != text)
          e,
    ]);
  }

  Future<List<ClipboardEntry>> remove(String id) async =>
      _write((await load()).where((e) => e.id != id).toList());

  Future<List<ClipboardEntry>> _write(List<ClipboardEntry> entries) async {
    await _store.writeString(
      _key,
      jsonEncode({
        'v': 1,
        'data': [for (final e in entries) e.toJson()],
      }),
    );
    return _cache = entries;
  }

  Future<void> clear() async {
    await _store.remove(_key);
    _cache = null;
  }

  /// Räumt nach [days] / [entries] auf (0 = Kriterium aus, siehe retentionDrops).
  /// Läuft beim App-Start und nach einer geänderten
  /// Einstellung, **nicht** bei jedem [add]. Liefert die Zahl entfernter Einträge.
  Future<int> cleanUp({required int days, required int entries}) async {
    final all = await _read();
    final drops = retentionDrops(
      all,
      timeOf: (e) => e.created,
      days: days,
      entries: entries,
      now: _now(),
    );
    if (drops.isEmpty) return 0;
    final dropped = Set<ClipboardEntry>.identity()..addAll(drops);
    final kept = all.where((e) => !dropped.contains(e)).toList();
    await _write(kept);
    return drops.length;
  }

  Future<List<ClipboardEntry>> _read() async {
    final raw = await _store.readString(_key);
    if (raw == null) return [];
    try {
      if (jsonDecode(raw) case {'v': 1, 'data': final List<Object?> data}) {
        return [
          for (final item in data)
            if (ClipboardEntry.fromJson(item) case final entry?) entry,
        ];
      }
    } on FormatException {
      // kaputte Ablage: leer beginnen
    }
    return [];
  }
}
