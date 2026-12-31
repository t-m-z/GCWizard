/// Zamonische Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Die Bilder kommen aus der Symboltabelle `symboltables_zamonian`.
const zamonianNumbersDefinition = ToolDefinition(
  id: 'zamoniannumbers',
  aliases: [ToolAlias('ZamonianNumbers_zamoniannumbers')],
  titleKey: 'tool.zamoniannumbers',
  descriptionKey: 'zamoniannumbers.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: SymbolTableBody(
    tablePath: 'lib/tools/symbol_tables/zamonian/assets/zamonian.zip',
    fields: [
      FieldSpec(
        'number',
        'zamoniannumbers.numbers',
        TextFieldKind(multiline: true),
        mode: 'encode',
      ),
      FieldSpec(
        'octal',
        'zamoniannumbers.octal',
        TextFieldKind(multiline: true),
        mode: 'decode',
      ),
    ],
  ),
  keywords: ['zamoniannumbers.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'commons.wikimedia.org and contributors',
      title: 'File:Zamonische zahlen.svg',
      sourceUrl: 'https://commons.wikimedia.org/w/index.php?title=File:Zamonische_zahlen.svg&oldid=529684347',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
