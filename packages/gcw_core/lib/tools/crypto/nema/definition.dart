/// NEMA: Schweizer Verschlüsselungsmaschine: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const nemaDefinition = ToolDefinition(
  id: 'nema',
  aliases: [ToolAlias('NEMA_nema')],
  titleKey: 'tool.nema',
  descriptionKey: 'nema.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'nema.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'model',
      'nema.model',
      ChoiceFieldKind([
        Choice('exer', 'nema.model_exer'),
        Choice('oper', 'nema.model_oper'),
      ]),
      defaultValue: 'exer',
    ),
    FieldSpec(
      'wheels',
      'nema.wheels',
      TextFieldKind(),
      defaultValue: '16-A 19-B 20-C 21-D',
    ),
    FieldSpec(
      'start',
      'nema.start',
      TextFieldKind(),
      defaultValue: 'AAAAAAAAAA',
    ),
    FieldSpec(
      'to_digits',
      'nema.to_digits',
      TextFieldKind(),
      defaultValue: 'Y',
    ),
    FieldSpec(
      'to_letters',
      'nema.to_letters',
      TextFieldKind(),
      defaultValue: 'X',
    ),
    FieldSpec('space', 'nema.space', TextFieldKind(), defaultValue: 'XY'),
  ]),
  keywords: ['nema.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'NEMA (machine)',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=NEMA_(machine)&oldid=1239630258',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
