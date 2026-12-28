/// Flaggen-Nachschlagen: Metadaten. Liest eine Tabelle über den Asset-Port.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Pfad relativ zur Wurzel von `gcw_core`. Der Generator trägt den Ordner in
/// die `pubspec.yaml` ein; App (`packages/gcw_core/…`) und Server (Dateisystem)
/// lösen ihn über ihren `AssetSource`-Adapter auf.
const flagTablePath = 'lib/tools/symbols/flag_lookup/assets/flags.json';

/// `SymbolTableBody` (ADR-0047): Die Tabelle ist Daten; die Sonderregeln
/// (Sortierung nach Name, Paare aus zwei Buchstaben) stehen in `hooks.dart`.
const flagLookupDefinition = ToolDefinition(
  id: 'flag_lookup',
  titleKey: 'tool.flag_lookup',
  category: 'symbols',
  // Symboltabellen haben keinen Serverweg (Maintainer-Entscheidung, BODY-011,
  // ADR-0030): `POST /tools/flag_lookup` antwortet 404. Der Asset-Port bleibt
  // im Kern belegt (`flag_asset_test`); das `run.dart` ist nur Prototyp-Beleg.
  server: ServerExposure.omitted,
  body: SymbolTableBody(
    tablePath: flagTablePath,
    fields: [FieldSpec('code', 'flag_lookup.code', TextFieldKind())],
  ),
  keywords: ['flag_lookup.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
