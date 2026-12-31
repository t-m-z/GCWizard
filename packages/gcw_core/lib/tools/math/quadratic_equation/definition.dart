/// Quadratische Gleichung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const quadraticEquationDefinition = ToolDefinition(
  id: 'quadratic_equation',
  aliases: [ToolAlias('QuadraticEquation_quadratic_equation')],
  titleKey: 'tool.quadratic_equation',
  descriptionKey: 'quadratic_equation.description',
  category: 'math',
  body: FormBody([
    FieldSpec(
      'a',
      'quadratic_equation.a',
      DecimalFieldKind(),
      defaultValue: 1.0,
    ),
    FieldSpec(
      'b',
      'quadratic_equation.b',
      DecimalFieldKind(),
      defaultValue: 2.0,
    ),
    FieldSpec(
      'c',
      'quadratic_equation.c',
      DecimalFieldKind(),
      defaultValue: -35.0,
    ),
  ]),
  keywords: ['quadratic_equation.keywords'],
);
