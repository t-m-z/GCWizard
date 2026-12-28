/// Die Ziele „Tools“ und „Favoriten“ (APP-1, UI-Spec 05 §5 und §7).
///
/// Beides sind reine Listen über Daten, die anderswo gehalten werden
/// (Definitionen, `FavoritesStore`). Sie entscheiden nichts selbst und melden
/// nur „öffne“ zurück. „Tabs“ ist seit ADR-0049 ein Bottom-Sheet
/// (`tabs_sheet.dart`), keine Seite.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tool_tile.dart';

ToolTileInfo _noInfo(ToolDefinition _) => ToolTileInfo.none;

/// Tools-Wurzel: erst die Auswahlgruppen in fester Reihenfolge (T3), dann alle.
///
/// Die Reihenfolge kommt aus `toolGroups` (Definition: `groups` + `order`),
/// nie aus der Reihenfolge, in der der Generator die Ordner findet.
class ToolsPage extends StatelessWidget {
  const ToolsPage({
    super.key,
    required this.tools,
    required this.onOpen,
    this.infoOf = _noInfo,
    this.showGroups = true,
    this.group,
  });

  final List<ToolDefinition> tools;
  final void Function(ToolDefinition tool) onOpen;

  /// `false` = nur die vollständige Liste „Alle Tools“ (Auswahlmodus für
  /// „Neuer Tab“, ADR-0049 Nr. 2).
  final bool showGroups;

  /// Textschlüssel einer Gruppe: zeigt nur sie (`/group/<id>`).
  final String? group;

  /// Fortsetzen-Pille und Zeilenmenü je Tool (vom Rahmen).
  final ToolTileInfoOf infoOf;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final groups = showGroups
        ? toolGroups(tools)
        : const <String, List<ToolDefinition>>{};
    final all = [
      ...tools,
    ]..sort((a, b) => tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey)));
    return ListView(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      children: [
        for (final MapEntry(key: key, value: members) in groups.entries)
          if (group == null || group == key) ...[
            // Die Gruppen-ID ist selbst der statische Textschlüssel (L10N-002).
            _SectionTitle(tr(locale, key)),
            for (final tool in members) ...[
              ToolTile(
                tool: tool,
                locale: locale,
                onTap: () => onOpen(tool),
                info: infoOf(tool),
              ),
              const SizedBox(height: GcwMetrics.space8),
            ],
          ],
        if (group == null) ...[
          _SectionTitle(tr(locale, 'tools_all')),
          for (final tool in all) ...[
            ToolTile(
              tool: tool,
              locale: locale,
              onTap: () => onOpen(tool),
              info: infoOf(tool),
            ),
            const SizedBox(height: GcwMetrics.space8),
          ],
        ],
      ],
    );
  }
}

/// Favoriten in der Reihenfolge, in der sie angelegt wurden.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.tools,
    required this.favoriteIds,
    required this.onOpen,
    this.infoOf = _noInfo,
  });

  final List<ToolDefinition> tools;
  final List<String> favoriteIds;
  final void Function(ToolDefinition tool) onOpen;
  final ToolTileInfoOf infoOf;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    // Favoriten sind eine Menge ohne eigene Reihenfolge (ui:ST-121, D17):
    // angezeigt wird alphabetisch nach Titel. Unbekannte IDs (Tool entfernt)
    // werden übersprungen, nicht gelöscht.
    final favorites = tools.where((t) => favoriteIds.contains(t.id)).toList()
      ..sort(
        (a, b) => tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey)),
      );
    if (favorites.isEmpty) {
      return _Empty(
        text: tr(locale, 'favorites_empty'),
        icon: Icons.star_outline,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      itemCount: favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (_, i) => ToolTile(
        tool: favorites[i],
        locale: locale,
        onTap: () => onOpen(favorites[i]),
        info: infoOf(favorites[i]),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      GcwMetrics.space4,
      GcwMetrics.space8,
      GcwMetrics.space4,
      GcwMetrics.space8,
    ),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge,
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: GcwMetrics.space12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
