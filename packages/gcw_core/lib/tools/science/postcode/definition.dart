/// Zielcode auf Briefen lesen und schreiben: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const postcodeDefinition = ToolDefinition(
  id: 'postcode',
  aliases: [ToolAlias('Postcode_postcode')],
  titleKey: 'tool.postcode',
  descriptionKey: 'postcode.description',
  category: 'science',
  codec: true,
  codecLabels: CodecLabels.read,
  body: FormBody([
    FieldSpec('code', 'postcode.code', TextFieldKind(), mode: 'decode'),
    FieldSpec(
      'length',
      'postcode.length',
      ChoiceFieldKind([
        Choice('l80', 'postcode.length_l80'),
        Choice('l69', 'postcode.length_l69'),
        Choice('l36', 'postcode.length_l36'),
        Choice('l30', 'postcode.length_l30'),
      ]),
      defaultValue: 'l80',
      mode: 'encode',
    ),
    FieldSpec('postal', 'postcode.postal', TextFieldKind(), mode: 'encode'),
    FieldSpec(
      'street',
      'postcode.street',
      IntegerFieldKind(min: 0, max: 999),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec(
      'house',
      'postcode.house',
      IntegerFieldKind(min: 0, max: 999),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec(
      'fee',
      'postcode.fee',
      IntegerFieldKind(min: 0, max: 99),
      defaultValue: 0,
      mode: 'encode',
    ),
  ]),
  keywords: ['postcode.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Zielcode',
      sourceUrl:
          'https://de.wikipedia.org/w/index.php?title=Zielcode&oldid=246247471',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
