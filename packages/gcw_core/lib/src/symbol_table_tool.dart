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

/// Feld „Anordnung wie im Original“ (TL-53).
const specialEncryptionKey = 'special_encryption';

/// Vorsatz der Tool-ID vor dem Ordnernamen.
const symbolTablePrefix = 'symboltables_';

/// Definition zu einem Tabellen-Ordner. [archive] ist der Dateiname des
/// Bild-ZIPs, [config] der Inhalt von `config.file`, [licenses] der von
/// `licenses.dart`; [described] und [hasExample] sagen, ob es Beschreibung und
/// Beispiel gibt. Steht in [config] `special_encryption: true`, setzt ein
/// Maler der App die Symbole zusammen; das Feld schaltet ihn ab.
ToolDefinition symbolTableDefinition(
  String key, {
  required String archive,
  Map<String, Object?> config = const {},
  List<ToolLicense> licenses = const [],
  bool described = false,
  bool hasExample = false,
}) {
  final id = '$symbolTablePrefix$key';
  return ToolDefinition(
    id: id,
    aliases: [
      // Unter diesem Namen speichert die alte App ihre Favoriten.
      ToolAlias('SymbolTable_$id'),
      // Alte Tools, die dieselben Bilder zeigten.
      for (final alias in config['aliases'] as List<Object?>? ?? const [])
        ToolAlias('$alias'),
    ],
    titleKey: '$id.title',
    descriptionKey: described ? '$id.description' : null,
    exampleKey: hasExample ? '$id.example' : null,
    category: 'symbolTables',
    opensTools: const ['symbol_replacer'],
    server: ServerExposure.omitted,
    body: SymbolTableBody(
      tablePath: 'lib/tools/symbol_tables/$key/assets/$archive',
      config: config,
      fields: [
        const FieldSpec(
          'input',
          'symbols_text',
          TextFieldKind(multiline: true),
        ),
        if (config[specialEncryptionKey] == true)
          const FieldSpec(
            specialEncryptionKey,
            'symbols_special_encryption',
            FlagFieldKind(),
            defaultValue: true,
          ),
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
