/// Deeplink-Parsing: `/tool/<id>/<member>?feld=wert` (P3, EXT-033).
///
/// Warum eine eigene Funktion? Sie ist ohne UI testbar. Der Router ruft sie nur
/// auf; die Familie bekommt `member` als Wert, alle anderen Query-Parameter
/// werden zu Feldern (z. B. `?input=hello`).
library;

final class DeepLinkTarget {
  final String toolId;
  final String? member;
  final Map<String, Object?> values;

  const DeepLinkTarget(this.toolId, this.member, this.values);
}

/// Liefert `null`, wenn die URL kein Tool-Pfad ist.
///
/// Links der alten App stehen hinter dem `#` (`/#/rot13?input=abc`, NAV-004).
/// Die ID kann eine frühere sein; aufgelöst wird sie beim Öffnen (NAV-005).
DeepLinkTarget? parseToolLink(Uri uri) {
  if (uri.fragment.startsWith('/')) {
    final old = Uri.tryParse(uri.fragment);
    if (old == null || old.pathSegments.isEmpty) return null;
    if (old.pathSegments.first != 'tool') {
      final id = old.pathSegments.first;
      return id.isEmpty ? null : DeepLinkTarget(id, null, old.queryParameters);
    }
    return parseToolLink(old);
  }
  final segments = uri.pathSegments;
  final index = segments.indexOf('tool');
  if (index < 0 || index + 1 >= segments.length) return null;

  final toolId = segments[index + 1];
  final member = index + 2 < segments.length
      ? segments[index + 2]
      : uri.queryParameters['member'];

  final values = <String, Object?>{
    for (final entry in uri.queryParameters.entries) entry.key: entry.value,
  }..remove('member');

  if (member != null && member.isNotEmpty) values['member'] = member;
  return DeepLinkTarget(toolId, member, values);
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
