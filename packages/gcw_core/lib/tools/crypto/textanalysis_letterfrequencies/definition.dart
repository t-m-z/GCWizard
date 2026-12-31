/// Buchstabenhäufigkeit eines Textes und einer Sprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const textAnalysisLetterFrequenciesDefinition = ToolDefinition(
  id: 'textanalysis_letterfrequencies',
  aliases: [
    ToolAlias('TextAnalysisLetterFrequencies_textanalysis_letterfrequencies'),
  ],
  titleKey: 'tool.textanalysis_letterfrequencies',
  descriptionKey: 'textanalysis_letterfrequencies.description',
  category: 'crypto',
  opensTools: ['substitution'],
  body: FormBody([
    FieldSpec(
      'input',
      'textanalysis_letterfrequencies.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'language',
      'textanalysis_letterfrequencies.language',
      ChoiceFieldKind([
        Choice('en', 'textanalysis_letterfrequencies.language_en'),
        Choice('fr', 'textanalysis_letterfrequencies.language_fr'),
        Choice('de', 'textanalysis_letterfrequencies.language_de'),
        Choice('es', 'textanalysis_letterfrequencies.language_es'),
        Choice('pt', 'textanalysis_letterfrequencies.language_pt'),
        Choice('it', 'textanalysis_letterfrequencies.language_it'),
        Choice('tr', 'textanalysis_letterfrequencies.language_tr'),
        Choice('sv', 'textanalysis_letterfrequencies.language_sv'),
        Choice('pl', 'textanalysis_letterfrequencies.language_pl'),
        Choice('nl', 'textanalysis_letterfrequencies.language_nl'),
        Choice('da', 'textanalysis_letterfrequencies.language_da'),
        Choice('is', 'textanalysis_letterfrequencies.language_is'),
        Choice('fi', 'textanalysis_letterfrequencies.language_fi'),
        Choice('cs', 'textanalysis_letterfrequencies.language_cs'),
        Choice('hu', 'textanalysis_letterfrequencies.language_hu'),
        Choice('cy', 'textanalysis_letterfrequencies.language_cy'),
      ]),
      defaultValue: 'en',
    ),
    FieldSpec(
      'sort',
      'textanalysis_letterfrequencies.sort',
      ChoiceFieldKind([
        Choice(
          'independent',
          'textanalysis_letterfrequencies.sort_independent',
        ),
        Choice('count', 'textanalysis_letterfrequencies.sort_count'),
        Choice('alphabet', 'textanalysis_letterfrequencies.sort_alphabet'),
      ]),
      defaultValue: 'independent',
    ),
  ]),
  keywords: ['textanalysis_letterfrequencies.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Letter frequency',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Letter_frequency&oldid=1295211904',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
