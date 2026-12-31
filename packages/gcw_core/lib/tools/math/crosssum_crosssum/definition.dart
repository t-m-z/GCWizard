/// Quersumme einer ganzen Zahl, auch iteriert und alternierend: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const crossSumDefinition = ToolDefinition(
  id: 'crosssum_crosssum',
  aliases: [ToolAlias('CrossSum_crosssum_crosssum')],
  titleKey: 'tool.crosssum_crosssum',
  descriptionKey: 'crosssum_crosssum.description',
  exampleKey: 'crosssum_crosssum.example',
  category: 'math',
  groups: ['group.cross_sums'],
  body: FormBody([
    FieldSpec(
      'number',
      'crosssum_crosssum.number',
      // Größere Zahlen sind im Browser nicht mehr genau.
      IntegerFieldKind(min: -9007199254740991, max: 9007199254740991),
      defaultValue: 1,
    ),
  ]),
  keywords: ['crosssum_crosssum.keywords'],
);
