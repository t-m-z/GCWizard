/// Koordinaten mit Variablen und Formeln: das Tool.
library;

import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/formulas/formula_mask.dart';
import '../../../domain/measures/measures.dart';
import '../../../domain/variables/variable_text.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _maxCombinations = 5000;

final class CoordsVariablecoordinateTool
    extends CalcTool<CoordsVariablecoordinateModel> {
  const CoordsVariablecoordinateTool();

  @override
  ToolDefinition get definition => coordsVariablecoordinateDefinition;

  @override
  CoordsVariablecoordinateModel create(FieldValues values) => (
    coordinate: values.text('coordinate'),
    variables: values.text('variables'),
    padLeft: values.choice('padding') == 'left',
    bearing: values.text('bearing').trim(),
    distance: values.text('distance').trim(),
    unit: values.unit('unit'),
    reverse: values.flag('reverse'),
    ellipsoid: values.ellipsoid('ellipsoid'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsVariablecoordinateModel model,
    RunContext ctx,
  ) async {
    final Variables variables;
    switch (parseVariables(model.variables, 'variables')) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        variables = value;
    }
    if (countCombinations(variables) > BigInt.from(_maxCombinations)) {
      return const Err(
        AppException(
          'error_coords_variablecoordinate_many',
          fields: {'field': 'variables', 'max': _maxCombinations},
        ),
      );
    }
    final masks = [
      for (final text in [model.coordinate, model.bearing, model.distance])
        FormulaMask(text, variables.keys),
    ];
    final unit = unitOf(ctx, 'length', model.unit);
    final projected = model.bearing.isNotEmpty || model.distance.isNotEmpty;
    final formats = ctx.catalogs.coordinateFormats;
    final seen = <String>{};
    final points = <Coordinate>[], details = <String>[];
    for (final values in assignments(variables)) {
      if (seen.length % 50 == 0) await ctx.checkpoint();
      final texts = [for (final mask in masks) mask.fill(values)];
      // Eine Variable, die nirgends steht, ergibt nichts Neues.
      if (!seen.add(texts.join('\n'))) continue;
      var point = _read(texts[0], formats, model.padLeft, model.ellipsoid);
      if (point == null) continue;
      if (projected) {
        final bearing = _number(texts[1]), distance = _number(texts[2]);
        if (bearing == null || distance == null) continue;
        point = await _project(
          point,
          bearing,
          toBaseUnit(distance.abs(), unit),
          model.reverse,
          model.ellipsoid,
          ctx,
        );
        if (point == null) continue;
      }
      points.add(point);
      details.add(
        [for (final e in values.entries) '${e.key} = ${e.value}'].join(', '),
      );
    }
    if (points.isEmpty) {
      return Err(
        AppException(
          'error_coords_variablecoordinate_none',
          fields: {
            'field': 'coordinate',
            'text': seen.first.trim().replaceAll(RegExp(r'\s*\n\s*'), ' | '),
          },
        ),
      );
    }
    return Ok(
      pointsOutput(
        points,
        labelKey: 'coords_variablecoordinate.result',
        inputs: const [],
        lines: const [],
        details: variables.isEmpty
            ? null
            : (labelKey: 'coords_variablecoordinate.values', values: details),
      ),
    );
  }

  static Coordinate? _read(
    String text,
    List<CoordinateFormatInfo> formats,
    bool padLeft,
    Ellipsoid ellipsoid,
  ) {
    for (final format in formats) {
      // Zwei beliebige Zahlen wären sonst Gauß-Krüger-Werte.
      if (!format.mayRead(text) || format.isGuess(text)) continue;
      final options = format.options(null, ellipsoid);
      final point = format.parse(text.trim(), options, whole: true);
      if (point == null) continue;
      if (!padLeft || format.key != 'coords_dmm') return point;
      return format.parse(
        text.trim().replaceAllMapped(
          RegExp(r'([.,])(\d+)'),
          (match) => '${match[1]}${match[2]!.padLeft(3, '0')}',
        ),
        options,
        whole: true,
      );
    }
    return null;
  }

  /// Leer zählt als 0, dann genügt eins der beiden Felder.
  static double? _number(String text) {
    final plain = text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
    return plain.isEmpty ? 0 : double.tryParse(plain);
  }

  static Future<Coordinate?> _project(
    Coordinate point,
    double bearing,
    double meters,
    bool reverse,
    Ellipsoid ellipsoid,
    RunContext ctx,
  ) async => reverse
      ? reverseProjection(
          point,
          bearing,
          meters,
          ellipsoid,
          checkpoint: ctx.checkpoint,
        )
      : projection(point, bearing, meters, ellipsoid);
}

ToolEntry createEntry() => const ToolEntry(CoordsVariablecoordinateTool());
