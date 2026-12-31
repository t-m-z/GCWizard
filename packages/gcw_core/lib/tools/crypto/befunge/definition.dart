/// Befunge-93: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const befungeDefinition = ToolDefinition(
  id: 'befunge',
  aliases: [ToolAlias('Befunge_befunge')],
  titleKey: 'tool.befunge',
  descriptionKey: 'befunge.description',
  exampleKey: 'befunge.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'program_input',
      'program.program_input',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'seed',
      'seed.label',
      SeedFieldKind(),
      defaultValue: 1,
      mode: 'decode',
    ),
    FieldSpec(
      'steps',
      'program.show_steps',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'decode',
    ),
  ]),
  keywords: ['program.keywords', 'befunge.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Befunge',
      sourceUrl:
          'https://en.wikipedia.org/w/index.php?title=Befunge&oldid=1187697788',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicensePortedCode(
      author: 'catseye',
      title: 'Befunge-93',
      sourceUrl: 'https://web.archive.org/web/20240722072403/https://github.com/catseye/Befunge-93',
      licenseType: ToolLicenseType.bsd,
    ),
  ],
);
