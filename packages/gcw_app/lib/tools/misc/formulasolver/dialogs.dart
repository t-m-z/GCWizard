/// Dialoge des Formelrechners.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_formula_rewrites.dart';
import '../../../src/ui_kit/gcw_text_input.dart';
import 'group.dart';

export '../../../src/ui_kit/gcw_dialogs.dart';

/// Beim Weitergeben in Chats werden aus `"` oft typografische Zeichen.
String normalizeQuotes(String text) => text.replaceAll(RegExp('[„“”]'), '"');

/// Schreibt [formulas] um und zeigt vorher, was dabei herauskommt; `null` =
/// abgebrochen.
Future<List<String>?> askRewrites(
  BuildContext context, {
  required String locale,
  required List<String> formulas,
}) => showDialog<List<String>>(
  context: context,
  builder: (_) => _RewriteDialog(locale, formulas),
);

class _RewriteDialog extends StatefulWidget {
  const _RewriteDialog(this.locale, this.formulas);

  final String locale;
  final List<String> formulas;

  @override
  State<_RewriteDialog> createState() => _RewriteDialogState();
}

class _RewriteDialogState extends State<_RewriteDialog> {
  final _chosen = <FormulaRewrite>{};

  /// Die Reihenfolge ist die der Liste, nicht die des Antippens.
  String _apply(String text) => formulaRewrites
      .where(_chosen.contains)
      .fold(text, (text, rewrite) => rewrite.apply(text));

  @override
  Widget build(BuildContext context) {
    final formulas = [for (final text in widget.formulas) _apply(text)];
    return AlertDialog(
      scrollable: true,
      title: Text(tr(widget.locale, 'formulasolver.change_all')),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space12,
        children: [
          Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            children: [
              for (final rewrite in formulaRewrites)
                FilterChip(
                  key: ValueKey('rewrite.${rewrite.label}'),
                  label: Text(rewrite.label),
                  selected: _chosen.contains(rewrite),
                  onSelected: (on) => setState(
                    () => on ? _chosen.add(rewrite) : _chosen.remove(rewrite),
                  ),
                ),
            ],
          ),
          for (final (i, text) in formulas.indexed)
            Text('${i + 1} · $text', style: monoStyle(context)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr(widget.locale, 'cancel')),
        ),
        FilledButton(
          key: const ValueKey('dialog.done'),
          onPressed: _chosen.isEmpty
              ? null
              : () => Navigator.of(context).pop(formulas),
          child: Text(tr(widget.locale, 'formulasolver.change')),
        ),
      ],
    );
  }
}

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
          GcwFormulaRewrites(controller: _text, locale: widget.locale),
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
