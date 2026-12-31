/// Chef: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const chefDefinition = ToolDefinition(
  id: 'chef',
  aliases: [ToolAlias('Chef_chef')],
  titleKey: 'tool.chef',
  descriptionKey: 'chef.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'program_input',
      'chef.program_input',
      TextFieldKind(),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'language',
      'chef.language',
      ChoiceFieldKind([
        Choice('de', 'chef.language_de'),
        Choice('en', 'chef.language_en'),
      ]),
      defaultValue: 'de',
      mode: 'encode',
    ),
    FieldSpec(
      'side_dishes',
      'chef.side_dishes',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'encode',
    ),
    FieldSpec(
      'title',
      'chef.title',
      TextFieldKind(),
      defaultValue: '',
      mode: 'encode',
    ),
    FieldSpec(
      'comment',
      'chef.comment',
      TextFieldKind(),
      defaultValue: '',
      mode: 'encode',
    ),
    FieldSpec(
      'time',
      'chef.time',
      IntegerFieldKind(min: 0, max: 999),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec(
      'temperature',
      'chef.temperature',
      IntegerFieldKind(min: 0, max: 999),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), defaultValue: 1),
  ]),
  keywords: ['program.keywords', 'chef.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'David Morgan-Mar',
      title: 'Chef',
      sourceUrl: 'https://web.archive.org/web/20240722065211/https://www.dangermouse.net/esoteric/chef.html',
    ),
    ToolLicensePortedCode(
      author: 'Wesley Janssen, Joost Rijneveld and Mathijs Vos',
      title: 'Chef-Interpreter',
      sourceUrl: 'https://web.archive.org/web/20240722064914/https://github.com/joostrijneveld/Chef-Interpreter',
      licenseType: ToolLicenseType.cc0,
    ),
  ],
);
