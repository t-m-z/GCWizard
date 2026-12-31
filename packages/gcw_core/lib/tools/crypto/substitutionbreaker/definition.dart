/// Einfache Ersetzung ohne Schlüssel lösen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const substitutionBreakerDefinition = ToolDefinition(
  id: 'substitutionbreaker',
  aliases: [
    ToolAlias('SubstitutionBreaker_substitutionbreaker'),
    ToolAlias('substitution_breaker'),
    ToolAlias('substbreaker'),
    ToolAlias('substbreak'),
    ToolAlias('subst_breaker'),
    ToolAlias('subst_break'),
  ],
  titleKey: 'tool.substitutionbreaker',
  descriptionKey: 'substitutionbreaker.description',
  exampleKey: 'substitutionbreaker.example',
  category: 'crypto',
  opensTools: ['substitution'],
  runMode: RunMode.manual,
  body: FormBody([
    FieldSpec(
      'input',
      'substitutionbreaker.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'language',
      'substitutionbreaker.language',
      ChoiceFieldKind([
        Choice('de', 'substitutionbreaker.language_de'),
        Choice('en', 'substitutionbreaker.language_en'),
        Choice('fr', 'substitutionbreaker.language_fr'),
        Choice('es', 'substitutionbreaker.language_es'),
        Choice('nl', 'substitutionbreaker.language_nl'),
        Choice('pl', 'substitutionbreaker.language_pl'),
        Choice('el', 'substitutionbreaker.language_el'),
        Choice('ru', 'substitutionbreaker.language_ru'),
      ]),
      defaultValue: 'de',
    ),
  ]),
  keywords: ['substitutionbreaker.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Jens Guballa (guballa.de)',
      title: 'SubstitutionBreaker',
      sourceUrl: 'https://web.archive.org/web/20261017124009/https://gitlab.com/guballa/SubstitutionBreaker/-/tree/93dcc269efbfe6c62c3a93a6ce66077d6ff335fb',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20261017124257/https://gitlab.com/guballa/SubstitutionBreaker/-/blob/93dcc269efbfe6c62c3a93a6ce66077d6ff335fb/LICENSE',
    ),
  ],
);
