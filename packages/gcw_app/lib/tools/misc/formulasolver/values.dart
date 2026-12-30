/// Werte der Variablen: direkt in der Zeile ändern, unten einen neuen anlegen.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_text_input.dart';
import 'dialogs.dart';
import 'group.dart';

typedef GroupChange = void Function(void Function(Group group) change);

final _letters = RegExp(r'\p{L}', unicode: true);

/// Nur Buchstaben und Leerraum: eher ein Wort als eine Rechnung.
final _word = RegExp(r'^[\p{L}\s]{2,}$', unicode: true);

final _range = RegExp(
  r'^\s*\d+\s*(-\s*\d+\s*(#\s*[1-9]\d*\s*)?)?'
  r'(,\s*\d+\s*(-\s*\d+\s*(#\s*[1-9]\d*\s*)?)?)*$',
);

/// Mit Komma oder `#` kann ein Wert nur eine Aufzählung sein.
bool _isList(String text) =>
    text.contains(RegExp('[,#]')) && _range.hasMatch(text);

String _quoted(String text) => text.contains('"') ? "'$text'" : '"$text"';

String? _nameError(String name, Group group, String locale, {int? own}) {
  if (!_letters.hasMatch(name)) {
    return tr(locale, 'formulasolver.value_letters');
  }
  for (final (i, value) in group.values.indexed) {
    if (i != own && value.name.toLowerCase() == name.toLowerCase()) {
      return tr(locale, 'formulasolver.value_twice');
    }
  }
  return null;
}

class ValueList extends StatefulWidget {
  const ValueList({
    super.key,
    required this.group,
    required this.locale,
    required this.clipboard,
    required this.onChange,
  });

  final Group group;
  final String locale;
  final ClipboardService clipboard;
  final GroupChange onChange;

  @override
  State<ValueList> createState() => _ValueListState();
}

class _ValueListState extends State<ValueList> {
  late final _name = TextEditingController(text: widget.group.nextValueName);
  final _value = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  String _t(String name) => tr(widget.locale, 'formulasolver.$name');

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final name = _name.text.trim(), text = _value.text.trim();
    final error = _nameError(name, widget.group, widget.locale);
    setState(() => _error = error);
    if (error != null || text.isEmpty) return;
    widget.onChange((group) {
      group.values.add(Value(name, text, range: _isList(text)));
      _name.text = group.nextValueName;
    });
    _value.clear();
    _focus.requestFocus();
  }

  Future<void> _rename(int index, Value value) async {
    final name = await askText(
      context,
      locale: widget.locale,
      title: _t('rename'),
      label: _t('value_name'),
      action: tr(widget.locale, 'formulasolver.done'),
      initial: value.name,
      check: (name) =>
          _nameError(name, widget.group, widget.locale, own: index),
    );
    if (name != null) {
      widget.onChange((group) => group.values[index].name = name);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: GcwMetrics.space8,
    children: [
      for (final (i, value) in widget.group.values.indexed)
        _ValueRow(
          key: ValueKey('formulasolver.value.$i'),
          index: i,
          value: value,
          names: {
            for (final other in widget.group.values) other.name.toLowerCase(),
          },
          locale: widget.locale,
          clipboard: widget.clipboard,
          onChange: (change) =>
              widget.onChange((group) => change(group.values[i])),
          onRename: () => _rename(i, value),
          onDelete: () => widget.onChange((group) {
            group.values.removeAt(i);
            _name.text = group.nextValueName;
          }),
        ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space8,
        children: [
          SizedBox(
            width: 80,
            child: TextField(
              key: const ValueKey('formulasolver.new_name'),
              controller: _name,
              autocorrect: false,
              decoration: InputDecoration(labelText: _t('value_name')),
            ),
          ),
          Expanded(
            child: TextField(
              key: const ValueKey('formulasolver.new_value'),
              controller: _value,
              focusNode: _focus,
              autocorrect: false,
              onSubmitted: (_) => _add(),
              contextMenuBuilder: (context, state) => gcwTextContextMenu(
                context,
                state,
                locale: widget.locale,
                clipboard: widget.clipboard,
                inputType: GcwInputType.text,
              ),
              decoration: InputDecoration(
                labelText: _t('value'),
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
          ),
          IconButton.filledTonal(
            key: const ValueKey('formulasolver.value_add'),
            tooltip: _t('value_add'),
            onPressed: _add,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    ],
  );
}

class _ValueRow extends StatefulWidget {
  const _ValueRow({
    super.key,
    required this.index,
    required this.value,
    required this.names,
    required this.locale,
    required this.clipboard,
    required this.onChange,
    required this.onRename,
    required this.onDelete,
  });

  final int index;
  final Value value;

  /// Alle vergebenen Namen, klein geschrieben.
  final Set<String> names;
  final String locale;
  final ClipboardService clipboard;
  final void Function(void Function(Value value) change) onChange;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  State<_ValueRow> createState() => _ValueRowState();
}

class _ValueRowState extends State<_ValueRow> {
  late final _text = TextEditingController(text: widget.value.text);

  String _t(String name) => tr(widget.locale, 'formulasolver.$name');

  @override
  void didUpdateWidget(_ValueRow old) {
    super.didUpdateWidget(old);
    // Nur bei einer Änderung von außen: Sonst spränge der Cursor.
    if (_text.text != widget.value.text) _text.text = widget.value.text;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _toggleRange() => widget.onChange((value) => value.range = !value.range);

  void _quote() =>
      widget.onChange((value) => value.text = _quoted(value.text.trim()));

  @override
  Widget build(BuildContext context) {
    final Value(:name, :text, :range) = widget.value;
    final word =
        !range &&
        _word.hasMatch(text) &&
        !widget.names.contains(text.trim().toLowerCase()) &&
        !const {'pi', 'phi'}.contains(text.trim().toLowerCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: ValueKey('formulasolver.value_text.${widget.index}'),
                controller: _text,
                autocorrect: false,
                style: monoStyle(context),
                onChanged: (text) =>
                    widget.onChange((value) => value.text = text),
                contextMenuBuilder: (context, state) => gcwTextContextMenu(
                  context,
                  state,
                  locale: widget.locale,
                  clipboard: widget.clipboard,
                  inputType: GcwInputType.text,
                ),
                decoration: InputDecoration(
                  labelText: name,
                  helperText: range ? _t('value_range') : null,
                  errorText: range && !_range.hasMatch(text)
                      ? _t('value_range')
                      : null,
                ),
              ),
            ),
            PopupMenuButton<VoidCallback>(
              key: ValueKey('formulasolver.value_menu.${widget.index}'),
              tooltip: _t('more'),
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                CheckedPopupMenuItem(
                  value: _toggleRange,
                  checked: range,
                  child: Text(_t('value_range')),
                ),
                if (!range && _letters.hasMatch(text) && !_isQuoted(text))
                  PopupMenuItem(value: _quote, child: Text(_t('value_quote'))),
                PopupMenuItem(
                  value: widget.onRename,
                  child: Text(_t('rename')),
                ),
                PopupMenuItem(
                  value: widget.onDelete,
                  child: Text(_t('delete')),
                ),
              ],
            ),
          ],
        ),
        if (word) ...[
          Text(
            _t('value_quote_help'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton(
            key: ValueKey('formulasolver.quote.${widget.index}'),
            onPressed: _quote,
            child: Text(_t('value_quote')),
          ),
        ],
      ],
    );
  }

  static bool _isQuoted(String text) {
    final plain = text.trim();
    return plain.length > 1 &&
        '\'"'.contains(plain[0]) &&
        plain.endsWith(plain[0]);
  }
}
