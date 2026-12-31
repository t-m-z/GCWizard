/// Einheiten-Umrechner: Metadaten (EXT-038, UI-Kit `GcwUnitInput`).
///
/// Die Kategorien kommen aus dem Erweiterungspunkt (`unitCategories`), nicht
/// aus einer Liste hier. Darum ist die Definition `final` statt `const`: Die
/// Auswahl wird beim ersten Zugriff aus den gesammelten Beiträgen gebaut.
/// Das sind weiterhin **reine Daten** (Faktoren, Texte) – keine Logik.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import '../../../unit_registry.g.dart';

final unitConverterDefinition = ToolDefinition(
  id: 'unit_converter',
  aliases: const [
    ToolAlias('unitconverter'),
    ToolAlias('UnitConverter_unitconverter'),
  ],
  titleKey: 'tool.unit_converter',
  descriptionKey: 'unit_converter.description',
  exampleKey: 'unit_converter.example',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'category',
      'unit_converter.category',
      ChoiceFieldKind([
        for (final category in unitCategories)
          Choice(category.key, category.labelKey),
      ]),
      defaultValue: 'length',
    ),
    const FieldSpec(
      'value',
      'unit_converter.value',
      DecimalFieldKind(),
      defaultValue: 1.0,
    ),
    // `categoryField`: Die erlaubten Einheiten hängen vom Feld `category` ab.
    const FieldSpec(
      'from',
      'unit_converter.from',
      UnitFieldKind(categoryField: 'category'),
      defaultValue: 'kilometer',
      swapWith: 'to',
    ),
    const FieldSpec(
      'to',
      'unit_converter.to',
      UnitFieldKind(categoryField: 'category'),
      defaultValue: 'mile',
    ),
  ]),
  keywords: ['unit_converter.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.science'],
  order: 10,
);
