/// Dialoge des Formelrechners.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_text_input.dart';
import 'group.dart';

export '../../../src/ui_kit/gcw_dialogs.dart';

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
          key: const ValueKey('dialog.done'),
          onPressed: _done,
          child: Text(tr(widget.locale, 'formulasolver.done')),
        ),
      ],
    );
  }
}
