/// Hohoho!, Brainf**k für den Weihnachtsmann: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hohohoDefinition = ToolDefinition(
  id: 'hohoho',
  aliases: [ToolAlias('Hohoho_hohoho')],
  titleKey: 'tool.hohoho',
  descriptionKey: 'hohoho.description',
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
  keywords: ['program.keywords', 'hohoho.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'P. Reichl, S. Claus',
      title: '”Oh Tanenbaum, oh Tanenbaum...”: Technical Foundations of Xmas 4.0 Research',
      sourceUrl: 'https://web.archive.org/web/20240722074714/https://arxiv.org/pdf/1712.06259',
    ),
  ],
);
