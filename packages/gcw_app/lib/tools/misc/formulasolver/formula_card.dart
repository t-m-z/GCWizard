/// Eine Formel mit ihrem Ergebnis.
library;

import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import 'group.dart';

class FormulaCard extends StatelessWidget {
  const FormulaCard({
    super.key,
    required this.number,
    required this.formula,
    required this.result,
    required this.locale,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenVariable,
  });

  final int number;
  final Formula formula;

  /// Eintrag aus `CustomOutput.data`; `null`, bis die Formel gerechnet ist.
  final Map<String, Object?>? result;
  final String locale;
  final ValueChanged<String> onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<Map<String, Object?>> onOpenVariable;

  String _t(String name) => tr(locale, 'formulasolver.$name');

  List<Map<String, Object?>> get _results =>
      ((result?['results'] ?? const <Object?>[]) as List<Object?>).cast();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final good = [
      for (final item in _results)
        if (item['ok']! as bool) item['text']! as String,
    ];
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GcwMetrics.space12,
          GcwMetrics.space8,
          GcwMetrics.space4,
          GcwMetrics.space8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    key: ValueKey('formulasolver.edit.$number'),
                    onTap: onEdit,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: GcwMetrics.space4,
                      children: [
                        Text(
                          formula.name.isEmpty
                              ? '$number'
                              : '$number · ${formula.name}',
                          style: theme.textTheme.labelLarge,
                        ),
                        FormulaText(formula.text, result?['spans']),
                      ],
                    ),
                  ),
                  const SizedBox(height: GcwMetrics.space4),
                  ..._result(context),
                ],
              ),
            ),
            PopupMenuButton<VoidCallback>(
              key: ValueKey('formulasolver.menu.$number'),
              tooltip: _t('more'),
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                for (final (name, action) in [
                  ('edit', onEdit),
                  ('copy_formula', () => onCopy(formula.text)),
                  if (good.isNotEmpty)
                    ('copy_result', () => onCopy(good.join('\n'))),
                  if (result?['variable'] case final Map<String, Object?> v)
                    ('open_variable', () => onOpenVariable(v)),
                  ('delete', onDelete),
                ])
                  PopupMenuItem(value: action, child: Text(_t(name))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _result(BuildContext context) {
    final result = this.result;
    if (result == null) return const [];
    if (result['count'] == null) return [_problem(context, _t('many'))];
    final results = _results;
    if (results.length == 1) return [_single(context, results.single)];
    return [
      ExpansionTile(
        key: ValueKey('formulasolver.results.$number'),
        tilePadding: EdgeInsets.zero,
        title: Text(_t('result_count').replaceAll('{n}', '${results.length}')),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.only(bottom: GcwMetrics.space8),
        children: [
          for (final item in results)
            Padding(
              padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _single(context, item),
                  Text(
                    [
                      for (final MapEntry(:key, :value)
                          in (item['values']! as Map<String, Object?>).entries)
                        '$key = $value',
                    ].join(', '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    ];
  }

  Widget _single(BuildContext context, Map<String, Object?> item) {
    final text = item['text']! as String;
    if (!(item['ok']! as bool)) {
      return _problem(context, '${_t('not_computable')}: $text');
    }
    return Text(
      '= $text',
      style: monoStyle(context).copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _problem(BuildContext context, String text) {
    final color = Theme.of(context).colorScheme.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GcwMetrics.space4,
      children: [
        Icon(Icons.error_outline, size: 18, color: color),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

/// Farbige Formel (UI-408). Fehler sind auch unterstrichen, damit man sie nicht
/// nur an der Farbe erkennt.
class FormulaText extends StatelessWidget {
  const FormulaText(this.text, this.spans, {super.key});

  final String text;

  /// Paare aus Text und Art, siehe `formulaSpans` im Kern; `null` = einfarbig.
  final Object? spans;

  @override
  Widget build(BuildContext context) {
    final style = monoStyle(context);
    final spans = this.spans;
    if (spans is! List<Object?>) return Text(text, style: style);
    final scheme = Theme.of(context).colorScheme;
    TextStyle? styleOf(String kind) => switch (kind) {
      'number' => TextStyle(color: scheme.tertiary),
      'operator' || 'name' => TextStyle(color: scheme.secondary),
      'variable' => TextStyle(
        color: GcwTokens.of(context).formulaVariable,
        fontWeight: FontWeight.w600,
      ),
      'error' => TextStyle(
        color: scheme.error,
        decoration: TextDecoration.underline,
        decorationColor: scheme.error,
      ),
      _ => null,
    };
    return Text.rich(
      TextSpan(
        children: [
          for (final span in spans)
            if (span case [final String text, final String kind])
              TextSpan(text: text, style: styleOf(kind)),
        ],
      ),
      style: style,
    );
  }
}
