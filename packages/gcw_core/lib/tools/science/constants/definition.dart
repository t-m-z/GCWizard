/// Konstanten: Metadaten (EXT-039). Die Auswahl entsteht aus allen Beiträgen
/// zum Erweiterungspunkt; darum `final` statt `const` (siehe Einheiten-Umrechner).
library;

import '../../../constant_registry.g.dart';
import '../../../src/fields.dart';
import '../../../src/tool.dart';

final constantsDefinition = ToolDefinition(
  id: 'constants',
  aliases: const [
    ToolAlias('mathematical_constants', {'constant': 'pi'}),
    ToolAlias('MathematicalConstants_mathematical_constants', {
      'constant': 'pi',
    }),
    ToolAlias('physical_constants', {'constant': 'speed_of_light'}),
    ToolAlias('PhysicalConstants_physical_constants', {
      'constant': 'speed_of_light',
    }),
  ],
  titleKey: 'tool.constants',
  descriptionKey: 'constants.description',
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
  licenses: const [
    ToolLicenseOnlineArticle(
      author: 'National Institute of Standards and Technology (NIST)',
      title: 'Fundamental Physical Constants (CODATA 2018)',
      sourceUrl: 'https://physics.nist.gov/cuu/Constants/index.html',
      licenseType: ToolLicenseType.publicDomain,
    ),
  ],
);
