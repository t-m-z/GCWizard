/// Deadfish: vier Befehle, ein Wert: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const deadfishDefinition = ToolDefinition(
  id: 'deadfish',
  aliases: [ToolAlias('Deadfish_deadfish')],
  titleKey: 'tool.deadfish',
  descriptionKey: 'deadfish.description',
  exampleKey: 'deadfish.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'variant',
      'deadfish.variant',
      ChoiceFieldKind([
        Choice('idso', 'deadfish.variant_idso'),
        Choice('xkcd', 'deadfish.variant_xkcd'),
      ]),
      defaultValue: 'idso',
    ),
  ]),
  keywords: ['program.keywords', 'deadfish.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Jonathan Todd Skinner',
      title: 'the Deadfish Programming Language',
      sourceUrl: 'https://web.archive.org/web/20100425075447/http://www.jonathantoddskinner.com/projects/deadfish.html',
    ),
    ToolLicenseOnlineArticle(
      author: 'Esolang, the esoteric programming languages wiki',
      title: 'Deadfish',
      sourceUrl: 'https://web.archive.org/web/20261017124946/https://esolangs.org/w/index.php?title=Deadfish&oldid=133382',
    ),
    ToolLicensePortedCode(
      author: 'Jonathan Todd Skinner',
      title: 'the Deadfish Programming Language',
      sourceUrl: 'https://web.archive.org/web/20100425075447/http://www.jonathantoddskinner.com/projects/deadfish.html',
      licenseType: ToolLicenseType.freeToUse,
    ),
  ],
);
