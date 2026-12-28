/// Startseite (UIX-APP-006/007, ui:APP-34–52): Suchfeld, darunter je nach
/// Profil die feste Seite „Neu hier“ oder die Blöcke von „Erfahren“.
///
/// Mit Eingabe im Suchfeld ersetzen die Treffer den Inhalt. Die eigene
/// Suchseite fehlt noch.
library;

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'destination_pages.dart';
import 'home_layout.dart';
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

/// Kategorien der Startseite in dieser Reihenfolge (ui:APP-46). Eine ohne Tools
/// wird ausgelassen.
const startCategories = [
  MainCategory.cryptography,
  MainCategory.coordinates,
  MainCategory.symbolTables,
  MainCategory.scienceAndTechnology,
  MainCategory.imagesAndFiles,
  MainCategory.games,
];

/// „Was möchtest du lösen?“ in dieser Reihenfolge; Tippen öffnet die Kategorie.
const _intents = [
  MainCategory.cryptography,
  MainCategory.coordinates,
  MainCategory.scienceAndTechnology,
  MainCategory.imagesAndFiles,
  MainCategory.symbolTables,
  MainCategory.games,
];

class StartPage extends StatefulWidget {
  const StartPage({
    super.key,
    required this.tools,
    required this.profile,
    required this.home,
    required this.onOpen,
    required this.onTools,
    required this.onCategory,
    required this.onCustomize,
    required this.onAllTools,
    required this.onFavorites,
    required this.infoOf,
    required this.lastUsed,
    required this.usageCounts,
    required this.favoriteIds,
  });

  final List<ToolDefinition> tools;
  final Profile profile;

  /// Blöcke von „Erfahren“.
  final HomeLayout home;

  /// Die Startseite kennt keine Tabs; sie meldet nur „öffne dieses Tool“.
  final void Function(ToolDefinition tool) onOpen;

  /// „Alle ›“: die ganze Liste, wahlweise zuletzt benutzte zuerst.
  final void Function({required bool recentFirst}) onAllTools;
  final VoidCallback onFavorites;
  final VoidCallback onTools;
  final void Function(MainCategory category) onCategory;
  final VoidCallback onCustomize;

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
                      Profile.expert => _expert(context, locale),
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
          _Tile(
            key: ValueKey('card.${tool.id}'),
            title: tr(locale, tool.titleKey),
            onTap: () => widget.onOpen(tool),
            actions: widget.infoOf(tool).actions,
          ),
      ]),
      ..._categories(locale, BlockMode.tiles),
    ];
  }

  List<Widget> _expert(BuildContext context, String locale) => [
    for (final (:id, :mode) in widget.home.blocks)
      if (mode != BlockMode.off)
        ...switch (id) {
          HomeBlockId.recent => _recent(locale, mode),
          HomeBlockId.favs => _favorites(locale, mode),
          HomeBlockId.freq => _frequent(locale, mode),
          HomeBlockId.intents => _intentBlock(context, locale, mode),
          HomeBlockId.cats => _categories(locale, mode),
        },
    const SizedBox(height: GcwMetrics.space16),
    Center(
      child: OutlinedButton.icon(
        key: const ValueKey('start.customize'),
        onPressed: widget.onCustomize,
        icon: const Icon(Icons.tune),
        label: Text(tr(locale, 'customize.title')),
      ),
    ),
  ];

  List<Widget> _recent(String locale, BlockMode mode) {
    final used = widget.lastUsed;
    final tools = widget.tools.where((t) => used.containsKey(t.id)).toList()
      ..sort((a, b) => used[b.id]!.compareTo(used[a.id]!));
    return [
      _BlockTitle(
        tr(locale, 'block.recent'),
        link: tr(locale, 'start.all'),
        onLink: () => widget.onAllTools(recentFirst: true),
      ),
      if (tools.isEmpty)
        _EmptyCard(tr(locale, 'start.nothing_used'))
      else if (mode == BlockMode.list)
        _list([
          for (final tool in tools.take(widget.home.length)) _row(locale, tool),
        ])
      else
        // Nur hier setzt die Kachel den letzten Stand fort (ui:APP-40).
        _tiles(
          locale,
          tools,
          icon: Icons.history,
          hint: (tool) => widget.infoOf(tool).resume?.label,
          onTap: (tool) =>
              (widget.infoOf(tool).resume?.onResume ??
              () => widget.onOpen(tool))(),
        ),
    ];
  }

  List<Widget> _favorites(String locale, BlockMode mode) {
    final tools =
        widget.tools.where((t) => widget.favoriteIds.contains(t.id)).toList()
          ..sort((a, b) => _byTitle(locale, a, b));
    return [
      _BlockTitle(
        tr(locale, 'block.favs'),
        link: tr(
          locale,
          'start.all_count',
        ).replaceAll('{n}', '${tools.length}'),
        onLink: widget.onFavorites,
      ),
      if (tools.isEmpty)
        _EmptyCard(tr(locale, 'start.no_favorites'))
      else if (mode == BlockMode.list)
        _plainRows(locale, tools)
      else
        _tiles(locale, tools),
    ];
  }

  List<Widget> _frequent(String locale, BlockMode mode) {
    final counts = widget.usageCounts;
    final tools = widget.tools.where((t) => counts.containsKey(t.id)).toList()
      ..sort((a, b) {
        final byCount = counts[b.id]!.compareTo(counts[a.id]!);
        return byCount != 0 ? byCount : _byTitle(locale, a, b);
      });
    return [
      _BlockTitle(tr(locale, 'block.freq')),
      if (tools.isEmpty)
        _EmptyCard(tr(locale, 'start.nothing_used'))
      else if (mode == BlockMode.list)
        _plainRows(locale, tools)
      else
        _tiles(locale, tools, hint: (tool) => '${counts[tool.id]}×'),
    ];
  }

  List<Widget> _categories(String locale, BlockMode mode) {
    final all = toolsByCategory(widget.tools);
    String count(MainCategory c) => toolCount(locale, all[c]!.length);
    final shown = startCategories.where(all.containsKey);
    return [
      _BlockTitle(
        tr(locale, 'block.cats'),
        link: tr(locale, 'start.all'),
        onLink: widget.onTools,
      ),
      if (mode == BlockMode.list)
        _list([
          for (final category in shown)
            CategoryTile(
              category: category,
              subtitle: count(category),
              locale: locale,
              onTap: () => widget.onCategory(category),
            ),
        ])
      else
        _TileGrid([
          for (final category in shown)
            _Tile(
              key: ValueKey('category.${category.id}'),
              icon: categoryIcon(category),
              title: tr(locale, category.titleKey),
              hint: count(category),
              onTap: () => widget.onCategory(category),
            ),
        ]),
    ];
  }

  List<Widget> _intentBlock(
    BuildContext context,
    String locale,
    BlockMode mode,
  ) {
    final all = toolsByCategory(widget.tools);
    final tiles = [
      for (final category in _intents)
        if (all.containsKey(category))
          _Tile(
            key: ValueKey('intent.${category.id}'),
            icon: categoryIcon(category),
            title: tr(locale, 'intent.${category.id}'),
            hint: tr(locale, 'intent.${category.id}_hint'),
            wide: mode == BlockMode.list,
            onTap: () => widget.onCategory(category),
          ),
    ];
    return [
      _BlockTitle(tr(locale, 'block.intents')),
      if (mode == BlockMode.tiles)
        _TileGrid(tiles)
      else
        _list([
          ...tiles,
          _Tile(
            key: const ValueKey('intent.unknown'),
            icon: Icons.lightbulb_outline,
            title: tr(locale, 'intent.unknown'),
            hint: tr(locale, 'intent.unknown_hint'),
            wide: true,
            highlighted: true,
            onTap: widget.onTools,
          ),
        ]),
    ];
  }

  Widget _list(List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: GcwMetrics.space8,
    children: rows,
  );

  /// Zeilen ohne „Fortsetzen“-Pille (Favoriten, Häufig).
  Widget _plainRows(String locale, List<ToolDefinition> tools) => _list([
    for (final tool in tools.take(widget.home.length))
      ToolTile(
        tool: tool,
        locale: locale,
        onTap: () => widget.onOpen(tool),
        info: ToolTileInfo(actions: widget.infoOf(tool).actions),
      ),
  ]);

  Widget _tiles(
    String locale,
    List<ToolDefinition> tools, {
    IconData? icon,
    String? Function(ToolDefinition tool)? hint,
    void Function(ToolDefinition tool)? onTap,
  }) => _TileGrid([
    for (final tool in tools.take(widget.home.length + 1))
      _Tile(
        key: ValueKey('card.${tool.id}'),
        icon: icon ?? ToolTile.iconFor(tool.category),
        title: tr(locale, tool.titleKey),
        hint: hint?.call(tool),
        onTap: () => (onTap ?? widget.onOpen)(tool),
        actions: widget.infoOf(tool).actions,
      ),
  ]);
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

/// Karte oder Kachel für ein Tool, eine Kategorie oder eine Absicht.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.title,
    required this.onTap,
    this.icon,
    this.hint,
    this.actions = const [],
    this.wide = false,
    this.highlighted = false,
  });

  final String title;
  final VoidCallback onTap;
  final IconData? icon;
  final String? hint;

  /// Zeilenmenü bei Langdruck und Rechtsklick (ui:APP-39).
  final List<ToolTileAction> actions;

  /// Als Zeile: Symbol links statt oben.
  final bool wide;

  /// Mit Akzentrahmen und fetter Schrift.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final tokens = GcwTokens.of(context);
    final openMenu = actions.isEmpty
        ? null
        : () => showToolActions(context, actions);
    final symbol = icon == null ? null : Icon(icon, color: tokens.accentText);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GcwMetrics.space4,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
            letterSpacing: 0, // „Verschlüsselungen“ passt so in eine Kachel
          ),
        ),
        if (hint case final hint?)
          Text(hint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
              side: BorderSide(
                color: tokens.accentText,
                width: GcwMetrics.focusWidth,
              ),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: openMenu,
        onSecondaryTap: openMenu,
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space12),
          child: wide
              ? Row(
                  spacing: GcwMetrics.space16,
                  children: [
                    ?symbol,
                    Expanded(child: texts),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: GcwMetrics.space8,
                  children: [?symbol, texts],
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
