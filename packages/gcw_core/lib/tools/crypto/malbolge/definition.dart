/// Malbolge, die schwerste Programmiersprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const malbolgeDefinition = ToolDefinition(
  id: 'malbolge',
  aliases: [ToolAlias('Malbolge_malbolge')],
  titleKey: 'tool.malbolge',
  descriptionKey: 'malbolge.description',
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
      'strict',
      'malbolge.strict',
      FlagFieldKind(),
      defaultValue: false,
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
  keywords: ['program.keywords', 'malbolge.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Malbolge',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Malbolge&oldid=1230857335',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'Ben Olmstead',
      title: 'Malbolge',
      sourceUrl: 'https://web.archive.org/web/20240722081619/http://www.lscheffer.com/malbolge_spec.html',
    ),
    ToolLicensePortedCode(
      author: 'Ben Olmstead',
      title: 'Interpreter for Malbolge',
      sourceUrl: 'https://web.archive.org/web/20240722081935/http://www.lscheffer.com/malbolge_interp.html',
      licenseType: ToolLicenseType.freeToUse,
    ),
    ToolLicensePortedCode(
      author: 'Matthias Ernst',
      title: 'Generator for text printing Malbolge programs',
      customComment: 'stringout.c, attached to e-Mail',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'E-Mail',
        year: 2021,
        month: 1,
        day: 12,
      ),
    ),
  ],
);
