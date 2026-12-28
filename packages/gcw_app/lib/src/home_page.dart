/// Startseite mit Suche und Toolliste (APP-1 „Start“, UIX-APP-009/010, U5).
///
/// Die Suche durchsucht übersetzten Titel, ID, Kategorie und die Suchbegriffe
/// der Definition (`keywords`, beim Tool gepflegt statt zentral).
///
/// Flutter-Begriffe für Einsteiger:
/// - `ListView.separated` baut nur die sichtbaren Einträge – bei 800 Tools
///   wichtig. Ein `ListView(children: …)` würde alle sofort bauen.
/// - `TextEditingController` hält den Suchtext; `dispose()` gibt ihn frei.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tool_tile.dart';
import 'ui_kit/gcw_choice.dart';
import 'ui_kit/gcw_grouped_list.dart';

ToolTileInfo _noInfo(ToolDefinition _) => ToolTileInfo.none;

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onOpen,
    required this.tools,
    this.lastUsed = const {},
    this.infoOf = _noInfo,
  });

  /// Die Startseite kennt keine Tabs; sie meldet nur „öffne dieses Tool“.
  final void Function(ToolDefinition tool) onOpen;
  final List<ToolDefinition> tools;

  /// Letzte Nutzung je Tool-ID (STATE-023) für die Sortierung „Zuletzt“.
  final Map<String, DateTime> lastUsed;

  /// Fortsetzen-Pille und Zeilenmenü je Tool (vom Rahmen).
  final ToolTileInfoOf infoOf;

  @override
  State<HomePage> createState() => _HomePageState();
}

/// Sortierung der Toolliste (ui:APP-90). „Häufig“ fehlt im Prototyp bewusst.
enum ToolSort { alphabetical, recent }

class _HomePageState extends State<HomePage> {
  final TextEditingController _search = TextEditingController();
  ToolSort _sort = ToolSort.alphabetical;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ToolDefinition tool, String needle, String locale) =>
      needle.isEmpty ||
      tool.id.contains(needle) ||
      tool.category.contains(needle) ||
      tr(locale, tool.titleKey).toLowerCase().contains(needle) ||
      // `keywords` sind ARB-Schlüssel (L10N-012): gesucht wird im Text der
      // aktuellen Sprache und zusätzlich im englischen Text.
      tool.keywords.any(
        (key) => '${tr(locale, key)} ${tr('en', key)}'.toLowerCase().contains(
          needle,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final needle = _search.text.trim().toLowerCase();
    final tools =
        widget.tools.where((tool) => _matches(tool, needle, locale)).toList()
          ..sort((a, b) {
            if (_sort == ToolSort.recent) {
              // Neueste zuerst; nie genutzte ans Ende, dort A–Z (ui:APP-90).
              final ta = widget.lastUsed[a.id], tb = widget.lastUsed[b.id];
              if (ta != null && tb != null && ta != tb) return tb.compareTo(ta);
              if ((ta == null) != (tb == null)) return ta == null ? 1 : -1;
            }
            return tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey));
          });
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GcwMetrics.space16,
        GcwMetrics.space8,
        GcwMetrics.space16,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(locale, 'start'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: GcwMetrics.space8),
          TextField(
            key: const ValueKey('search'),
            controller: _search,
            decoration: InputDecoration(
              hintText: tr(locale, 'search'),
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: GcwMetrics.space8),
          GcwChoice<ToolSort>(
            label: tr(locale, 'sort'),
            options: [
              (ToolSort.alphabetical, tr(locale, 'sort_alphabetical')),
              (ToolSort.recent, tr(locale, 'sort_recent')),
            ],
            value: _sort,
            onChanged: (sort) => setState(() => _sort = sort),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Expanded(
            child: tools.isEmpty
                ? Center(child: Text(tr(locale, 'no_tools')))
                : GcwGroupedList<ToolDefinition>(
                    items: tools,
                    titleOf: (tool) => tr(locale, tool.titleKey),
                    // Buchstabentrenner nur bei A–Z (ui:APP-94).
                    grouped: _sort == ToolSort.alphabetical,
                    // Spec: 13 bzw. 40 Einträge. Der Prototyp hat nur 11
                    // Tools und senkt die Schwellen zur Anschauung.
                    groupMinItems: 5,
                    scrubberMinItems: 8,
                    itemBuilder: (context, tool) => ToolTile(
                      tool: tool,
                      locale: locale,
                      onTap: () => widget.onOpen(tool),
                      info: widget.infoOf(tool),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
