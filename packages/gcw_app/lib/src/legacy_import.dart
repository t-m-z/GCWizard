/// Daten der alten App übernehmen (STATE-017, EXT-031): beim ersten Start nach
/// dem Update oder aus einer Sicherungsdatei. Beide haben dieselbe Form, die
/// alten Einstellungsschlüssel mit ihren Werten.
///
/// Die alten Schlüssel bleiben stehen (STATE-046). So lässt sich später noch
/// holen, was heute keinen Platz hat ([LegacyUse.later]).
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

import 'app_scope.dart' show FontSizeLevel;
import 'frame_data.dart' show lengthUnits;
import 'legacy_decoders.dart';
import 'legacy_formulas.dart';
import 'legacy_map.dart';
import 'legacy_records.dart';
import 'legacy_saved_inputs.dart';
import 'prefs_key_value_store.dart';
import 'retention_settings.dart';
import 'services.dart';
import 'start_settings.dart';
import 'tool_list_texts.dart';
import 'tool_sort.dart';

enum LegacyUse {
  /// Wird übernommen.
  taken,

  /// Daten des Nutzers, für die es im Neubau noch keinen Platz gibt.
  later,

  /// Bewusst verworfen: Die Einstellung gibt es nicht mehr, oder sie ist
  /// schnell neu gewählt.
  dropped,
}

/// Jeder Schlüssel der alten App und was mit ihm geschieht (STATE-017).
const legacyKeys = <String, LegacyUse>{
  'favorites': LegacyUse.taken,
  'tool_count': LegacyUse.taken,
  'formulasolver_formulas': LegacyUse.taken,
  'mapview_mapviews': LegacyUse.taken,
  'multidecoder_tools': LegacyUse.taken,
  'clipboard_items': LegacyUse.taken,
  'clipboard_keep_entries_in_days': LegacyUse.taken,
  'clipboard_max_items': LegacyUse.taken,
  'coord_default_format': LegacyUse.taken,
  'coord_default_format_subtype': LegacyUse.taken,
  'default_length_unit': LegacyUse.taken,
  'language_code': LegacyUse.taken,
  'theme_color': LegacyUse.taken,
  'theme_font_size': LegacyUse.taken,
  'alphabetvalues_custom_alphabets': LegacyUse.taken,
  'coord_variablecoordinate_formulas': LegacyUse.taken,
  'randomizer_lists': LegacyUse.taken,
  'coord_default_ellipsoid_a': LegacyUse.taken,
  'coord_default_ellipsoid_invf': LegacyUse.taken,
  'coord_default_ellipsoid_name': LegacyUse.taken,
  'coord_default_ellipsoid_type': LegacyUse.taken,
  'tabs_default_tab': LegacyUse.taken,
  'tabs_last_viewed_tab': LegacyUse.taken,
  'tabs_use_default_tab': LegacyUse.taken,
  'tool_count_sort': LegacyUse.taken,
  'toollist_show_descriptions': LegacyUse.taken,
  'toollist_show_examples': LegacyUse.taken,
  'tool_ean_open_gtin_api_key': LegacyUse.later,
  'alphabetvalues_default_alphabet': LegacyUse.dropped,
  'app_count_opened': LegacyUse.dropped,
  'changelog_displayed': LegacyUse.dropped,
  'coord_default_hemisphere_latitude': LegacyUse.dropped,
  'coord_default_hemisphere_longitude': LegacyUse.dropped,
  'coord_map_default_precision_geometries': LegacyUse.dropped,
  'coord_precision_dmm_copy': LegacyUse.dropped,
  'formulasolver_coloredformulas': LegacyUse.dropped,
  'imagecolorcorrections_maxpreviewheight': LegacyUse.dropped,
  'mapview_marker_icon': LegacyUse.dropped,
  'mayacalendar_correlation': LegacyUse.dropped,
  'symboltables_countcolumns_portrait': LegacyUse.dropped,
  'symboltables_countcolumns_landscape': LegacyUse.dropped,
  'wherigoanalyzer_expertmode': LegacyUse.dropped,
};

/// Was neu dazugekommen ist.
typedef LegacySummary = ({int favorites, int groups, int points, int saved});

const _doneKey = 'v1/meta/legacy_import';

/// Übernimmt einmalig, was die alte App auf diesem Gerät gespeichert hat. Läuft
/// vor dem ersten Lesen der Stores. Bricht sie ab, holt der nächste Start sie
/// nach; doppelt entsteht dabei nichts.
Future<void> importLegacyPrefs(
  AppServices services, {
  Future<Map<String, Object?>> Function(Iterable<String> keys) read =
      readLegacyPrefs,
}) async {
  final storage = services.storage;
  if (await storage.readString(_doneKey) != null) return;
  final old = await read(legacyKeys.keys);
  if (old.isEmpty) return;
  await importLegacyData(services, old, replace: false);
  await skipLegacyImport(storage);
}

/// Merkt sich, dass die alten Daten nicht (noch einmal) zu holen sind.
Future<void> skipLegacyImport(KeyValueStore storage) => storage.writeString(
  _doneKey,
  jsonEncode({
    'v': 1,
    'data': {'done': true},
  }),
);

/// Liest eine Sicherung der alten App. `null`, wenn es keine ist.
Map<String, Object?>? readLegacyBackup(List<int> bytes) {
  try {
    if (jsonDecode(utf8.decode(bytes)) case final Map<String, Object?> data
        when data.keys.any(legacyKeys.containsKey)) {
      return data;
    }
  } on FormatException {
    // keine Sicherung
  }
  return null;
}

/// Fügt die alten Daten [old] hinzu. Mit [replace] ersetzen sie vorhandene
/// Einstellungen und die Decoder-Auswahl, sonst bleiben diese stehen.
Future<LegacySummary> importLegacyData(
  AppServices services,
  Map<String, Object?> old, {
  required bool replace,
}) async {
  await _importSettings(services.storage, old, replace);
  await services.usage.raise(_counts(services.tools, old['tool_count']));
  await services.clipboard.addAll(_clipboard(old['clipboard_items']));
  await importLegacyDecoders(
    services.storage,
    old['multidecoder_tools'],
    replace,
  );
  return (
    favorites: await services.favorites.addAll({
      for (final id in legacyList(old['favorites']))
        if (id is String) ?legacyToolId(services.tools, id),
    }),
    groups: await importLegacyGroups(
      services.storage,
      old['formulasolver_formulas'],
    ),
    points: await importLegacyMap(services.storage, old['mapview_mapviews']),
    saved: await importLegacySavedInputs(services.storage, services.tools, old),
  );
}

/// Heutige ID zu einer alten (`<Klasse>_<id>`), bei Familien samt Mitglied
/// (STATE-031, EXT-031). Der Klassenname hat sich in der
/// alten App manchmal geändert, dann zählt die ID allein. Auswahlseiten gibt es
/// nicht mehr; ist daraus ein Tool geworden, zählt dieses.
String? legacyToolId(List<ToolDefinition> tools, String id) {
  final plain = id.substring(id.indexOf('_') + 1);
  final candidates = [
    id,
    plain,
    if (plain.endsWith('_selection'))
      plain.substring(0, plain.length - '_selection'.length),
  ];
  for (final candidate in candidates) {
    if (resolveTool(tools, candidate) case final hit?) return hit.id;
  }
  return null;
}

/// Mehrere alte Tools können heute eines sein; ihre Zähler gehören zusammen.
Map<String, int> _counts(List<ToolDefinition> tools, Object? value) {
  final counts = <String, int>{};
  if (legacyJson(value) case final Map<String, Object?> old) {
    for (final MapEntry(key: id, value: count) in old.entries) {
      if (count is! int || count <= 0) continue;
      final tool = legacyToolId(tools, id);
      if (tool != null) counts[tool] = (counts[tool] ?? 0) + count;
    }
  }
  return counts;
}

Future<void> _importSettings(
  KeyValueStore storage,
  Map<String, Object?> old,
  bool replace,
) async {
  final format = switch (old['coord_default_format']) {
    // So hieß DMM in älteren Fassungen (ui:ST-179).
    'coords_deg' => catalogs.defaultFormat,
    final String key => coordinateFormatByKey(key),
    _ => null,
  };
  final settings = {
    'locale': switch (old['language_code']) {
      final String code when languages.containsKey(code) => code,
      _ => null,
    },
    'theme': switch (old['theme_color']) {
      'ThemeType.DARK' => 'dark',
      'ThemeType.LIGHT' => 'light',
      _ => null,
    },
    // Früher 10 bis 30, 16 war der Startwert (ui:ST-165).
    'font.level': switch (old['theme_font_size']) {
      final num size when size <= 12 => FontSizeLevel.small.name,
      final num size when size <= 18 => FontSizeLevel.medium.name,
      num() => FontSizeLevel.large.name,
      _ => null,
    },
    'coord.default': format?.key,
    'coord.default_subtype': switch (old['coord_default_format_subtype']) {
      final String key
          when format?.subtypes.any((s) => s.key == key) ?? false =>
        key,
      _ => null,
    },
    'length_unit': switch (old['default_length_unit']) {
      // Heute ist `nm` der Nanometer.
      'nm' => 'nautical_mile',
      final String symbol =>
        lengthUnits.where((unit) => unit.symbol == symbol).firstOrNull?.key,
      _ => null,
    },
    'coord.ellipsoid': _ellipsoid(old),
    // Fest oder zuletzt gezeigt (ui:ST-170, ui:ST-171).
    'start.page': switch (old['tabs_use_default_tab']) {
      true => _page(old['tabs_default_tab'])?.name,
      false => StartAt.last.name,
      _ => null,
    },
    'toollist.sort': switch (old['tool_count_sort']) {
      true => ToolSort.frequent.name,
      _ => null, // A–Z ist die Vorgabe
    },
    // Geht der Vorgabe des Profils vor (ui:ST-167/168).
    ToolListTexts.descriptionsKey: _flag(old['toollist_show_descriptions']),
    ToolListTexts.examplesKey: _flag(old['toollist_show_examples']),
  };
  final values = {
    for (final MapEntry(:key, :value) in settings.entries)
      'v1/settings/$key': value,
    // Damit „zuletzt besucht“ beim ersten Start schon stimmt (ui:ST-172).
    StartSettings.lastKey: _page(old['tabs_last_viewed_tab'])?.name,
    RetentionSettings.clipboardDaysKey:
        switch (old['clipboard_keep_entries_in_days']) {
          final int days when days > 0 => '$days',
          _ => null,
        },
    // 10 war der Startwert der alten App. Heute gibt es ohne eigene Wahl keine
    // Grenze.
    RetentionSettings.clipboardEntriesKey: switch (old['clipboard_max_items']) {
      final int count when count > 0 && count != 10 => '$count',
      _ => null,
    },
  };
  for (final MapEntry(:key, :value) in values.entries) {
    if (value == null) continue;
    if (!replace && await storage.readString(key) != null) continue;
    await storage.writeString(key, value);
  }
}

/// Die drei Listen der alten App: Kategorien, alle Tools und Favoriten.
StartAt? _page(Object? tab) => switch (tab) {
  0 || 1 => StartAt.tools,
  2 => StartAt.favorites,
  _ => null,
};

/// Eigene Werte in der heutigen Schreibweise. 0 stand für den Wert von WGS84,
/// und WGS84 war auch die Vorgabe.
String? _ellipsoid(Map<String, Object?> old) {
  double number(String key, double standard) => switch (old[key]) {
    final num value when value != 0 => value.toDouble(),
    _ => standard,
  };
  const wgs84 = Ellipsoid.wgs84;
  final text = switch (old['coord_default_ellipsoid_type']) {
    'EllipsoidType.USER_DEFINED' =>
      '${number('coord_default_ellipsoid_a', wgs84.a)} / '
          '${number('coord_default_ellipsoid_invf', wgs84.invf)}',
    _ => '${old['coord_default_ellipsoid_name']}',
  };
  final name = Ellipsoid.tryParse(text)?.name;
  return name == wgs84.name ? null : name;
}

Iterable<ClipboardEntry> _clipboard(Object? value) sync* {
  for (final (i, item) in legacyRecords(value).indexed) {
    if (item case {'text': final String text, 'created': final String at}) {
      final ms = int.tryParse(at);
      if (ms == null) continue;
      yield ClipboardEntry(
        'old-$ms-$i',
        text,
        DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      );
    }
  }
}

/// Ein Schalter der alten App als Text; `null`, wenn er fehlt.
String? _flag(Object? value) => value is bool ? '$value' : null;
