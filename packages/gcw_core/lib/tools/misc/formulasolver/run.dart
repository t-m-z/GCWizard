/// Formelrechner: das Tool.
library;

import 'dart:convert';

import '../../../domain/formulas/formula_group.dart';
import '../../../domain/formulas/formula_mask.dart';
import '../../../domain/formulas/formula_solver.dart';
import '../../../domain/variables/variable_text.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Ergebnisse je Formel, wie in der alten App.
const _maxResults = 100;

/// Nur die üblichen Schreibweisen: Bei den übrigen wäre fast jedes Ergebnis
/// auch eine Koordinate.
const _formats = {'coords_dec', 'coords_dmm', 'coords_dms'};

final class FormulasolverTool extends CalcTool<FormulasolverModel> {
  const FormulasolverTool();

  @override
  ToolDefinition get definition => formulasolverDefinition;

  @override
  FormulasolverModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Future<Result<ToolOutput>> run(
    FormulasolverModel model,
    RunContext ctx,
  ) async {
    final group = _read(model.input);
    if (group == null) {
      return const Err(
        AppException('error_formulasolver_input', fields: {'field': 'input'}),
      );
    }
    final solver = FormulaSolver(group);
    final formats = [
      for (final format in ctx.catalogs.coordinateFormats)
        if (_formats.contains(format.key)) format,
    ];
    final data = <Map<String, Object?>>[];
    final copy = <String>[], display = <String>[];
    final points = <MapPoint>[];
    final references = <String>{};
    for (final (i, formula) in group.formulas.indexed) {
      final ranges = solver.ranges[i];
      final count = countCombinations(ranges);
      final results = <String, Map<String, Object?>>{};
      final label = [
        if (group.formulas.length > 1) '${i + 1}',
        if (formula.name.trim().isNotEmpty) formula.name.trim(),
      ].join(' ');
      void show(String text) =>
          display.add(label.isEmpty ? text : '$label: $text');
      if (count > BigInt.from(_maxResults)) {
        show('?');
      } else {
        for (final values in assignments(ranges)) {
          await ctx.checkpoint();
          final result = solver.solve(i, values);
          final found = result.ok ? _coordinate(result.text, formats) : null;
          final text = found != null && found.minutes && formula.padMinutes
              ? _padded(result.text)
              : result.text;
          if (results.containsKey(text)) continue;
          results[text] = {'text': text, 'ok': result.ok, 'values': values};
          if (!result.ok) {
            show('?');
            continue;
          }
          copy.add(text.replaceAll('\n', ' '));
          show(
            values.isEmpty || count == BigInt.one
                ? copy.last
                : '${copy.last} (${_assignment(values)})',
          );
          if (found != null) {
            points.add(
              MapPoint(
                _coordinate(text, formats)?.point ?? found.point,
                'formulasolver.formula',
                role: MapPointRole.result,
                number: i + 1,
              ),
            );
          }
        }
      }
      data.add({
        'name': formula.name,
        'formula': formula.text,
        'spans': [
          for (final (:text, :kind) in formulaSpans(
            formula.text,
            solver.names,
            references: references,
          ))
            [text, kind.name],
        ],
        'count': count > BigInt.from(_maxResults) ? null : results.length,
        'results': results.values.toList(),
        'variable': ranges.isEmpty ? null : _variable(solver, i),
      });
      references.add('${i + 1}');
      if (formula.name.trim().isNotEmpty) {
        references.add(referenceKey(formula.name));
      }
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'formulasolver.results',
          output: CustomOutput(
            kind: 'formulas',
            data: {'formulas': data},
            copy: copy.isEmpty ? null : copy.join('\n'),
            display: display.join('\n'),
          ),
        ),
        if (points.isNotEmpty)
          (labelKey: 'result.map', output: MapOutput(MapScene(points: points))),
      ]),
    );
  }

  static FormulaGroup? _read(String input) {
    try {
      return readFormulaGroup(jsonDecode(input));
    } on FormatException {
      return null;
    }
  }

  static String _assignment(Map<String, int> values) =>
      [for (final e in values.entries) '${e.key} = ${e.value}'].join(', ');

  /// Werte für das Tool `coords_variablecoordinate`: Es kann mehr Bereiche
  /// durchprobieren und Koordinaten projizieren.
  static Map<String, Object?>? _variable(FormulaSolver solver, int index) {
    final text = solver.withoutFixedValues(index);
    if (text == null) return null;
    return {
      'coordinate': text.replaceAll('\n', ' '),
      'variables': [
        for (final MapEntry(:key, :value) in solver.ranges[index].entries)
          '$key = ${_ranges(value)}',
      ].join('\n'),
    };
  }

  /// `1, 2, 3, 7` als `1-3, 7`.
  static String _ranges(List<int> values) {
    final parts = <String>[];
    for (var i = 0; i < values.length; i++) {
      final start = values[i];
      while (i + 1 < values.length && values[i + 1] == values[i] + 1) {
        i++;
      }
      parts.add(start == values[i] ? '$start' : '$start-${values[i]}');
    }
    return parts.join(', ');
  }

  static ({Coordinate point, bool minutes})? _coordinate(
    String text,
    List<CoordinateFormatInfo> formats,
  ) {
    for (final format in formats) {
      if (!format.mayRead(text)) continue;
      final point = format.parse(text.trim(), format.options(), whole: true);
      if (point != null) {
        return (point: point, minutes: format.key == 'coords_dmm');
      }
    }
    return null;
  }

  /// Aus `52° 12.42` wird `52° 12.042`.
  static String _padded(String text) => text.replaceAllMapped(
    RegExp(r'([.,])(\d{1,2})(?!\d)'),
    (match) => '${match[1]}${match[2]!.padLeft(3, '0')}',
  );
}

ToolEntry createEntry() => const ToolEntry(FormulasolverTool());
