/// Formelrechner: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const formulasolverDefinition = ToolDefinition(
  id: 'formulasolver',
  aliases: [ToolAlias('FormulaSolverFormulaGroups_formulasolver')],
  titleKey: 'tool.formulasolver',
  descriptionKey: 'formulasolver.description',
  category: 'misc',
  // Eine Gruppe als JSON. So heißt und sieht der Wert auch in den Links der
  // alten App aus, siehe `domain/formulas/formula_group.dart`.
  body: CustomBody(CustomKind.full, [
    FieldSpec('input', 'formulasolver.input', TextFieldKind(multiline: true)),
  ]),
  opensTools: ['coords_openmap', 'coords_variablecoordinate'],
  keywords: ['formulasolver.keywords'],
);
