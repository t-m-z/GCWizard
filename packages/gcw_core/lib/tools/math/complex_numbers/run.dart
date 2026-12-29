/// Komplexe Zahlen: das Tool.
library;

import 'dart:math';

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ComplexNumbersTool extends CalcTool<ComplexNumbersModel> {
  const ComplexNumbersTool();

  @override
  ToolDefinition get definition => complexNumbersDefinition;

  @override
  ComplexNumbersModel create(FieldValues values) => (
    toPolar: values.choice('direction') == 'polar',
    real: values.decimal('real'),
    imaginary: values.decimal('imaginary'),
    radius: values.decimal('radius'),
    angle: values.decimal('angle'),
  );

  @override
  Result<ToolOutput> run(ComplexNumbersModel model, RunContext ctx) {
    if (model.toPolar) {
      final (:radius, :angle) = toPolar(model.real, model.imaginary);
      return _output('radius', radius, 'angle', angle);
    }
    final angle = model.angle * pi / 180;
    return _output(
      'real',
      model.radius * cos(angle),
      'imaginary',
      model.radius * sin(angle),
    );
  }

  /// Betrag und Winkel in Grad von 0 bis unter 360.
  static ({double radius, double angle}) toPolar(
    double real,
    double imaginary,
  ) {
    final angle = atan2(imaginary, real) * 180 / pi;
    return (
      radius: sqrt(real * real + imaginary * imaginary),
      angle: angle < 0 ? angle + 360 : angle,
    );
  }

  static Result<ToolOutput> _output(
    String first,
    double a,
    String second,
    double b,
  ) => definedValue(a).flatMap(
    (a) => definedValue(b).map(
      (b) => SectionsOutput([
        (
          labelKey: 'complex_numbers.$first',
          output: TextOutput(decimalText(a, 8)),
        ),
        (
          labelKey: 'complex_numbers.$second',
          output: TextOutput(decimalText(b, 8)),
        ),
      ]),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(ComplexNumbersTool());
