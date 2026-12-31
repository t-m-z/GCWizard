/// Buchstaben in Scrabble-Werte oder -Häufigkeiten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const scrabbleDefinition = ToolDefinition(
  id: 'scrabble',
  aliases: [ToolAlias('Scrabble_scrabble')],
  titleKey: 'tool.scrabble',
  descriptionKey: 'scrabble.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'input',
      'scrabble.input',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    scrabbleVersionField,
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
      when: ShowWhen('sums', {true}),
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
