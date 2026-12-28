/// Suchansicht `/search` (UIX-APP-009, ui:APP-65–76): Feld mit Fokus, darunter
/// zuletzt benutzte Tools und Suchbegriffe oder die Treffer.
library;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'tool_tile.dart';

/// Öffnet ein Tool, bei einem Familienmitglied gleich mit dieser Auswahl.
typedef OpenHit = void Function(ToolDefinition tool, {String? member});

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.search,
    required this.initialQuery,
    required this.onQuery,
    required this.recentTools,
    required this.recentSearches,
    required this.onSubmitted,
    required this.onOpen,
    required this.onClose,
    required this.infoOf,
  });

  final ToolSearch search;

  /// Suchtext beim Zurückkommen aus einem Tool; [onQuery] meldet jede Änderung.
  final String initialQuery;
  final ValueChanged<String> onQuery;

  /// Die zuletzt benutzten Tools, neueste zuerst.
  final List<ToolDefinition> recentTools;
  final List<String> recentSearches;

  /// Enter im Feld: Begriff merken.
  final ValueChanged<String> onSubmitted;
  final OpenHit onOpen;
  final VoidCallback onClose;
  final ToolTileInfoOf infoOf;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _text = TextEditingController(text: widget.initialQuery);
  final _field = FocusNode();
  final _firstHit = FocusNode();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    _firstHit.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed(String text) {
    setState(() {});
    _scroll.jumpTo(0); // neue Eingabe, neue Liste: oben anfangen
    widget.onQuery(text);
  }

  void _use(String term) {
    _text.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    _changed(term);
    _field.requestFocus();
  }

  void _submit(String text) {
    widget.onSubmitted(text);
    _field.requestFocus(); // Enter nähme dem Feld sonst den Fokus
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final query = _text.text.trim();
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GcwMetrics.space16,
                  vertical: GcwMetrics.space8,
                ),
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.arrowDown):
                        _firstHit.requestFocus,
                  },
                  child: TextField(
                    key: const ValueKey('search'),
                    controller: _text,
                    focusNode: _field,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: tr(locale, 'search'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        key: const ValueKey('search.close'),
                        tooltip: tr(locale, 'search_close'),
                        icon: const Icon(Icons.close),
                        onPressed: widget.onClose,
                      ),
                      isDense: true,
                    ),
                    onChanged: _changed,
                    onSubmitted: _submit,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(
                    GcwMetrics.space16,
                    0,
                    GcwMetrics.space16,
                    GcwMetrics.space24,
                  ),
                  children: query.isEmpty
                      ? _suggestions(locale)
                      : searchHitRows(
                          locale,
                          search: widget.search,
                          query: query,
                          onOpen: widget.onOpen,
                          infoOf: widget.infoOf,
                          firstFocus: _firstHit,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _suggestions(String locale) {
    final tools = widget.recentTools.take(3);
    return [
      if (tools.isNotEmpty) ...[
        _Heading(tr(locale, 'block.recent')),
        for (final (i, tool) in tools.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
            child: ToolTile(
              tool: tool,
              locale: locale,
              onTap: () => widget.onOpen(tool),
              info: widget.infoOf(tool),
              focusNode: i == 0 ? _firstHit : null,
            ),
          ),
      ],
      if (widget.recentSearches.isNotEmpty) ...[
        _Heading(tr(locale, 'search_recent')),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, term) in widget.recentSearches.indexed) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: GcwMetrics.space16,
                    endIndent: GcwMetrics.space16,
                  ),
                ListTile(
                  key: ValueKey('search.recent.$term'),
                  leading: const Icon(Icons.schedule),
                  title: Text(term),
                  onTap: () => _use(term),
                ),
              ],
            ],
          ),
        ),
      ],
    ];
  }
}

/// Trefferzahl und eine Zeile je Treffer, auch für `/404`. [firstFocus] gehört
/// der ersten Trefferzeile (ui:APP-73).
List<Widget> searchHitRows(
  String locale, {
  required ToolSearch search,
  required String query,
  required OpenHit onOpen,
  required ToolTileInfoOf infoOf,
  FocusNode? firstFocus,
}) {
  final hits = search.find(query);
  return [
    Semantics(
      liveRegion: true,
      child: hits.isEmpty
          ? Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(GcwMetrics.space16),
                child: Text(
                  tr(locale, 'search_none').replaceAll('{q}', query.trim()),
                ),
              ),
            )
          : Text(
              tr(
                locale,
                hits.length == 1 ? 'search_hits_one' : 'search_hits',
              ).replaceAll('{n}', '${hits.length}'),
            ),
    ),
    for (final (i, hit) in hits.indexed)
      Padding(
        padding: const EdgeInsets.only(top: GcwMetrics.space8),
        child: ToolTile(
          tool: hit.tool,
          hit: hit,
          locale: locale,
          onTap: () => onOpen(hit.tool, member: hit.memberId),
          // Stand und Menü gelten dem Tool, nicht einem Mitglied.
          info: hit.memberId == null ? infoOf(hit.tool) : ToolTileInfo.none,
          focusNode: i == 0 ? firstFocus : null,
        ),
      ),
  ];
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: GcwMetrics.space12),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
