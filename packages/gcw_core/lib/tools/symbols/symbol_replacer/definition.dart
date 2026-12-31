/// Symbole in einem Bild durch Text ersetzen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import '../../../symbol_table_registry.g.dart';

const symbolReplacerDefinition = ToolDefinition(
  id: 'symbol_replacer',
  aliases: [ToolAlias('SymbolReplacer_symbol_replacer')],
  titleKey: 'tool.symbol_replacer',
  descriptionKey: 'symbol_replacer.description',
  category: 'symbols',
  // Gleich nach „Suche mit Beispieltext“, wie im Handbuch festgelegt.
  order: -10,
  opensTools: symbolTableIds,
  body: CustomBody(CustomKind.full, [
    FieldSpec(
      'file',
      'symbol_replacer.file',
      FileFieldKind(
        extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tif', 'tiff', 'webp'],
        mimeTypes: [
          'image/jpeg',
          'image/png',
          'image/gif',
          'image/bmp',
          'image/tiff',
          'image/webp',
        ],
        maxBytes: 26214400,
      ),
    ),
    FieldSpec(
      'source',
      'symbol_replacer.source',
      ChoiceFieldKind([
        Choice('search', 'symbol_replacer.source_search'),
        Choice('table', 'symbol_replacer.source_table'),
        Choice('hand', 'symbol_replacer.source_hand'),
        Choice('de', 'symbol_replacer.source_de'),
        Choice('en', 'symbol_replacer.source_en'),
        Choice('fr', 'symbol_replacer.source_fr'),
        Choice('es', 'symbol_replacer.source_es'),
        Choice('nl', 'symbol_replacer.source_nl'),
        Choice('pl', 'symbol_replacer.source_pl'),
        Choice('el', 'symbol_replacer.source_el'),
        Choice('ru', 'symbol_replacer.source_ru'),
      ]),
      defaultValue: 'search',
    ),
    FieldSpec(
      'table',
      'symbol_replacer.table',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'black',
      'symbol_replacer.black',
      IntegerFieldKind(min: 1, max: 99),
      defaultValue: 50,
    ),
    FieldSpec(
      'gap',
      'symbol_replacer.gap',
      IntegerFieldKind(min: 0, max: 300),
      defaultValue: 0,
    ),
    FieldSpec(
      'same',
      'symbol_replacer.same',
      IntegerFieldKind(min: 50, max: 100),
      defaultValue: 90,
    ),
    FieldSpec(
      'match',
      'symbol_replacer.match',
      IntegerFieldKind(min: 0, max: 100),
      defaultValue: 80,
    ),
    FieldSpec(
      'letters',
      'symbol_replacer.letters',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['symbol_replacer.keywords'],
);
