/// Die Werkzeugliste (UIX-APP-010, ui:APP-81–100): „Alle Tools“, eine
/// Kategorie oder eine Gruppe. Suche und Sortierung gibt es ab 13 Einträgen.
///
/// Flutter-Begriffe für Einsteiger:
/// - `GcwGroupedList` baut nur die sichtbaren Zeilen – bei 800 Tools wichtig.
/// - `TextEditingController` hält den Suchtext; `dispose()` gibt ihn frei.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'tool_detail_panel.dart';
import 'tool_sort.dart';
import 'tool_tile.dart';
import 'ui_kit/gcw_choice.dart';
import 'ui_kit/gcw_grouped_list.dart';

/// Ab so vielen Einträgen erscheinen Suche und Sortierung (ui:APP-92).
const _controlsMinItems = 13;

/// Fensterbreite, ab der das Info-Panel Platz hat (Klasse „expanded“).
const _panelMinWidth = 1100;

/// Eine Zeile: ein Tool oder eine Gruppe mit ihren Tools.
typedef _Entry = ({
  String title,
  ToolDefinition? tool,
  String? group,
  List<ToolDefinition> members,
});

class ToolListPage extends StatefulWidget {
  const ToolListPage({
    super.key,
    required this.title,
    required this.tools,
    required this.search,
    required this.onOpen,
    this.groups = const {},
    this.onGroup,
    this.groupDescriptionLines = 0,
    this.lastUsed = const {},
    this.usageCounts = const {},
    this.infoOf = noTileInfo,
    this.sort = ToolSort.alphabetical,
    this.fixedOrder = false,
    this.detailPanel = false,
  });

  final String title;
  final List<ToolDefinition> tools;
  final ToolSearch search;

  /// Die Liste kennt keine Tabs; sie meldet nur „öffne dieses Tool“.
  final void Function(ToolDefinition tool) onOpen;

  /// Gruppen als eigene Zeilen: Textschlüssel → Tools (ui:APP-82).
  final Map<String, List<ToolDefinition>> groups;
  final void Function(String group)? onGroup;

  /// Höchstens so viele Zeilen Beschreibung je Gruppe; 0 = keine.
  final int groupDescriptionLines;

  /// Letzte Nutzung je Tool-ID (STATE-023) für die Sortierung „Zuletzt“.
  final Map<String, DateTime> lastUsed;

  /// Wie oft je Tool-ID benutzt, für die Sortierung „Häufig“.
  final Map<String, int> usageCounts;

  /// Fortsetzen-Pille und Zeilenmenü je Tool (vom Rahmen).
  final ToolTileInfoOf infoOf;

  /// Sortierung beim Öffnen (ui:APP-86).
  final ToolSort sort;

  /// Reihenfolge von [tools] beibehalten, solange die Liste keine Sortierung
  /// anbietet: Gruppen haben eine feste Reihenfolge (TOOL-012, T3).
  final bool fixedOrder;

  /// Info-Panel neben der Liste erlauben; es erscheint ab [_panelMinWidth] und
  /// [_controlsMinItems] Einträgen (ui:APP-107).
  final bool detailPanel;

  @override
  State<ToolListPage> createState() => _ToolListPageState();
}

class _ToolListPageState extends State<ToolListPage> {
  final TextEditingController _search = TextEditingController();
  late ToolSort _sort = widget.sort;

  /// Zeile, die das Panel zeigt. Ein eigener Notifier: Beim Überfahren baut
  /// sich nur das Panel neu, nicht die Liste.
  final ValueNotifier<String?> _shown = ValueNotifier(null);

  static String _idOf(_Entry entry) => entry.tool?.id ?? entry.group!;

  /// Meldet Maus und Tastaturfokus einer Zeile an das Panel.
  Widget _tracked(_Entry entry, Widget row) => MouseRegion(
    onEnter: (_) => _shown.value = _idOf(entry),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (focused) _shown.value = _idOf(entry);
      },
      child: row,
    ),
  );

  Widget _panel(String locale, List<_Entry> entries) => ValueListenableBuilder(
    valueListenable: _shown,
    builder: (context, shown, _) {
      // Nicht mehr in der Liste: der erste Eintrag (ui:APP-108).
      final entry = entries.firstWhere(
        (entry) => _idOf(entry) == shown,
        orElse: () => entries.first,
      );
      return switch (entry.tool) {
        final tool? => ToolDetailPanel.tool(
          tool,
          locale: locale,
          info: widget.infoOf(tool),
          onOpen: () => widget.onOpen(tool),
        ),
        null => ToolDetailPanel.group(
          entry.group!,
          locale: locale,
          members: entry.members,
          onOpen: () => widget.onGroup?.call(entry.group!),
        ),
      };
    },
  );

  /// Die Einstellung kann erst nach der Seite geladen sein.
  @override
  void didUpdateWidget(ToolListPage old) {
    super.didUpdateWidget(old);
    if (widget.sort != old.sort) _sort = widget.sort;
  }

  @override
  void dispose() {
    _search.dispose();
    _shown.dispose();
    super.dispose();
  }

  static bool _pinned(_Entry entry) => (entry.tool?.order ?? 0) < 0;

  int _compare(_Entry a, _Entry b) {
    if (_sort == ToolSort.frequent) {
      // Meistgenutzte zuerst; Gruppen zählen als nie benutzt (ui:APP-82).
      final order = (widget.usageCounts[b.tool?.id] ?? 0).compareTo(
        widget.usageCounts[a.tool?.id] ?? 0,
      );
      if (order != 0) return order;
    }
    if (_sort == ToolSort.recent) {
      // Neueste zuerst; nie genutzte und Gruppen ans Ende, dort A–Z.
      final ta = widget.lastUsed[a.tool?.id], tb = widget.lastUsed[b.tool?.id];
      if (ta != null && tb != null && ta != tb) return tb.compareTo(ta);
      if ((ta == null) != (tb == null)) return ta == null ? 1 : -1;
    }
    // Einige Tools stehen fest oben, vor A–Z (Mitgliederlisten, NAV).
    if (_pinned(a) != _pinned(b)) return _pinned(a) ? -1 : 1;
    if (_pinned(a)) return a.tool!.order.compareTo(b.tool!.order);
    return a.title.compareTo(b.title);
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final query = _search.text.trim();
    // `null` = ohne Suchtext passt alles.
    final found = query.isEmpty
        ? null
        : {for (final hit in widget.search.find(query)) hit.tool.id};
    bool matches(ToolDefinition tool) => found?.contains(tool.id) ?? true;
    final group = normalizeSearch(query);
    final total = widget.tools.length + widget.groups.length;
    final controls = total >= _controlsMinItems;
    final entries = <_Entry>[
      for (final MapEntry(key: key, value: members) in widget.groups.entries)
        // Eine Gruppe passt, wenn ihr Name oder eines ihrer Tools passt.
        if (members.any(matches) ||
            (group.isNotEmpty &&
                normalizeSearch(tr(locale, key)).contains(group)))
          (title: tr(locale, key), tool: null, group: key, members: members),
      for (final tool in widget.tools)
        if (matches(tool))
          (
            title: tr(locale, tool.titleKey),
            tool: tool,
            group: null,
            members: const [],
          ),
    ];
    if (controls || !widget.fixedOrder) entries.sort(_compare);
    final panel =
        widget.detailPanel &&
        controls &&
        entries.isNotEmpty &&
        MediaQuery.sizeOf(context).width >= _panelMinWidth;
    final list = Padding(
      padding: const EdgeInsets.fromLTRB(
        GcwMetrics.space16,
        GcwMetrics.space8,
        GcwMetrics.space16,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: GcwMetrics.space8,
          children: [
            ConstrainedBox(
              // Bei sehr großer Schrift scrollt der Kopf für sich, damit die
              // Liste Platz behält (UIX-SCR-012).
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: GcwMetrics.space8,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (controls) ...[
                      TextField(
                        key: const ValueKey('search'),
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: tr(locale, 'search_in_list'),
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      GcwChoice<ToolSort>(
                        label: tr(locale, 'sort'),
                        options: [
                          for (final sort in ToolSort.values)
                            (sort, tr(locale, sort.labelKey)),
                        ],
                        value: _sort,
                        onChanged: (sort) => setState(() => _sort = sort),
                      ),
                    ],
                    Text(
                      query.isEmpty
                          ? entryCount(locale, total)
                          : tr(locale, 'entries_of')
                                .replaceAll('{m}', '${entries.length}')
                                .replaceAll('{n}', '$total'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? Center(child: Text(tr(locale, 'no_tools')))
                  : GcwGroupedList<_Entry>(
                      items: entries,
                      // Angeheftete stehen mit Ziffern und Zeichen vor A.
                      titleOf: (entry) => _pinned(entry) ? '' : entry.title,
                      // Buchstabentrenner nur bei A–Z (ui:APP-94).
                      grouped: _sort == ToolSort.alphabetical,
                      itemBuilder: (context, entry) {
                        final row = switch (entry.tool) {
                          final tool? => ToolTile(
                            tool: tool,
                            locale: locale,
                            onTap: () => widget.onOpen(tool),
                            info: widget.infoOf(tool),
                            starOnly: true,
                          ),
                          null => _GroupTile(
                            key: ValueKey('group.${entry.group}'),
                            entry: entry,
                            locale: locale,
                            descriptionLines: widget.groupDescriptionLines,
                            onTap: () => widget.onGroup?.call(entry.group!),
                          ),
                        };
                        return panel ? _tracked(entry, row) : row;
                      },
                    ),
            ),
          ],
        ),
      ),
    );
    if (!panel) return list;
    return LayoutBuilder(
      builder: (context, box) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: list),
          SizedBox(
            width: ToolDetailPanel.widthOf(context, box.maxWidth),
            child: _panel(locale, entries),
          ),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    super.key,
    required this.entry,
    required this.locale,
    required this.descriptionLines,
    required this.onTap,
  });

  final _Entry entry;
  final String locale;
  final int descriptionLines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.folder_outlined)),
      title: Text(
        entry.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (groupDescriptionKeys[entry.group] case final description?
              when descriptionLines > 0)
            Text(
              tr(locale, description),
              maxLines: descriptionLines,
              overflow: TextOverflow.ellipsis,
            ),
          Text(toolCount(locale, entry.members.length)),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
