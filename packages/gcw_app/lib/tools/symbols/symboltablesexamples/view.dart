/// View des Tools `symboltablesexamples` (`CustomBody`, ADR-0047/0051): Tabellen
/// auswählen und denselben Text in jeder davon sehen.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/views/symbol_images.dart';
import '../../../src/views/tool_view.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const SymbolTablesExamplesView();

/// Die gewählten Tabellen; leer heißt alle.
Set<String> _chosen(ToolViewController c) => {
  for (final key in '${c.values['tables'] ?? ''}'.split(','))
    if (key.trim().isNotEmpty) key.trim(),
};

final class SymbolTablesExamplesView extends ToolViewBuilder {
  const SymbolTablesExamplesView();

  @override
  Widget? build(BuildContext context, ToolViewController c) {
    final tables = c.symbolTables.tables(c.locale);
    return Column(
      key: const ValueKey('view.symboltablesexamples'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        c.field('input'),
        const SizedBox(height: GcwMetrics.space8),
        ListenableBuilder(
          listenable: c.form,
          builder: (context, _) {
            final chosen = _chosen(c);
            final count = tables.where((t) => chosen.contains(t.key)).length;
            return Wrap(
              // Diese Zeile ist die Eingabe des Feldes `tables`.
              key: const ValueKey('field:tables'),
              spacing: GcwMetrics.space8,
              runSpacing: GcwMetrics.space8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  count == 0
                      ? tr(c.locale, 'symboltablesexamples.all')
                      : tr(c.locale, 'symboltablesexamples.count')
                            .replaceAll('{n}', '$count')
                            .replaceAll('{m}', '${tables.length}'),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('symboltablesexamples.choose'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        Dialog.fullscreen(child: _Picker(c, tables)),
                  ),
                  icon: const Icon(Icons.checklist),
                  label: Text(tr(c.locale, 'symboltablesexamples.choose')),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) {
    final text = output.display;
    if (text.isEmpty) return null;
    final chosen = _chosen(c);
    final tables = [...c.symbolTables.tables(c.locale)];
    if (tables.any((t) => chosen.contains(t.key))) {
      tables.removeWhere((t) => !chosen.contains(t.key));
    }
    return _Examples(
      // Andere Auswahl: wieder von vorn.
      key: ValueKey(tables.map((t) => t.key).join(',')),
      tables: tables,
      text: text,
      controller: c,
    );
  }
}

/// Alle Tabellen mit ihrem Bild zum Ankreuzen. Gebaut wird nur, was zu sehen
/// ist: Es sind Hunderte.
class _Picker extends StatefulWidget {
  const _Picker(this.controller, this.tables);

  final ToolViewController controller;
  final List<({String key, String title})> tables;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late final Set<String> _keys = _chosen(widget.controller);
  String _filter = '';

  String get _locale => widget.controller.locale;

  void _change(VoidCallback change) {
    setState(change);
    widget.controller.setValue('tables', (_keys.toList()..sort()).join(','));
  }

  @override
  Widget build(BuildContext context) {
    final needle = normalizeSearch(_filter);
    final shown = [
      for (final table in widget.tables)
        if (normalizeSearch(table.title).contains(needle)) table,
    ];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('symboltablesexamples.close'),
          tooltip: tr(_locale, 'symboltablesexamples.done'),
          icon: const Icon(Icons.check),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(_locale, 'symboltablesexamples.count')
              .replaceAll('{n}', '${_keys.length}')
              .replaceAll('{m}', '${widget.tables.length}'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: GcwMetrics.space8,
          children: [
            TextField(
              key: const ValueKey('symboltablesexamples.filter'),
              decoration: InputDecoration(
                hintText: tr(_locale, 'search_in_list'),
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _filter = value),
            ),
            Wrap(
              spacing: GcwMetrics.space8,
              children: [
                TextButton(
                  key: const ValueKey('symboltablesexamples.add'),
                  onPressed: () =>
                      _change(() => _keys.addAll(shown.map((t) => t.key))),
                  child: Text(tr(_locale, 'symboltablesexamples.add')),
                ),
                TextButton(
                  key: const ValueKey('symboltablesexamples.clear'),
                  onPressed: () => _change(_keys.clear),
                  child: Text(tr(_locale, 'symboltablesexamples.clear')),
                ),
              ],
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 120,
                  // Zwei Zeilen Titel, auch bei großer Schrift.
                  mainAxisExtent:
                      72 + MediaQuery.textScalerOf(context).scale(36),
                  mainAxisSpacing: GcwMetrics.space8,
                  crossAxisSpacing: GcwMetrics.space8,
                ),
                itemCount: shown.length,
                itemBuilder: (context, i) => _tile(context, shown[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, ({String key, String title}) table) {
    final on = _keys.contains(table.key);
    void toggle() =>
        _change(() => on ? _keys.remove(table.key) : _keys.add(table.key));
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      key: ValueKey('symboltablesexamples.tile.${table.key}'),
      label: table.title,
      checked: on,
      excludeSemantics: true,
      onTap: toggle,
      child: Material(
        color: on ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(GcwMetrics.space8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space4),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    _Loaded(
                      key: ValueKey(table.key),
                      load: () =>
                          widget.controller.symbolTables.logo(table.key),
                      builder: (context, Uint8List? logo) => SymbolImage(logo),
                    ),
                    if (on) Icon(Icons.check_circle, color: scheme.primary),
                  ],
                ),
                Expanded(
                  child: Text(
                    table.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Text in jeder Tabelle, wenige auf einmal: Jede Tabelle bringt ihre
/// Bilder erst mit, wenn sie gezeigt wird.
class _Examples extends StatefulWidget {
  const _Examples({
    super.key,
    required this.tables,
    required this.text,
    required this.controller,
  });

  final List<({String key, String title})> tables;
  final String text;
  final ToolViewController controller;

  @override
  State<_Examples> createState() => _ExamplesState();
}

class _ExamplesState extends State<_Examples> {
  static const _step = 20;
  int _count = _step;

  @override
  Widget build(BuildContext context) {
    final ToolViewController(:locale, :symbolTables) = widget.controller;
    final rest = widget.tables.length - _count;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (:key, :title) in widget.tables.take(_count)) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    key: ValueKey('symboltablesexamples.open.$key'),
                    tooltip: tr(
                      locale,
                      'open_tool_with',
                    ).replaceAll('{tool}', title),
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => widget.controller.openTool(
                      OpenToolAction('$symbolTablePrefix$key', {
                        'input': widget.text,
                      }),
                    ),
                  ),
                ],
              ),
              _Loaded(
                key: ValueKey('$key $locale'),
                load: () => symbolTables.load(key, locale),
                builder: (context, SymbolTable? table) => table == null
                    ? const SizedBox(height: GcwMetrics.minTap)
                    : table.encode(widget.text).nonNulls.isEmpty
                    ? Text(tr(locale, 'symboltablesexamples.nothing'))
                    : SymbolSequence(
                        key: ValueKey('symboltablesexamples.symbols.$key'),
                        table: table,
                        text: widget.text,
                        gaps: false,
                      ),
              ),
              const SizedBox(height: GcwMetrics.space12),
            ],
            if (rest > 0)
              FilledButton.tonal(
                key: const ValueKey('symboltablesexamples.more'),
                onPressed: () => setState(() => _count += _step),
                child: Text(
                  tr(
                    locale,
                    'symboltablesexamples.more',
                  ).replaceAll('{n}', '${rest < _step ? rest : _step}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lädt einmal und baut dann; bis dahin und bei einem Fehler mit `null`.
class _Loaded<T> extends StatefulWidget {
  const _Loaded({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T? value) builder;

  @override
  State<_Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<_Loaded<T>> {
  late final Future<T> _value = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _value,
    builder: (context, snapshot) => widget.builder(context, snapshot.data),
  );
}
