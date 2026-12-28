/// Startseite (UIX-APP-006/007, ui:APP-34–52): Suchfeld, darunter je nach
/// Profil die feste Seite „Neu hier“ oder die Blöcke von „Erfahren“.
///
/// Mit Eingabe im Suchfeld ersetzen die Treffer den Inhalt. Die Kategorien, das
/// Anpassen der Blöcke und die eigene Suchseite fehlen noch.
library;

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'profile.dart';
import 'tokens.dart';
import 'tool_search.dart';
import 'tool_tile.dart';

/// „Beliebte Einstiege“ (ui:APP-43). Eine ID ohne Tool wird ausgelassen.
const popularStarts = [
  'caesar',
  'morse',
  'rotation_rot13',
  'alphabetvalues',
  'vigenere',
  'atbash',
  'hexadecimal',
  'numeralbases',
];

/// Einträge je Block; Kachelblöcke zeigen einen mehr, damit zwei Spalten
/// gerade enden (ui:APP-51).
const _blockLength = 3;

class StartPage extends StatefulWidget {
  const StartPage({
    super.key,
    required this.tools,
    required this.profile,
    required this.onOpen,
    required this.onAllTools,
    required this.onFavorites,
    required this.infoOf,
    required this.lastUsed,
    required this.usageCounts,
    required this.favoriteIds,
  });

  final List<ToolDefinition> tools;
  final Profile profile;

  /// Die Startseite kennt keine Tabs; sie meldet nur „öffne dieses Tool“.
  final void Function(ToolDefinition tool) onOpen;

  /// „Alle ›“: die ganze Liste, wahlweise zuletzt benutzte zuerst.
  final void Function({required bool recentFirst}) onAllTools;
  final VoidCallback onFavorites;

  /// Fortsetzen-Pille und Zeilenmenü je Tool (vom Rahmen).
  final ToolTileInfoOf infoOf;
  final Map<String, DateTime> lastUsed;
  final Map<String, int> usageCounts;
  final List<String> favoriteIds;

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int _byTitle(String locale, ToolDefinition a, ToolDefinition b) =>
      tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey));

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final needle = _search.text.trim().toLowerCase();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GcwMetrics.space16,
            GcwMetrics.space8,
            GcwMetrics.space16,
            GcwMetrics.space8,
          ),
          child: TextField(
            key: const ValueKey('search'),
            controller: _search,
            decoration: InputDecoration(
              hintText: tr(locale, 'search'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: tr(locale, 'clear'),
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: needle.isNotEmpty
              ? _hits(locale, needle)
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    GcwMetrics.space16,
                    0,
                    GcwMetrics.space16,
                    GcwMetrics.space24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (widget.profile) {
                      Profile.newcomer => _newcomer(context, locale),
                      Profile.expert => _expert(locale),
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _hits(String locale, String needle) {
    final hits =
        widget.tools.where((t) => matchesTool(t, needle, locale)).toList()
          ..sort((a, b) => _byTitle(locale, a, b));
    if (hits.isEmpty) return Center(child: Text(tr(locale, 'no_tools')));
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space16),
      itemCount: hits.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (_, i) => i == 0
          ? Semantics(
              liveRegion: true,
              child: Text(
                tr(locale, 'search_hits').replaceAll('{n}', '${hits.length}'),
              ),
            )
          : _row(locale, hits[i - 1]),
    );
  }

  Widget _row(String locale, ToolDefinition tool) => ToolTile(
    tool: tool,
    locale: locale,
    onTap: () => widget.onOpen(tool),
    info: widget.infoOf(tool),
  );

  List<Widget> _newcomer(BuildContext context, String locale) {
    final starts = [
      for (final id in popularStarts) ?resolveTool(widget.tools, id)?.tool,
    ];
    return [
      _TipCard(locale: locale),
      _BlockTitle(
        tr(locale, 'start.popular'),
        link: tr(locale, 'start.all'),
        onLink: () => widget.onAllTools(recentFirst: false),
      ),
      _CardRow([
        for (final tool in starts)
          _ToolCard(
            tool: tool,
            locale: locale,
            onTap: () => widget.onOpen(tool),
            actions: widget.infoOf(tool).actions,
          ),
      ]),
    ];
  }

  /// Standardblöcke von „Erfahren“ (ui:APP-50): zuletzt benutzt als Liste,
  /// Favoriten und häufig benutzt als Kacheln.
  List<Widget> _expert(String locale) {
    final used = widget.lastUsed, counts = widget.usageCounts;
    final recent = widget.tools.where((t) => used.containsKey(t.id)).toList()
      ..sort((a, b) => used[b.id]!.compareTo(used[a.id]!));
    final favorites =
        widget.tools.where((t) => widget.favoriteIds.contains(t.id)).toList()
          ..sort((a, b) => _byTitle(locale, a, b));
    final frequent =
        widget.tools.where((t) => counts.containsKey(t.id)).toList()
          ..sort((a, b) {
            final byCount = counts[b.id]!.compareTo(counts[a.id]!);
            return byCount != 0 ? byCount : _byTitle(locale, a, b);
          });

    Widget tiles(
      List<ToolDefinition> tools, {
      String Function(ToolDefinition tool)? hint,
    }) => _TileGrid([
      for (final tool in tools.take(_blockLength + 1))
        _ToolCard(
          tool: tool,
          locale: locale,
          hint: hint?.call(tool),
          showIcon: true,
          onTap: () => widget.onOpen(tool),
          actions: widget.infoOf(tool).actions,
        ),
    ]);

    return [
      _BlockTitle(
        tr(locale, 'start.recent'),
        link: tr(locale, 'start.all'),
        onLink: () => widget.onAllTools(recentFirst: true),
      ),
      if (recent.isEmpty)
        _EmptyCard(tr(locale, 'start.nothing_used'))
      else
        for (final tool in recent.take(_blockLength))
          Padding(
            padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
            child: _row(locale, tool),
          ),
      _BlockTitle(
        tr(locale, 'favorites'),
        link: tr(
          locale,
          'start.all_count',
        ).replaceAll('{n}', '${favorites.length}'),
        onLink: widget.onFavorites,
      ),
      favorites.isEmpty
          ? _EmptyCard(tr(locale, 'start.no_favorites'))
          : tiles(favorites),
      _BlockTitle(tr(locale, 'start.frequent')),
      frequent.isEmpty
          ? _EmptyCard(tr(locale, 'start.nothing_used'))
          : tiles(frequent, hint: (tool) => '${counts[tool.id]}×'),
    ];
  }
}

/// Blocküberschrift mit optionalem Link rechts (ui:APP-38).
class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.title, {this.link, this.onLink});

  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: GcwMetrics.space8),
    // Bei großer Schrift rutscht der Link in die nächste Zeile.
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GcwMetrics.minTap),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        if (link case final link?)
          TextButton(
            key: ValueKey('start.link.$title'),
            onPressed: onLink,
            // „Alle“ allein sagt vorgelesen nicht, wovon.
            child: Text(link, semanticsLabel: '$title: $link'),
          ),
      ],
    ),
  );
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.locale});
  final String locale;

  @override
  Widget build(BuildContext context) {
    final tokens = GcwTokens.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: tokens.accentSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
        side: BorderSide(color: tokens.accentText),
      ),
      child: ListTile(
        leading: Icon(Icons.lightbulb_outline, color: tokens.accentText),
        title: Text(
          tr(locale, 'start.tip_title'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(tr(locale, 'start.tip')),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      child: Text(text),
    ),
  );
}

/// Ein Tool als Karte oder Kachel.
class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.tool,
    required this.locale,
    required this.onTap,
    required this.actions,
    this.hint,
    this.showIcon = false,
  });

  final ToolDefinition tool;
  final String locale;
  final VoidCallback onTap;
  final List<ToolTileAction> actions;
  final String? hint;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    void openMenu() => showToolActions(context, actions);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('card.${tool.id}'),
        onTap: onTap,
        onLongPress: openMenu,
        onSecondaryTap: openMenu,
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: GcwMetrics.space8,
            children: [
              if (showIcon)
                Icon(
                  ToolTile.iconFor(tool.category),
                  color: GcwTokens.of(context).accentText,
                ),
              Text(
                tr(locale, tool.titleKey),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (hint case final hint?)
                Text(hint, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartenreihe: auf dem Handy waagerecht wischbar (auch mit der Maus), breiter
/// mit Umbruch (ui:APP-45).
class _CardRow extends StatelessWidget {
  const _CardRow(this.cards);
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    // 10,5 em (ui:APP-44), wächst mit der Schrift.
    final width = MediaQuery.textScalerOf(context).scale(168);
    final sized = [
      for (final card in cards) SizedBox(width: width, child: card),
    ];
    if (MediaQuery.sizeOf(context).width >= 600) {
      return Wrap(
        spacing: GcwMetrics.space8,
        runSpacing: GcwMetrics.space8,
        children: sized,
      );
    }
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none, // läuft bis zum Bildschirmrand
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: GcwMetrics.space8,
            children: sized,
          ),
        ),
      ),
    );
  }
}

/// Kacheln in mindestens zwei Spalten; je Reihe gleich hoch.
class _TileGrid extends StatelessWidget {
  const _TileGrid(this.tiles);
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = math.max(2, constraints.maxWidth ~/ 200);
      return Column(
        spacing: GcwMetrics.space8,
        children: [
          for (var row = 0; row < tiles.length; row += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: GcwMetrics.space8,
                children: [
                  for (var i = row; i < row + columns; i++)
                    Expanded(
                      child: i < tiles.length ? tiles[i] : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
