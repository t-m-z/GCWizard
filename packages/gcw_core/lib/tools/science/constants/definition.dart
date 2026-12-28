/// Konstanten: Metadaten (EXT-039). Die Auswahl entsteht aus allen Beiträgen
/// zum Erweiterungspunkt; darum `final` statt `const` (siehe Einheiten-Umrechner).
library;

import '../../../constant_registry.g.dart';
import '../../../src/fields.dart';
import '../../../src/tool.dart';

final constantsDefinition = ToolDefinition(
  id: 'constants',
  titleKey: 'tool.constants',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'constant',
      'constants.constant',
      ChoiceFieldKind([
        for (final constant in constants)
          Choice(constant.key, constant.labelKey),
      ]),
      defaultValue: 'pi',
    ),
  ]),
  keywords: ['constants.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.science'],
  order: 20,
);
