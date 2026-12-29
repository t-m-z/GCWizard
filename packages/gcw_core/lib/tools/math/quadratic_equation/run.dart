/// Quadratische Gleichung: das Tool.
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

final class QuadraticEquationTool extends CalcTool<QuadraticEquationModel> {
  const QuadraticEquationTool();

  @override
  ToolDefinition get definition => quadraticEquationDefinition;

  @override
  QuadraticEquationModel create(FieldValues values) =>
      (a: values.decimal('a'), b: values.decimal('b'), c: values.decimal('c'));

  @override
  Result<ToolOutput> run(QuadraticEquationModel model, RunContext ctx) {
    final (:a, :b, :c) = model;
    if (a == 0 && b == 0) {
      return c == 0
          ? Ok(_hint('quadratic_equation.every_number'))
          : const Err(AppException('error_quadratic_equation_no_solution'));
    }
    if (a == 0) {
      return definedValue(-c / b).map(
        (x) => SectionsOutput([
          (labelKey: 'quadratic_equation.x', output: _number(x)),
          (
            labelKey: 'quadratic_equation.hint',
            output: _hint('quadratic_equation.linear'),
          ),
        ]),
      );
    }
    final square = b * b;
    final product = 4 * a * c;
    var discriminant = square - product;
    // 0,1x² + 0,6x + 0,9 hat genau eine Lösung; nur das Runden der Eingaben
    // lässt hier einen winzigen Rest übrig.
    if (discriminant.abs() <= 1e-15 * square) discriminant = 0;
    return definedValue(discriminant).map((_) {
      if (discriminant < 0) {
        final real = decimalText(-b / 2 / a, 8);
        final imaginary = decimalText((sqrt(-discriminant) / 2 / a).abs(), 8);
        return SectionsOutput([
          (
            labelKey: 'quadratic_equation.x1',
            output: TextOutput('$real + i * $imaginary'),
          ),
          (
            labelKey: 'quadratic_equation.x2',
            output: TextOutput('$real - i * $imaginary'),
          ),
          (
            labelKey: 'quadratic_equation.hint',
            output: _hint('quadratic_equation.complex'),
          ),
        ]);
      }
      final (x1, x2) = _realSolutions(a, b, c, sqrt(discriminant));
      return SectionsOutput([
        (labelKey: 'quadratic_equation.x1', output: _number(x1)),
        (labelKey: 'quadratic_equation.x2', output: _number(x2)),
      ]);
    });
  }

  /// Zieht nie fast gleiche Zahlen voneinander ab, sonst gingen bei großem [b]
  /// Stellen verloren. Die zweite Lösung folgt aus x₁ · x₂ = c / a.
  static (double, double) _realSolutions(
    double a,
    double b,
    double c,
    double root,
  ) {
    if (root == 0) return (-b / 2 / a, -b / 2 / a);
    if (b < 0) {
      final q = (-b + root) / 2;
      return (q / a, c / q);
    }
    final q = -(b + root) / 2;
    return (c / q, q / a);
  }

  static TextOutput _number(double value) => TextOutput(decimalText(value, 8));

  static TableOutput _hint(String key) => TableOutput(
    const ['quadratic_equation.hint'],
    [
      [key],
    ],
    translatedColumns: const {0},
  );
}

ToolEntry createEntry() => const ToolEntry(QuadraticEquationTool());
