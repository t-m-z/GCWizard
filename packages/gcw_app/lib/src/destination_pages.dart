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
import 'tool_sort.dart';
import 'tool_tile.dart';

/// Tools-Wurzel (ui:APP-77–79): „Alle Tools“ und die Kategorien.
class ToolsPage extends StatelessWidget {
  const ToolsPage({
    super.key,
    required this.tools,
    required this.onAll,
    required this.onCategory,
    required this.onOpen,
    this.sort = ToolSort.alphabetical,
  });

  final List<ToolDefinition> tools;
  final VoidCallback onAll;

  /// Womit „Alle Tools“ öffnet; „(A–Z)“ steht nur dabei, wenn es stimmt.
  final ToolSort sort;
  final void Function(MainCategory category) onCategory;
  final void Function(ToolDefinition tool) onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return ListView(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            key: const ValueKey('tools.all'),
            leading: const CircleAvatar(child: Icon(Icons.list)),
            title: Text(
              tr(
                locale,
                sort == ToolSort.alphabetical ? 'tools_all_az' : 'tools_all',
              ),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(toolCount(locale, tools.length)),
            trailing: const Icon(Icons.chevron_right),
            onTap: onAll,
          ),
        ),
        const SizedBox(height: GcwMetrics.space8),
        _SectionTitle(tr(locale, 'categories')),
        for (final MapEntry(key: category, value: members) in toolsByCategory(
          tools,
        ).entries) ...[
          CategoryTile(
            category: category,
            subtitle: toolCount(locale, members.length),
            locale: locale,
            onTap: () => onCategory(category),
          ),
          const SizedBox(height: GcwMetrics.space8),
        ],
        // Der Formelrechner steht für sich (ui:05-app-rahmen §5.1). Gezählt
        // wird er unter „Verschiedenes“.
        for (final tool in tools)
          if (tool.id == 'formulasolver')
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                key: const ValueKey('tools.formulasolver'),
                leading: const CircleAvatar(child: Icon(Icons.functions)),
                title: Text(tr(locale, tool.titleKey)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(tool),
              ),
            ),
      ],
    );
  }
}

/// Symbol je Hauptkategorie. Reine Anzeigehilfe.
IconData categoryIcon(MainCategory category) => switch (category) {
  MainCategory.cryptography => Icons.lock_outline,
  MainCategory.coordinates => Icons.place_outlined,
  MainCategory.symbolTables => Icons.apps,
  MainCategory.scienceAndTechnology => Icons.science_outlined,
  MainCategory.imagesAndFiles => Icons.image_outlined,
  MainCategory.games => Icons.sports_esports_outlined,
  MainCategory.generalCodebreakers => Icons.key_outlined,
  MainCategory.miscellaneous => Icons.more_horiz,
};

/// Eine Kategorie als Zeile (Tools-Wurzel und Startseite).
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.subtitle,
    required this.locale,
    required this.onTap,
  });

  final MainCategory category;
  final String subtitle;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      key: ValueKey('category.${category.id}'),
      leading: CircleAvatar(child: Icon(categoryIcon(category))),
      title: Text(
        tr(locale, category.titleKey),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

/// Favoriten in der Sortierung der Einstellungen; ein Mitglied einer Familie steht für sich (STATE-031).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.tools,
    required this.favoriteIds,
    required this.onOpen,
    this.infoOf = noTileInfo,
    this.sort = ToolSort.alphabetical,
    this.usageCounts = const {},
    this.lastUsed = const {},
  });

  final List<ToolDefinition> tools;
  final List<String> favoriteIds;
  final OpenTarget onOpen;
  final ToolTileInfoOf infoOf;
  final ToolSort sort;

  /// Je ID aus `stateIdOf`, für die Sortierung.
  final Map<String, int> usageCounts;
  final Map<String, DateTime> lastUsed;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    // Favoriten sind eine Menge ohne eigene Reihenfolge (ui:ST-121, D17):
    // angezeigt wird, wie in den Einstellungen gewählt (ui:ST-87). Unbekannte IDs (Tool entfernt)
    // werden übersprungen, nicht gelöscht.
    final favorites = sortTargets(
      locale,
      targetsOf(tools, favoriteIds),
      sort,
      usageCounts: usageCounts,
      lastUsed: lastUsed,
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
      itemBuilder: (_, i) {
        final ToolTarget(:tool, :memberId) = favorites[i];
        return ToolTile(
          tool: tool,
          memberId: memberId,
          locale: locale,
          onTap: () => onOpen(tool, member: memberId),
          info: infoOf(tool, member: memberId),
        );
      },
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
