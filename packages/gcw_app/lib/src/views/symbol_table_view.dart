/// Darstellung für `SymbolTableBody` (ADR-0047 Nr. 6, BODY-009/010).
///
/// Eine Ansicht für **alle** Symboltabellen: die Tabelle (sortiert, mit
/// `sortHook`), ein Tipp auf ein Symbol hängt seinen Code an das erste
/// Textfeld, und darunter die Symbolfolge zum Eingabetext (`encodeHook`).
/// Die Tabelle kommt über den Asset-Port; die Haken liefert das Tool
/// (`HasSymbolHooks`). Eine Tabelle aus einem Bild-ZIP zeigt Bilder
/// (`symbol_images.dart`), eine aus JSON Code und Namen. Hat das Tool einen Maler
/// (`painter.dart`, ADR-0051), zeichnet er die Folge als Bild; bei einer
/// Bild-Tabelle schaltet das Feld `special_encryption` ihn ab (TL-53).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import '../tool_form.dart';
import 'custom_views.dart';
import 'symbol_images.dart';
import 'symbol_painter.dart';

/// Liest Symbole aus einem Bild; dort lässt sich die Tabelle vorgeben.
const _replacer = 'symbol_replacer';

class SymbolTableView extends StatefulWidget {
  const SymbolTableView({
    super.key,
    required this.entry,
    required this.body,
    required this.assets,
    required this.form,
    required this.locale,
    this.onOpenTool,
  });

  /// Öffnet ein anderes Tool; ohne ihn fehlt der Knopf dafür.
  final Future<void> Function(OpenToolAction action)? onOpenTool;

  final ToolEntry entry;
  final SymbolTableBody body;
  final AssetSource assets;
  final ToolForm form;
  final String locale;

  @override
  State<SymbolTableView> createState() => _SymbolTableViewState();
}

class _SymbolTableViewState extends State<SymbolTableView> {
  SymbolTable? _table;
  bool _failed = false;

  /// Maler des Tools (ADR-0051), sobald geladen; sonst nur Text.
  SymbolPainterBuilder? _painter;

  /// Bilder für den Maler, falls er eigene hat; sonst die der Tabelle.
  Map<String, Uint8List>? _painterImages;

  SymbolTableHooks? get _hooks => switch (widget.entry.tool) {
    final HasSymbolHooks h => h.symbolHooks,
    _ => null,
  };

  /// Das Textfeld, in das die Symbole schreiben (das erste der Richtung).
  FieldSpec? get _textField => widget.body.fields
      .where((f) => f.kind is TextFieldKind && f.activeIn(widget.form.mode))
      .firstOrNull;

  /// Steht hier ein Text, gehören die Symbole zu ihm statt zum Textfeld.
  String? get _symbolText => switch (widget.entry.tool) {
    final HasSymbolText tool => tool.symbolText(widget.form.values()),
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    unawaited(_loadPainter());
    _load();
  }

  @override
  void didUpdateWidget(SymbolTableView old) {
    super.didUpdateWidget(old);
    // Einige Codes sind übersetzte Wörter: neue Sprache, neue Tabelle.
    if (old.locale != widget.locale) _load();
  }

  Future<void> _loadPainter() async {
    try {
      final painter = await ensureSymbolPainter(widget.entry.definition);
      if (painter == null) return;
      final images = painter.ownImages
          ? readSymbolImages(
              await widget.assets.loadBytes(
                widget.body.tablePath.replaceFirst(
                  RegExp(r'\.zip$'),
                  '_encryption.zip',
                ),
              ),
            )
          : null;
      if (!mounted) return;
      setState(() {
        _painter = painter;
        _painterImages = images;
      });
    } on Object catch (error, stack) {
      // Ohne Maler bleibt die Textansicht; der Fehler geht an den globalen
      // Abfang (Q1), nicht in die Stille.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gcw_app views',
          context: ErrorDescription(
            'beim Laden des Symbol-Malers von ${widget.entry.id}',
          ),
        ),
      );
    }
  }

  Future<void> _load() async {
    final locale = widget.locale;
    try {
      final table = await SymbolTable.load(
        widget.body,
        widget.assets,
        tableKey: widget.entry.id.replaceFirst(symbolTablePrefix, ''),
        text: (key) => tr(locale, key),
        hooks: _hooks,
      );
      if (mounted && locale == widget.locale) setState(() => _table = table);
    } on Object {
      // Fehlende oder kaputte Tabelle: das Formular bleibt benutzbar.
      if (mounted) setState(() => _failed = true);
    }
  }

  void _append(SymbolEntry symbol) {
    final field = _textField;
    if (field == null) return;
    final controller = widget.form.textController(field.id);
    controller.text = '${controller.text}${symbol.code}';
  }

  /// „Symboltabelle“, daneben der Weg zu „Symbole im Bild ersetzen“.
  Widget _title(BuildContext context) {
    final locale = widget.locale;
    final definition = widget.entry.definition;
    final open = widget.onOpenTool;
    final target = open != null && definition.opensTools.contains(_replacer)
        ? toolDefinitions.where((tool) => tool.id == _replacer).firstOrNull
        : null;
    return Row(
      children: [
        Expanded(
          child: Text(
            tr(locale, 'symbols_table'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (target != null)
          IconButton(
            key: const ValueKey('symbols.open_replacer'),
            tooltip: tr(
              locale,
              'open_tool_with',
            ).replaceAll('{tool}', tr(locale, target.titleKey)),
            icon: const Icon(Icons.image_search),
            onPressed: () => open!(
              OpenToolAction(_replacer, {
                'source': 'table',
                'table': definition.id.substring(symbolTablePrefix.length),
              }),
            ),
          ),
      ],
    );
  }

  /// Das Blatt des Malers; `null`, wenn es keinen gibt, er abgeschaltet ist
  /// oder kein Zeichen ein Symbol hat. Unbekannte Zeichen fehlen im Blatt.
  Widget? _sheet(BuildContext context, SymbolTable table, String text) {
    final painter = _painter;
    final switchField = widget.body.fields
        .where((f) => f.id == specialEncryptionKey)
        .firstOrNull;
    if (painter == null || switchField == null) return null;
    final on = widget.form.picked(switchField.id) ?? switchField.defaultValue;
    if (on != true) return null;
    final symbols = [...table.encode(text).nonNulls];
    final sheet = painter.build(
      context,
      SymbolPaintRequest(
        symbols: symbols,
        config: widget.body.config,
        locale: widget.locale,
        images: _painterImages ?? table.images,
      ),
    );
    if (sheet == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Denselben Text liest schon das Blatt vor.
        ExcludeSemantics(
          child: Text(
            symbols.map((s) => s.code).join(' '),
            key: const ValueKey('symbols.encoded'),
          ),
        ),
        const SizedBox(height: GcwMetrics.space8),
        sheet,
      ],
    );
  }

  /// Bild-Tabelle: Knöpfe und Symbolfolge stehen über dem Raster, damit sie
  /// auch bei Hunderten Symbolen neben dem Textfeld sichtbar bleiben.
  Widget _imageCard(BuildContext context, SymbolTable table, String text) {
    final other = _symbolText;
    final field = other == null ? _textField : null;
    final shown = other ?? text;
    return Card(
      key: const ValueKey('symbols.view'),
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: double.infinity),
            if (field != null)
              SymbolTextActions(
                controller: widget.form.textController(field.id),
                locale: widget.locale,
              ),
            if (shown.isNotEmpty) ...[
              Text(
                tr(widget.locale, 'symbols_encoded'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              _sheet(context, table, shown) ??
                  SymbolSequence(
                    key: const ValueKey('symbols.sequence'),
                    table: table,
                    text: shown,
                  ),
            ],
            if (other == null) ...[
              const SizedBox(height: GcwMetrics.space12),
              _title(context),
              const SizedBox(height: GcwMetrics.space8),
              SymbolGrid(table: table, onTap: _append),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const SizedBox.shrink();
    final table = _table;
    final theme = Theme.of(context);
    if (table == null) {
      return Padding(
        padding: const EdgeInsets.all(GcwMetrics.space8),
        child: Text(tr(widget.locale, 'symbols_loading')),
      );
    }
    final field = _textField;
    return ListenableBuilder(
      listenable: widget.form,
      builder: (context, _) {
        final current = field == null
            ? ''
            : widget.form.textController(field.id).text;
        if (table.images.isNotEmpty) {
          return _imageCard(context, table, current);
        }
        final encoded = [...table.encode(current).nonNulls];
        return Card(
          key: const ValueKey('symbols.view'),
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title(context),
                const SizedBox(height: GcwMetrics.space8),
                Wrap(
                  spacing: GcwMetrics.space8,
                  runSpacing: GcwMetrics.space8,
                  children: [
                    for (final symbol in table.entries)
                      ActionChip(
                        key: ValueKey('symbols.chip.${symbol.code}'),
                        label: Text('${symbol.code} · ${symbol.name}'),
                        onPressed: () => _append(symbol),
                      ),
                  ],
                ),
                if (encoded.isNotEmpty) ...[
                  const SizedBox(height: GcwMetrics.space12),
                  Text(
                    tr(widget.locale, 'symbols_encoded'),
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(
                    encoded.map((e) => e.code).join(' '),
                    key: const ValueKey('symbols.encoded'),
                    style: theme.textTheme.titleMedium,
                  ),
                  // Bild zur Folge, falls das Tool einen Maler hat (BODY-014).
                  ?_painter?.build(
                    context,
                    SymbolPaintRequest(
                      symbols: encoded,
                      config: widget.body.config,
                      locale: widget.locale,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
