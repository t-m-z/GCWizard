/// View des Tools `multi_tool` (`CustomBody`, ADR-0047/0051): Eingabe, eigene
/// Auswahl der Decoder und je Treffer ein Abschnitt.
library;

import 'dart:async';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/result_view.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/tool_view.dart';
import 'decoder_dialog.dart';
import 'selection.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const MultiToolView();

final class MultiToolView extends ToolViewBuilder {
  const MultiToolView();

  @override
  Widget? build(BuildContext context, ToolViewController c) =>
      _Page(key: const ValueKey('view.multi_tool'), controller: c);

  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) {
    if (output is! SectionsOutput) return null;
    if (output.sections.isEmpty) {
      return '${c.values['input'] ?? ''}'.isEmpty
          ? const SizedBox.shrink()
          : Text(tr(c.locale, 'multi_tool.none'));
    }
    final texts = <Map<String, Object?>>[];
    final images = <({String labelKey, ToolOutput output})>[];
    for (final section in output.sections) {
      if (section.output case CustomOutput(:final data)) {
        texts.addAll((data['decodings']! as List<Object?>).cast());
      } else {
        images.add(section);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (texts.isNotEmpty) _Decodings(texts, c),
        if (images.isNotEmpty)
          GcwResultView(
            output: SectionsOutput(images),
            error: null,
            locale: c.locale,
            clipboard: c.clipboard,
            saveFile: c.saveFile!,
            fileOpener: c.fileOpener,
          ),
      ],
    );
  }

  @override
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) =>
      TabPreview(title, lines: ['${values['input'] ?? ''}']);
}

/// Die Texte, je mit Titel und Kopierknopf.
class _Decodings extends StatelessWidget {
  const _Decodings(this.decodings, this.controller);

  final List<Map<String, Object?>> decodings;
  final ToolViewController controller;

  /// Koordinaten stehen im Format der Einstellungen. Im üblichen genügen die
  /// drei Nachkommastellen aus dem Kern.
  String _textOf(Map<String, Object?> decoding) {
    final text = '${decoding['text']}';
    final format = coordinateFormatByKey(controller.coordinateFormat ?? '');
    if (format == null || format == catalogs.defaultFormat) return text;
    if (decoding case {
      'latitude': final double latitude,
      'longitude': final double longitude,
    }) {
      return format
          .format(
            Coordinate(latitude, longitude),
            format.options(null, controller.form.ellipsoid),
          )
          .replaceAll('\n', ' ');
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ToolViewController(:locale, :clipboard) = controller;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GcwMetrics.space12,
          children: [
            for (final (i, decoding) in decodings.indexed)
              Row(
                key: ValueKey('multi_tool.result.$i'),
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MultiToolInstance(
                            multiToolMembers.firstWhere(
                              (member) => member.id == decoding['decoder'],
                            ),
                            (decoding['options']! as Map<String, Object?>)
                                .cast(),
                          ).title((key) => tr(locale, key)),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SelectableText(
                          _textOf(decoding),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: tr(locale, 'copy'),
                    icon: const Icon(Icons.copy),
                    onPressed: () => copyResultText(
                      context,
                      locale,
                      clipboard,
                      _textOf(decoding),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatefulWidget {
  const _Page({super.key, required this.controller});

  final ToolViewController controller;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final _store = SelectionStore(_c.data);

  /// Die gespeicherte Auswahl; leer = Standard, `null` = noch nicht gelesen.
  List<SelectedDecoder>? _mine;
  bool _failed = false;
  bool _open = false;

  ToolViewController get _c => widget.controller;
  String get _locale => _c.locale;
  String get _text => '${_c.values['decoders'] ?? ''}';
  String _t(String name) => tr(_locale, 'multi_tool.$name');

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(_Page old) {
    super.didUpdateWidget(old);
    _useMine();
  }

  Future<void> _load() async {
    try {
      final items = await _store.load();
      if (mounted) setState(() => _mine = items);
    } on Object {
      // Kaputte Daten bleiben liegen (STATE-011), gerechnet wird mit dem
      // Standard.
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) _useMine();
  }

  /// Ohne Auswahl im Tab gilt die eigene. Sie kommt erst mit der ersten
  /// Eingabe ins Feld, damit das bloße Öffnen nichts ändert.
  void _useMine() {
    final mine = _mine;
    if (mine == null || mine.isEmpty || _text.isNotEmpty) return;
    if ('${_c.values['input'] ?? ''}'.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _text.isEmpty) _c.setValue('decoders', textOf(mine));
    });
  }

  /// Die Auswahl im Tab ist die gespeicherte.
  bool get _isMine {
    final mine = _mine;
    if (_text.isEmpty) return true;
    return mine != null &&
        _text == textOf(mine.isEmpty ? standardSelection() : mine);
  }

  /// `null`, wenn das Feld einen unbekannten Decoder nennt.
  List<SelectedDecoder>? get _items {
    if (_isMine) {
      final mine = _mine ?? const [];
      return mine.isEmpty ? standardSelection() : [...mine];
    }
    return selectionOf(_text);
  }

  Future<void> _save(List<SelectedDecoder> items) async {
    setState(() => _mine = items);
    try {
      await _store.save(items);
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _change(void Function(List<SelectedDecoder> items) change) {
    final items = _items;
    if (items == null) return;
    final save = _isMine && !_failed;
    change(items);
    if (save) unawaited(_save(items));
    _c.setValue('decoders', textOf(items));
  }

  Future<void> _add() async {
    final instance = await editDecoder(
      context,
      locale: _locale,
      clipboard: _c.clipboard,
    );
    if (instance == null || !mounted) return;
    // Wie in der alten App vorn, dort steht auch das Ergebnis zuerst.
    _change(
      (items) => items.insert(0, (id: freeId(items), instance: instance)),
    );
  }

  Future<void> _edit(SelectedDecoder item) async {
    final instance = await editDecoder(
      context,
      locale: _locale,
      clipboard: _c.clipboard,
      instance: item.instance,
    );
    if (instance == null || !mounted) return;
    _change((items) {
      final index = items.indexWhere((other) => other.id == item.id);
      if (index >= 0) items[index] = (id: item.id, instance: instance);
    });
  }

  Future<void> _reset() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(_t('reset_ask')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(tr(_locale, 'cancel')),
          ),
          FilledButton(
            key: const ValueKey('multi_tool.reset_confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(_t('reset')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _failed = false);
    unawaited(_save([]));
    _c.setValue('decoders', '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GcwMetrics.space8,
      children: [
        _c.field('input'),
        _c.field('key'),
        Text(_t('key_help'), style: theme.textTheme.bodySmall),
        if (_c.form.visibleFields.contains(ellipsoidField))
          _c.field('ellipsoid'),
        if (_failed)
          Text(
            _t('storage_failed'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        if (items == null)
          _c.field('decoders')
        else
          Column(
            key: const ValueKey('field:decoders'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_mine != null && !_isMine) _foreign(theme, items),
              ListTile(
                key: const ValueKey('multi_tool.toggle'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.tune),
                title: Text(_t('active').replaceAll('{n}', '${items.length}')),
                trailing: Icon(_open ? Icons.expand_less : Icons.expand_more),
                onTap: () => setState(() => _open = !_open),
              ),
              if (_open) ..._list(items),
            ],
          ),
      ],
    );
  }

  Widget _foreign(ThemeData theme, List<SelectedDecoder> items) => Card(
    key: const ValueKey('multi_tool.foreign'),
    color: theme.colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t('foreign')),
          Wrap(
            spacing: GcwMetrics.space8,
            children: [
              TextButton(
                key: const ValueKey('multi_tool.keep'),
                onPressed: () => unawaited(_save(items)),
                child: Text(_t('keep')),
              ),
              TextButton(
                key: const ValueKey('multi_tool.mine'),
                onPressed: () => _c.setValue('decoders', textOf(_mine!)),
                child: Text(_t('mine')),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _list(List<SelectedDecoder> items) => [
    Wrap(
      spacing: GcwMetrics.space8,
      runSpacing: GcwMetrics.space8,
      children: [
        FilledButton.tonalIcon(
          key: const ValueKey('multi_tool.add'),
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: Text(_t('add')),
        ),
        TextButton(
          key: const ValueKey('multi_tool.reset'),
          onPressed: _reset,
          child: Text(_t('reset')),
        ),
      ],
    ),
    for (final (i, item) in items.indexed)
      ListTile(
        key: ValueKey('multi_tool.item.${item.id}'),
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(item.instance.title((key) => tr(_locale, key))),
        onTap: item.instance.member.options.isEmpty ? null : () => _edit(item),
        trailing: PopupMenuButton<VoidCallback>(
          key: ValueKey('multi_tool.menu.${item.id}'),
          tooltip: _t('more'),
          onSelected: (action) => action(),
          itemBuilder: (context) => [
            if (item.instance.member.options.isNotEmpty)
              PopupMenuItem(value: () => _edit(item), child: Text(_t('edit'))),
            if (i > 0)
              PopupMenuItem(
                value: () =>
                    _change((items) => items.insert(i - 1, items.removeAt(i))),
                child: Text(_t('up')),
              ),
            if (i < items.length - 1)
              PopupMenuItem(
                value: () =>
                    _change((items) => items.insert(i + 1, items.removeAt(i))),
                child: Text(_t('down')),
              ),
            // Ohne Decoder wäre wieder die Standardauswahl gemeint.
            if (items.length > 1)
              PopupMenuItem(
                value: () => _change((items) => items.removeAt(i)),
                child: Text(_t('delete')),
              ),
          ],
        ),
      ),
  ];
}
