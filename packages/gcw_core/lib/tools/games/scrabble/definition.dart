/// Buchstaben in Scrabble-Werte oder -Häufigkeiten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const scrabbleDefinition = ToolDefinition(
  id: 'scrabble',
  aliases: [ToolAlias('Scrabble_scrabble')],
  titleKey: 'tool.scrabble',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'input',
      'scrabble.input',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'version',
      'scrabble.version',
      ChoiceFieldKind([
        Choice('en', 'scrabble.version_en'),
        Choice('en_super', 'scrabble.version_en_super'),
        Choice('de', 'scrabble.version_de'),
        Choice('de_gender', 'scrabble.version_de_gender'),
        Choice('de_1955', 'scrabble.version_de_1955'),
        Choice('de_1955_1987', 'scrabble.version_de_1955_1987'),
        Choice('de_north_america', 'scrabble.version_de_north_america'),
        Choice('nl', 'scrabble.version_nl'),
        Choice('fr', 'scrabble.version_fr'),
        Choice('es', 'scrabble.version_es'),
        Choice('es_north_america', 'scrabble.version_es_north_america'),
        Choice('it', 'scrabble.version_it'),
        Choice('cs', 'scrabble.version_cs'),
        Choice('sk', 'scrabble.version_sk'),
        Choice('sk_until_2013', 'scrabble.version_sk_until_2013'),
        Choice('ga', 'scrabble.version_ga'),
        Choice('pl', 'scrabble.version_pl'),
        Choice('pl_until_2000', 'scrabble.version_pl_until_2000'),
        Choice('pt', 'scrabble.version_pt'),
        Choice('fi', 'scrabble.version_fi'),
        Choice('sv', 'scrabble.version_sv'),
        Choice('klingon', 'scrabble.version_klingon'),
      ]),
      defaultValue: 'en',
    ),
    FieldSpec(
      'show',
      'scrabble.mode',
      ChoiceFieldKind([
        Choice('values', 'scrabble.mode_values'),
        Choice('frequency', 'scrabble.mode_frequency'),
      ]),
      defaultValue: 'values',
    ),
    FieldSpec('sums', 'crosstotals.show', FlagFieldKind(), defaultValue: true),
    FieldSpec(
      'calculation',
      'scrabble.calculation',
      ChoiceFieldKind([
        Choice('text', 'scrabble.calculation_text'),
        Choice('groups', 'scrabble.calculation_groups'),
      ]),
      defaultValue: 'text',
    ),
    FieldSpec(
      'break_at_blank',
      'scrabble.break_at_blank',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['scrabble.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Scrabble letter distributions',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://en.wikipedia.org/w/index.php?title=Wikipedia:Text_of_the_Creative_Commons_Attribution-ShareAlike_4.0_International_License&oldid=1162946924',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Scrabble_letter_distributions&oldid=1231431837',
    ),
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Scrabble',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://web.archive.org/web/20240718115628/https://creativecommons.org/licenses/by-sa/4.0/deed.de',
      sourceUrl:
          'https://de.wikipedia.org/w/index.php?title=Scrabble&oldid=245686434',
    ),
  ],
);
