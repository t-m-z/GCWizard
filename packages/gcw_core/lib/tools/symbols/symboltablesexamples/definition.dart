/// Beispieltext in vielen Symboltabellen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import '../../../symbol_table_registry.g.dart';

const symbolTablesExamplesDefinition = ToolDefinition(
  id: 'symboltablesexamples',
  aliases: [ToolAlias('SymbolTableExamplesSelect_symboltablesexamples')],
  titleKey: 'tool.symboltablesexamples',
  descriptionKey: 'symboltablesexamples.description',
  category: 'symbols',
  // Steht in der Kategorie ganz oben, vor allen Tabellen.
  order: -20,
  opensTools: symbolTableIds,
  // Bilder zeigt nur die App.
  server: ServerExposure.omitted,
  body: CustomBody(CustomKind.full, [
    FieldSpec(
      'input',
      'symboltablesexamples.input',
      TextFieldKind(),
      defaultValue: 'ABC123',
    ),
    // Ordnernamen der gewählten Tabellen, durch Komma getrennt. Leer heißt alle.
    FieldSpec('tables', 'symboltablesexamples.tables', TextFieldKind()),
  ]),
  keywords: ['symboltablesexamples.keywords'],
);
