/// Eingaben mit Namen (`ToolDefinition.savedInputs`), zum Beispiel eigene
/// Alphabete: Speicher, Knöpfe unter dem Formular und die Liste dazu.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'tokens.dart';
import 'tool_data.dart';
import 'ui_kit/gcw_dialogs.dart';

/// Ein Satz: Feld-IDs mit ihren Rohwerten.
typedef SavedInput = ({String name, Map<String, Object?> values});

/// Der Ort der Sätze zu [saved] (STATE-008, STATE-029).
ToolDataStore savedInputStore(
  KeyValueStore storage,
  String toolId,
  SavedInputs saved,
) => ToolDataStore(storage, switch (saved.shared) {
  final kind? => 'shared/$kind',
  null => toolId,
});

/// Liest alle Sätze. Unlesbares wirft eine `FormatException` (STATE-011).
Future<List<SavedInput>> readSavedInputs(ToolDataStore data) async {
  final raw = await data.read();
  if (raw == null) return [];
  if (raw is! List<Object?>) throw const FormatException('saved_inputs');
  return [
    for (final item in raw)
      if (item case {
        'name': final String name,
        'values': final Map<String, Object?> values,
      })
        (name: name, values: values)
      else
        throw const FormatException('saved_inputs'),
  ];
}

Future<void> writeSavedInputs(ToolDataStore data, List<SavedInput> items) =>
    data.write([
      for (final (:name, :values) in items) {'name': name, 'values': values},
    ]);

/// Fügt [added] an. Gleiche Sätze entfallen; ist nur der Name vergeben, bekommt
/// der neue eine Nummer. Liefert, wie viele dazugekommen sind.
Future<int> addSavedInputs(
  ToolDataStore data,
  Iterable<SavedInput> added,
) async {
  final items = await readSavedInputs(data);
  final known = {for (final item in items) item.name: jsonEncode(item.values)};
  final before = items.length;
  for (final (:name, :values) in added) {
    final content = jsonEncode(values);
    var free = name;
    for (var n = 2; known.containsKey(free) && known[free] != content; n++) {
      free = '$name ($n)';
    }
    if (known.containsKey(free)) continue;
    known[free] = content;
    items.add((name: free, values: values));
  }
  if (items.length > before) await writeSavedInputs(data, items);
  return items.length - before;
}

/// „Eingabe speichern“ und „Gespeicherte“ unter dem Formular.
class SavedInputsBar extends StatefulWidget {
  const SavedInputsBar({
    super.key,
    required this.saved,
    required this.data,
    required this.values,
    required this.locale,
    required this.onOpen,
  });

  final SavedInputs saved;
  final ToolDataStore data;

  /// Aktuelle Rohwerte des Formulars.
  final Map<String, Object?> values;
  final String locale;

  /// Übernimmt Feldwerte in das Formular.
  final void Function(Map<String, Object?> values) onOpen;

  @override
  State<SavedInputsBar> createState() => _SavedInputsBarState();
}

class _SavedInputsBarState extends State<SavedInputsBar> {
  /// `null`, solange die Sätze nicht gelesen sind.
  List<SavedInput>? _items;
  bool _unreadable = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    List<SavedInput>? items;
    try {
      items = await readSavedInputs(widget.data);
    } on FormatException {
      _unreadable = true;
    }
    if (mounted) setState(() => _items = items);
  }

  String _text(String name) => tr(widget.locale, 'saved.$name');

  /// Ändert die Sätze. Ein anderer Tab kann sie inzwischen geändert haben,
  /// darum zählt der Stand im Speicher.
  Future<void> _change(void Function(List<SavedInput> items) change) async {
    try {
      final items = await readSavedInputs(widget.data);
      change(items);
      await writeSavedInputs(widget.data, items);
      if (mounted) setState(() => _items = items);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gcw_app saved inputs',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_text('failed'))));
    }
  }

  Future<void> _save() async {
    final values = {
      for (final id in widget.saved.fields) id: ?widget.values[id],
    };
    final name = await askText(
      context,
      locale: widget.locale,
      title: _text('save'),
      label: _text('name'),
      action: tr(widget.locale, 'save'),
      check: (text) => text.isEmpty ? _text('name_missing') : null,
    );
    if (name == null || !mounted) return;
    await _read();
    if (!mounted || _unreadable) return;
    if (_items!.any((item) => item.name == name) &&
        !await confirm(
          context,
          locale: widget.locale,
          text: _text('replace').replaceAll('{name}', name),
          action: _text('replace_action'),
        )) {
      return;
    }
    await _change((items) {
      final item = (name: name, values: values);
      final i = items.indexWhere((item) => item.name == name);
      i < 0 ? items.add(item) : items[i] = item;
    });
  }

  Future<void> _open() async {
    await _read();
    if (!mounted || _unreadable) return;
    final item = await showModalBottomSheet<SavedInput>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, rebuild) => _list(sheet, () {
          if (sheet.mounted) rebuild(() {});
        }),
      ),
    );
    if (item == null) return;
    widget.onOpen({...item.values, ...widget.saved.onOpen});
  }

  Widget _list(BuildContext sheet, VoidCallback rebuild) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
      ),
      child: ListView(
        key: const ValueKey('saved.list'),
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GcwMetrics.space16,
              vertical: GcwMetrics.space8,
            ),
            child: Text(
              _text('title'),
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
          ),
          for (final item in _items!)
            ListTile(
              key: ValueKey('saved.item.${item.name}'),
              title: Text(item.name),
              subtitle: Text(
                '${item.values[widget.saved.fields.first] ?? ''}'.replaceAll(
                  '\n',
                  '; ',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.of(sheet).pop(item),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: ValueKey('saved.rename.${item.name}'),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: _text('rename'),
                    onPressed: () async {
                      await _rename(sheet, item.name);
                      rebuild();
                    },
                  ),
                  IconButton(
                    key: ValueKey('saved.delete.${item.name}'),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: _text('delete'),
                    onPressed: () async {
                      await _delete(sheet, item.name);
                      rebuild();
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Future<void> _rename(BuildContext sheet, String old) async {
    final name = await askText(
      sheet,
      locale: widget.locale,
      title: _text('rename'),
      label: _text('name'),
      action: tr(widget.locale, 'save'),
      initial: old,
      check: (text) => text.isEmpty
          ? _text('name_missing')
          : text != old && _items!.any((item) => item.name == text)
          ? _text('exists')
          : null,
    );
    if (name == null || name == old) return;
    await _change((items) {
      final i = items.indexWhere((item) => item.name == old);
      if (i >= 0) items[i] = (name: name, values: items[i].values);
    });
  }

  Future<void> _delete(BuildContext sheet, String name) async {
    final sure = await confirm(
      sheet,
      locale: widget.locale,
      text: _text('delete_ask').replaceAll('{name}', name),
      action: _text('delete'),
    );
    if (sure) {
      await _change((items) => items.removeWhere((item) => item.name == name));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unreadable) return Text(_text('unreadable'));
    final items = _items;
    final empty = '${widget.values[widget.saved.fields.first] ?? ''}'
        .trim()
        .isEmpty;
    return Wrap(
      spacing: GcwMetrics.space8,
      children: [
        TextButton.icon(
          key: const ValueKey('saved.save'),
          onPressed: items == null || empty ? null : _save,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(tr(widget.locale, 'save')),
        ),
        if (items != null && items.isNotEmpty)
          TextButton.icon(
            key: const ValueKey('saved.open'),
            onPressed: _open,
            icon: const Icon(Icons.bookmarks_outlined),
            label: Text(_text('open').replaceAll('{count}', '${items.length}')),
          ),
      ],
    );
  }
}
