/// Whitespace: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const whitespaceLanguageDefinition = ToolDefinition(
  id: 'whitespace_language',
  aliases: [ToolAlias('WhitespaceLanguage_whitespace_language')],
  titleKey: 'tool.whitespace_language',
  descriptionKey: 'whitespace_language.description',
  exampleKey: 'whitespace_language.example',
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
  keywords: ['program.keywords', 'whitespace_language.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Whitespace (programming language)',
      licenseType: ToolLicenseType.ccBySa4,
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Whitespace_(programming_language)&oldid=1212567115',
    ),
    ToolLicenseCodeLibrary(
      author: 'Adam "adapap" Papenhausen',
      title: 'whitespace-interpreter',
      sourceUrl: 'https://web.archive.org/web/20240722195953/https://github.com/adapap/whitespace-interpreter/blob/master/whitespace_interpreter.py#L1',
      licenseType: ToolLicenseType.mit,
    ),
    ToolLicenseCodeLibrary(
      author: 'naoki "naokikp" kageyama',
      title: 'Whitespace Interpreter',
      sourceUrl: 'https://web.archive.org/web/20240722200540/https://github.com/naokikp/naokikp.github.io',
      licenseType: ToolLicenseType.githubDefault,
    ),
  ],
);
