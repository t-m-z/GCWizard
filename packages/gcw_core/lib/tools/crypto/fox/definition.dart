/// Fox-Code: Metadaten (TOOL-002). Zeile und Spalte in einem Gitter aus drei mal neun Feldern.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const foxDefinition = ToolDefinition(
  id: 'fox',
  aliases: [ToolAlias('Fox_fox')],
  titleKey: 'tool.fox',
  descriptionKey: 'fox.description',
  exampleKey: 'fox.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'fox.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['fox.keywords'],
  licenses: [
    ToolLicenseOfflineBook(
      author: 'Markus Gründel',
      title: 'Geocaching I: Alles rund um die moderne Schatzsuche (Basiswissen für draußen, Band 203)',
      publisher: 'Stein, Conrad',
      isbn: '978-3866867444',
      year: 2021,
      customComment: '8. Edition',
    ),
    ToolLicenseOfflineBook(
      author: 'Ray Nolan',
      title: 'Das Nostradamus Testament',
      publisher: 'Langen Müller',
      isbn: '3-7844-2532-1',
      year: 1996,
      customComment: 'Page 200',
    ),
  ],
);
