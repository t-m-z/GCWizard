/// Dialoge des Formelrechners.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_text_input.dart';
import 'group.dart';

typedef TextChange = String Function(String text);

/// Übliche Umschreibungen, mit denen Formeln aus Listings rechenbar werden.
final Map<String, TextChange> replacements = {
  '( ) → [ ]': (text) => _outer(text, '(', ')'),
  '{ } → [ ]': (text) => _outer(text, '{', '}'),
  'x → *': (text) => text.replaceAll(RegExp('[xX]'), '*'),
};

/// Macht die äußeren Klammern eckig. Eckige zählen mit, damit in ihnen nichts
/// ersetzt wird.
String _outer(String text, String open, String close) {
  final result = StringBuffer();
  var depth = 0;
  for (final character in text.split('')) {
    if (character == open || character == '[') {
      result.write(depth++ == 0 ? '[' : character);
    } else if ((character == close || character == ']') && depth > 0) {
      result.write(--depth == 0 ? ']' : character);
    } else {
      result.write(character);
    }
  }
  return result.toString();
}

/// Beim Weitergeben in Chats werden aus `"` oft typografische Zeichen.
String normalizeQuotes(String text) => text.replaceAll(RegExp('[„“”]'), '"');

Future<bool> confirm(
  BuildContext context, {
  required String locale,
  required String text,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(tr(locale, 'cancel')),
          ),
          FilledButton(
            key: const ValueKey('formulasolver.confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Fragt nach einem Text; `null` = abgebrochen. [check] liefert eine
/// Fehlermeldung, solange der Text nicht passt.
Future<String?> askText(
  BuildContext context, {
  required String locale,
  required String title,
  required String label,
  required String action,
  String initial = '',
  String? help,
  bool multiline = false,
  String? Function(String text)? check,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    locale: locale,
    title: title,
    label: label,
    action: action,
    initial: initial,
    help: help,
    multiline: multiline,
    check: check,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.locale,
    required this.title,
    required this.label,
    required this.action,
    required this.initial,
    required this.help,
    required this.multiline,
    required this.check,
  });

  final String locale, title, label, action, initial;
  final String? help;
  final bool multiline;
  final String? Function(String text)? check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final text = _text.text.trim();
    final error = widget.check?.call(text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const ValueKey('formulasolver.text'),
      controller: _text,
      autofocus: true,
      autocorrect: false,
      minLines: widget.multiline ? 3 : 1,
      maxLines: widget.multiline ? 8 : 1,
      onSubmitted: widget.multiline ? null : (_) => _done(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.help,
        helperMaxLines: 3,
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(widget.locale, 'cancel')),
      ),
      FilledButton(
        key: const ValueKey('formulasolver.done'),
        onPressed: _done,
        child: Text(widget.action),
      ),
    ],
  );
}

/// Wählt eine der [replacements].
Future<TextChange?> askReplacement(
  BuildContext context, {
  required String locale,
}) => showDialog<TextChange>(
  context: context,
  builder: (dialog) => SimpleDialog(
    title: Text(tr(locale, 'formulasolver.change_all')),
    children: [
      for (final MapEntry(:key, :value) in replacements.entries)
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialog).pop(value),
          child: Text(key),
        ),
    ],
  ),
);

/// Neue Formel oder Änderung an [formula]; `null` = abgebrochen.
Future<Formula?> editFormula(
  BuildContext context, {
  required String locale,
  required ClipboardService clipboard,
  Formula? formula,
}) => showDialog<Formula>(
  context: context,
  builder: (_) => _FormulaDialog(locale, clipboard, formula),
);

class _FormulaDialog extends StatefulWidget {
  const _FormulaDialog(this.locale, this.clipboard, this.formula);

  final String locale;
  final ClipboardService clipboard;
  final Formula? formula;

  @override
  State<_FormulaDialog> createState() => _FormulaDialogState();
}

class _FormulaDialogState extends State<_FormulaDialog> {
  late final _text = TextEditingController(text: widget.formula?.text);
  late final _name = TextEditingController(text: widget.formula?.name);
  late bool _pad = widget.formula?.padMinutes ?? true;

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final text = _text.text.trim();
    Navigator.of(context).pop(
      text.isEmpty
          ? null
          : Formula(text, name: _name.text.trim(), padMinutes: _pad),
    );
  }

  @override
  Widget build(BuildContext context) {
    String text(String name) => tr(widget.locale, 'formulasolver.$name');
    return AlertDialog(
      scrollable: true,
      title: Text(
        text(widget.formula == null ? 'formula_add' : 'formula_edit'),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space12,
        children: [
          GcwTextInput(
            key: const ValueKey('formulasolver.formula'),
            controller: _text,
            label: text('formula'),
            locale: widget.locale,
            clipboard: widget.clipboard,
            monospace: true,
            helperText: text('formula_help'),
          ),
          Text(
            text('formula_hint'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            children: [
              for (final MapEntry(:key, :value) in replacements.entries)
                ActionChip(
                  label: Text(key),
                  tooltip: text('change'),
                  onPressed: () => _text.text = value(_text.text),
                ),
            ],
          ),
          GcwTextInput(
            key: const ValueKey('formulasolver.formula_name'),
            controller: _name,
            label: text('formula_name'),
            locale: widget.locale,
            clipboard: widget.clipboard,
            singleLine: true,
          ),
          SwitchListTile(
            key: const ValueKey('formulasolver.pad'),
            contentPadding: EdgeInsets.zero,
            title: Text(text('pad')),
            value: _pad,
            onChanged: (value) => setState(() => _pad = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr(widget.locale, 'cancel')),
        ),
        FilledButton(
          key: const ValueKey('formulasolver.done'),
          onPressed: _done,
          child: Text(tr(widget.locale, 'formulasolver.done')),
        ),
      ],
    );
  }
}
