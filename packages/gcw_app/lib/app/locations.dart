/// Adressen der App, rein und ohne Router-Paket (NAV-002 bis NAV-005).
///
/// Hier steht, welche Adresse gültig ist und wohin alte Formen führen. Der
/// Router (`router.dart`) ruft nur auf; so bleibt die Regel ohne Widgets testbar.
library;

import 'package:gcw_core/gcw_core.dart';

import '../src/deeplink.dart';

abstract final class AppLocations {
  static const start = '/';
  static const tools = '/tools';
  static const allTools = '/tools/all';
  static const welcome = '/welcome';
  static const search = '/search';
  static const favorites = '/favorites';
  static const settings = '/settings';
  static const clipboard = '/clipboard';
  static const about = '/about';

  /// Öffnet das Tabs-Sheet; eine eigene Seite gibt es nicht (NAV-020).
  static const tabs = '/tabs';
  static const notFound = '/404';

  static const _pages = {
    'search',
    'tools',
    'favorites',
    'settings',
    'clipboard',
    'about',
    'tabs',
    'welcome',
    '404',
  };
}

/// Startadresse, die der Router übernehmen soll, sonst `null` (dann gilt die
/// Adresse der Plattform).
///
/// Nur alte Hash-Links (`/#/rot13?input=abc`, NAV-004) brauchen das: Bei
/// Pfad-Adressen gibt Flutter den Teil hinter `#` nicht an den Router weiter.
String? startLocationOf(Uri start) =>
    start.fragment.startsWith('/') ? start.fragment : null;

/// Umleitung für [uri] oder `null`, wenn die Adresse so gilt.
///
/// - alte ID (`/tool/rot13`) und Altform ohne `/tool` (`/rot13`) → heutige ID,
///   die Eingaben bleiben erhalten;
/// - alles Unbekannte → `/404`;
/// - eine vollständige Adresse, wie Android sie bei App Links übergibt
///   (`https://gcwizard.net/tool/…`) → nur Pfad und Eingaben.
String? redirectOf(List<ToolDefinition> tools, Uri uri) {
  if (uri.hasAuthority) {
    final local = Uri(path: uri.path, query: uri.hasQuery ? uri.query : null);
    return redirectOf(tools, local) ?? '$local';
  }
  final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  switch (path) {
    case []:
      return null;
    case ['tools', 'all']:
      return null;
    case ['tool', final id]:
      return _toolRedirect(tools, uri, id);
    case ['tool', final id, final member]:
      return _toolRedirect(tools, uri, id, member);
    case ['category', final id]:
      return MainCategory.byId(id) == null ? AppLocations.notFound : null;
    case ['group', final id]:
      return groupKeyOf(tools, id) == null ? AppLocations.notFound : null;
    case [final page] when AppLocations._pages.contains(page):
      return null;
    case [final id]:
      return _toolRedirect(tools, uri, id, null, true);
    default:
      return AppLocations.notFound;
  }
}

String? _toolRedirect(
  List<ToolDefinition> tools,
  Uri uri,
  String id, [
  String? member,
  bool oldForm = false,
]) {
  final target = resolveTool(tools, id);
  if (target == null) return AppLocations.notFound;
  // Das dritte Segment ist bei Familien das Mitglied (EXT-033). Unterseiten
  // anderer Tools (NAV-019) gibt es noch nicht.
  if (member != null && target.tool.body is! FamilyBody) {
    return AppLocations.notFound;
  }
  if (!oldForm && target.tool.id == id) return null;
  return toolLocation(
    target.tool.id,
    values: {...target.values, ...uri.queryParameters, memberKey: ?member},
  ).toString();
}

/// Textschlüssel der Gruppe zur Adresse `/group/<id>` oder `null`.
/// Die Adresse nennt die Gruppe ohne den Vorsatz des Schlüssels.
String? groupKeyOf(List<ToolDefinition> tools, String id) {
  for (final key in toolGroups(tools).keys) {
    if (key.split('.').last == id) return key;
  }
  return null;
}
