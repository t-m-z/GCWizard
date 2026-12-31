/// COW, die Programmiersprache für Kühe: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const cowDefinition = ToolDefinition(
  id: 'cow',
  aliases: [ToolAlias('Cow_cow')],
  titleKey: 'tool.cow',
  descriptionKey: 'cow.description',
  exampleKey: 'cow.example',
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
  ]),
  keywords: ['program.keywords', 'cow.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Sean "BigZaphod" Heber',
      title: 'Cow',
      sourceUrl: 'https://web.archive.org/web/20240722070525/https://bigzaphod.github.io/COW/',
    ),
    ToolLicensePortedCode(
      author: 'Mark AtomK F.',
      title: 'C-Cow-Interpreter',
      sourceUrl: 'https://web.archive.org/web/20240722070830/https://github.com/Atomk/C-COW-Interpreter/blob/master/cow-interpreter.c',
      licenseType: ToolLicenseType.mit,
    ),
    ToolLicensePortedCode(
      author: 'Frank Buß',
      title: 'Cow',
      sourceUrl: 'https://web.archive.org/web/20240722071149/https://frank-buss.de/cow.html',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'E-Mail',
        year: 2021,
        month: 7,
        day: 22,
      ),
    ),
  ],
);
