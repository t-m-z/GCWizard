/// Daten des Rahmens, die auch die Einstellungen brauchen: Verlauf, letzte
/// Nutzung, Koordinatenformat und Aufräum-Regeln.
///
/// Warum nicht im `TabHost`? Die Einstellungen haben eine eigene Adresse und
/// können ohne den Rahmen als Aufrufer entstehen. Beide hören auf dieses
/// Objekt (`ChangeNotifier`) und bleiben so ohne Rückrufe gleich.
library;

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import 'history.dart';
import 'recent_searches.dart';
import 'retention_settings.dart';
import 'services.dart';
import 'start_settings.dart';
import 'tool_list_texts.dart';
import 'tool_sort.dart';

/// Einheiten für die Vorgabe der Längenfelder, Meter zuerst.
List<UnitInfo> get lengthUnits => catalogs.unitCategories
    .firstWhere((category) => category.key == 'length')
    .units;

class FrameData extends ChangeNotifier {
  FrameData(this._services) {
    ready = reload();
  }

  final AppServices _services;
  static const _coordinateKey = 'v1/settings/coord.default';
  static const _subtypeKey = 'v1/settings/coord.default_subtype';
  static const _lengthKey = 'v1/settings/length_unit';
  static const _ellipsoidKey = 'v1/settings/coord.ellipsoid';

  /// Fertig, sobald Verlauf und Einstellungen gelesen sind.
  late final Future<void> ready;

  List<HistoryEntry> history = const [];

  /// Je ID aus `stateIdOf`: Mitglieder einer Familie zählen einzeln.
  Map<String, DateTime> lastUsed = const {};

  /// [lastUsed] je Tool; bei Familien zählt das zuletzt benutzte Mitglied.
  Map<String, DateTime> get lastUsedByTool {
    final result = <String, DateTime>{};
    for (final MapEntry(key: id, value: at) in lastUsed.entries) {
      result.update(
        id.split('/').first,
        (known) => at.isAfter(known) ? at : known,
        ifAbsent: () => at,
      );
    }
    return result;
  }

  /// Wie oft je Tool-ID benutzt („Häufig benutzt“).
  Map<String, int> usageCounts = const {};

  /// [usageCounts] je Tool; bei Familien die Summe der Mitglieder.
  Map<String, int> get usageCountsByTool {
    final result = <String, int>{};
    for (final MapEntry(key: id, value: count) in usageCounts.entries) {
      result.update(
        id.split('/').first,
        (known) => known + count,
        ifAbsent: () => count,
      );
    }
    return result;
  }

  /// „Zuletzt gesucht“, neuester Begriff zuerst.
  List<String> searches = const [];
  late final _searches = RecentSearches(_services.storage);

  /// Vorgabe für Koordinaten, samt Untertyp (z. B. GK 4).
  CoordinateFormatInfo coordinateFormat = catalogs.defaultFormat!;

  /// Vorgabe für Längenfelder: Schlüssel aus der Einheiten-Kategorie `length`.
  String lengthUnit = lengthUnits.first.key;

  /// Vorgabe für `ellipsoidField`.
  String ellipsoid = Ellipsoid.wgs84.name;
  RetentionSettings retention = const RetentionSettings();
  StartSettings start = const StartSettings();

  /// Voreinstellung für Werkzeuglisten und Favoriten (ui:ST-87).
  ToolSort toolSort = ToolSort.alphabetical;

  /// Beschreibung und Beispiel in den Toollisten (ui:ST-167/168).
  ToolListTexts toolListTexts = const ToolListTexts();
  bool _disposed = false;

  /// Liest alles neu, auch nach dem Laden einer Sicherung.
  Future<void> reload() async {
    await Future.wait([
      // Aufräumen einmal beim Start, danach erst den Verlauf laden.
      _services.cleanUp().then((_) async {
        final stored = await RetentionSettings.load(_services.storage);
        final entries = await _services.history.load();
        _update(() {
          retention = stored;
          history = entries;
        });
      }),
      _services.usage.lastUsed().then((v) => _update(() => lastUsed = v)),
      _services.usage.load().then((v) => _update(() => usageCounts = v)),
      StartSettings.load(_services.storage)
          .then((v) => _update(() => start = v)),
      ToolSort.load(_services.storage).then((v) => _update(() => toolSort = v)),
      ToolListTexts.load(_services.storage)
          .then((v) => _update(() => toolListTexts = v)),
      _searches.load().then((v) => _update(() => searches = v)),
      _loadCoordinateFormat(),
      _services.storage.readString(_lengthKey).then((stored) {
        if (lengthUnits.any((unit) => unit.key == stored)) {
          _update(() => lengthUnit = stored!);
        }
      }),
      _services.storage.readString(_ellipsoidKey).then((stored) {
        if (stored != null && Ellipsoid.tryParse(stored) != null) {
          _update(() => ellipsoid = stored);
        }
      }),
    ]);
  }

  void _update(VoidCallback change) {
    if (_disposed) return;
    change();
    notifyListeners();
  }

  /// Jüngster gespeicherter Stand (für „Fortsetzen“): des Mitglieds [member]
  /// oder, ohne [member], des ganzen Tools.
  HistoryEntry? lastOf(String toolId, {String? member}) => history
      .where(
        (e) => member == null
            ? e.toolId.split('/').first == toolId
            : e.toolId == '$toolId/$member',
      )
      .firstOrNull;

  Future<void> addHistory(HistoryEntry entry) async {
    final save = start.saveHistory;
    // Schreibt nur Satz + Index (STATE-047). Die Zähler laufen auch ohne Verlauf.
    if (save) await _services.history.add(entry);
    final counts = await _services.usage.increment(entry.toolId);
    final times = await _services.usage.lastUsed();
    _update(() {
      if (save) history = [entry, ...history.where((e) => e.id != entry.id)];
      lastUsed = times;
      usageCounts = counts;
    });
  }

  Future<void> addSearch(String query) async {
    final items = await _searches.add(query);
    _update(() => searches = items);
  }

  /// Verlauf und „Zuletzt gesucht“.
  Future<void> clearHistory() async {
    await _services.history.clear();
    await _searches.clear();
    _update(() {
      history = const [];
      searches = const [];
    });
  }

  Future<void> clearUsage() async {
    await _services.usage.clear();
    _update(() {
      lastUsed = const {};
      usageCounts = const {};
    });
  }

  /// Nur bekannte Formate; ein altes, entferntes bleibt beim Standard.
  Future<void> _loadCoordinateFormat() async {
    final key = await _services.storage.readString(_coordinateKey);
    final subtype = await _services.storage.readString(_subtypeKey);
    if (coordinateFormatByKey(key ?? '') case final format?) {
      _update(() => coordinateFormat = format.withDefaultSubtype(subtype));
    }
  }

  Future<void> setLengthUnit(String key) async {
    _update(() => lengthUnit = key);
    await _services.storage.writeString(_lengthKey, key);
  }

  Future<void> setCoordinateFormat(
    CoordinateFormatInfo format, [
    String? subtype,
  ]) async {
    _update(() => coordinateFormat = format.withDefaultSubtype(subtype));
    await _services.storage.writeString(_coordinateKey, format.key);
    if (subtype == null) {
      await _services.storage.remove(_subtypeKey);
    } else {
      await _services.storage.writeString(_subtypeKey, subtype);
    }
  }

  Future<void> setEllipsoid(String name) async {
    _update(() => ellipsoid = name);
    await _services.storage.writeString(_ellipsoidKey, name);
  }

  Future<void> setStart(StartSettings value) async {
    _update(() => start = value);
    await value.save(_services.storage);
  }

  Future<void> setToolSort(ToolSort value) async {
    _update(() => toolSort = value);
    await value.save(_services.storage);
  }

  Future<void> setToolListTexts(ToolListTexts value) async {
    _update(() => toolListTexts = value);
    await value.save(_services.storage);
  }

  Future<void> setRetention(RetentionSettings value) async {
    _update(() => retention = value);
    await _services.saveRetention(value);
    final entries = await _services.history.load();
    _update(() => history = entries);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
