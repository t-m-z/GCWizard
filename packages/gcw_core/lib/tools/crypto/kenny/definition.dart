/// Kennys Code: drei Zeichen je Buchstabe, gezählt zur Basis 3: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const kennyDefinition = ToolDefinition(
  id: 'kenny',
  aliases: [ToolAlias('Kenny_kenny')],
  titleKey: 'tool.kenny',
  descriptionKey: 'kenny.description',
  exampleKey: 'kenny.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'kenny.input', TextFieldKind(multiline: true)),
    FieldSpec('key1', 'kenny.key1', TextFieldKind(), defaultValue: 'm'),
    FieldSpec('key2', 'kenny.key2', TextFieldKind(), defaultValue: 'p'),
    FieldSpec('key3', 'kenny.key3', TextFieldKind(), defaultValue: 'f'),
    FieldSpec(
      'case_sensitive',
      'kenny.case_sensitive',
      FlagFieldKind(),
      defaultValue: true,
    ),
  ]),
  keywords: ['kenny.keywords'],
);
