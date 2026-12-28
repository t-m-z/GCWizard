/// Eine Symboltabelle als Tool (TOOL-037, BODY-009/011).
///
/// Der Ordner `tools/symbol_tables/<key>/` enthält nur Daten. Der Generator
/// macht daraus mit [symbolTableDefinition] die Definition, und beim Öffnen
/// führt [SymbolTableTool] jede Tabelle auf dieselbe Weise aus.
library;

import 'fields.dart';
import 'output.dart';
import 'result.dart';
import 'run_contract.dart';
import 'symbols.dart';
import 'tool.dart';

/// Vorsatz der Tool-ID vor dem Ordnernamen.
const symbolTablePrefix = 'symboltables_';

/// Definition zu einem Tabellen-Ordner. [archive] ist der Dateiname des
/// Bild-ZIPs, [config] der Inhalt von `config.file`, [licenses] der von
/// `licenses.dart`.
ToolDefinition symbolTableDefinition(
  String key, {
  required String archive,
  Map<String, Object?> config = const {},
  List<ToolLicense> licenses = const [],
}) {
  final id = '$symbolTablePrefix$key';
  return ToolDefinition(
    id: id,
    // Unter diesem Namen speichert die alte App ihre Favoriten.
    aliases: [ToolAlias('SymbolTable_$id')],
    titleKey: '$id.title',
    category: 'symbolTables',
    server: ServerExposure.omitted,
    body: SymbolTableBody(
      tablePath: 'lib/tools/symbol_tables/$key/assets/$archive',
      config: config,
      fields: const [
        FieldSpec('input', 'symbols_text', TextFieldKind(multiline: true)),
      ],
    ),
    keywords: ['$id.keywords'],
    licenses: licenses,
  );
}

/// Ergebnis ist der Text, für den die Symbole stehen; er lässt sich kopieren
/// und steht im Verlauf. Die Symbole selbst zeichnet die App.
final class SymbolTableTool extends CalcTool<String> implements HasSymbolHooks {
  const SymbolTableTool(
    this.definition, [
    this.symbolHooks = const SymbolTableHooks(),
  ]);

  @override
  final ToolDefinition definition;

  @override
  final SymbolTableHooks symbolHooks;

  @override
  String create(FieldValues values) => values.text('input');

  @override
  Result<ToolOutput> run(String model, RunContext ctx) => Ok(TextOutput(model));
}
