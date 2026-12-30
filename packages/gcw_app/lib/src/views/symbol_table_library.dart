/// Alle Symboltabellen für eigene Views, die mehrere davon zeigen.
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

import '../l10n.dart';

final class SymbolTableLibrary {
  SymbolTableLibrary({
    required List<ToolDefinition> tools,
    required this.loadTool,
    required this.assets,
  }) : _tools = tools;

  final List<ToolDefinition> _tools;
  final Future<ToolEntry> Function(String id) loadTool;
  final AssetSource assets;

  /// Die Tabellen aus Bildern, nach Titel sortiert. `key` ist der Ordnername.
  List<({String key, String title})> tables(String locale) => [
    for (final tool in _tools)
      if (tool.body is SymbolTableBody && tool.id.startsWith(symbolTablePrefix))
        (
          key: tool.id.substring(symbolTablePrefix.length),
          title: tr(locale, tool.titleKey),
        ),
  ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  /// Das kleine Bild, das eine Tabelle vertritt.
  Future<Uint8List> logo(String key) =>
      assets.loadBytes('lib/tools/symbol_tables/$key/assets/logo.png');

  Future<SymbolTable> load(String key, String locale) async {
    final tool = (await loadTool('$symbolTablePrefix$key')).tool;
    return SymbolTable.load(
      tool.definition.body as SymbolTableBody,
      assets,
      tableKey: key,
      text: (text) => tr(locale, text),
      hooks: switch (tool) {
        final HasSymbolHooks tool => tool.symbolHooks,
        _ => null,
      },
    );
  }
}
