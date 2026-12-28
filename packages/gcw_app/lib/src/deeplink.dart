/// Deeplink-Parsing: `/tool/<id>/<member>?feld=wert` (P3, EXT-033).
///
/// Warum eine eigene Funktion? Sie ist ohne UI testbar. Der Router ruft sie nur
/// auf; die Familie bekommt `member` als Wert, alle anderen Query-Parameter
/// werden zu Feldern (z. B. `?input=hello`).
library;

import 'package:gcw_core/gcw_core.dart' show memberKey;

final class DeepLinkTarget {
  final String toolId;
  final String? member;
  final Map<String, Object?> values;

  const DeepLinkTarget(this.toolId, this.member, this.values);
}

/// Liefert `null`, wenn die URL kein Tool-Pfad ist.
///
/// Alte Formen (`/#/rot13`, `/tool/rot13`) hat der Router vorher umgeleitet
/// (`app/locations.dart`). Parameter mit `_` sind lokal und nie Felder (NAV-007).
DeepLinkTarget? parseToolLink(Uri uri) {
  final segments = uri.pathSegments;
  final index = segments.indexOf('tool');
  if (index < 0 || index + 1 >= segments.length) return null;

  final toolId = segments[index + 1];
  final member = index + 2 < segments.length
      ? segments[index + 2]
      : uri.queryParameters['member'];

  final values = <String, Object?>{
    for (final entry in uri.queryParameters.entries)
      if (!entry.key.startsWith('_')) entry.key: entry.value,
  }..remove('member');

  if (member != null && member.isNotEmpty) values['member'] = member;
  return DeepLinkTarget(toolId, member, values);
}

/// Lokale Parameter: gezeigter Tab (NAV-008) und letzter Stand (NAV-010).
const tabParameter = '_tab';
const resumeParameter = '_resume';

/// Adresse eines Tools in der App: `/tool/<id>[/<member>]?feld=wert`.
Uri toolLocation(
  String toolId, {
  Map<String, Object?> values = const {},
  String? tabId,
  bool resume = false,
}) {
  final query = <String, String>{
    for (final MapEntry(:key, :value) in values.entries)
      if (key != memberKey) key: '$value',
    tabParameter: ?tabId,
    if (resume) resumeParameter: '1',
  };
  final member = values[memberKey];
  return Uri(
    path: Uri(pathSegments: ['', 'tool', toolId, if (member != null) '$member'])
        .path,
    queryParameters: query.isEmpty ? null : query,
  );
}

/// Teilen-Link (NAV-003): `https://gcwizard.net/tool/<id>?<feld>=<wert>`.
///
/// Nur das oberste Tool mit seinen Werten (NAV-027). Listenwerte (Mehrfach-
/// auswahl) fehlen im Prototyp-Link; leere Texte entfallen.
String buildToolLink(String toolId, Map<String, Object?> values) {
  final query = <String, String>{
    for (final MapEntry(:key, :value) in values.entries)
      if ((value is String && value.isNotEmpty) ||
          value is num ||
          value is bool)
        key: '$value',
  };
  return Uri(
    scheme: 'https',
    host: 'gcwizard.net',
    pathSegments: ['tool', toolId],
    queryParameters: query.isEmpty ? null : query,
  ).toString();
}
