/// „Alle Tools“ (`/tools/all`, UIX-APP-010, U5): die ganze Liste mit Suche.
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
import 'tool_search.dart';
import 'tool_tile.dart';
import 'ui_kit/gcw_choice.dart';
import 'ui_kit/gcw_grouped_list.dart';

ToolTileInfo _noInfo(ToolDefinition _) => ToolTileInfo.none;

class AllToolsPage extends StatefulWidget {
  const AllToolsPage({
    super.key,
    required this.onOpen,
    required this.tools,
    this.lastUsed = const {},
    this.infoOf = _noInfo,
    this.sort = ToolSort.alphabetical,
  });

  /// Die Liste kennt keine Tabs; sie meldet nur „öffne dieses Tool“.
  final void Function(ToolDefinition tool) onOpen;
  final List<ToolDefinition> tools;

  /// Letzte Nutzung je Tool-ID (STATE-023) für die Sortierung „Zuletzt“.
  final Map<String, DateTime> lastUsed;

  /// Fortsetzen-Pille und Zeilenmenü je Tool (vom Rahmen).
  final ToolTileInfoOf infoOf;

  /// Sortierung beim Öffnen (ui:APP-86).
  final ToolSort sort;

  @override
  State<AllToolsPage> createState() => _AllToolsPageState();
}

/// Sortierung der Toolliste (ui:APP-90). „Häufig“ fehlt im Prototyp bewusst.
enum ToolSort { alphabetical, recent }

class _AllToolsPageState extends State<AllToolsPage> {
  final TextEditingController _search = TextEditingController();
  late ToolSort _sort = widget.sort;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final needle = _search.text.trim().toLowerCase();
    final tools =
        widget.tools.where((tool) => matchesTool(tool, needle, locale)).toList()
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
            tr(locale, 'tools_all'),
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
