/// Generator: macht aus Ordnern die Registrierung (TOOL-009, ADR-0021, ADR-0040).
///
/// Aufruf (im Ordner `packages/gcw_core`):
///   dart run tool/gen.dart            alle Dateien erzeugen (formatiert)
///   dart run tool/gen.dart --check    nur prüfen, ob die lokalen Dateien aktuell sind
///
/// Was gelesen wird → was entsteht:
///
/// | Quelle                                        | Ergebnis (lib/…)                     |
/// |-----------------------------------------------|--------------------------------------|
/// | `tools/**/definition.dart` + `run.dart`       | `tool_summaries.g.dart` (+ Lader)    |
/// | `tools/**/run.dart`                           | `tool_entries.g.dart` (Server/Tests) |
/// | `{tools,domain}/**/l10n/en.arb`, `l10n/common_en.arb` | `texts.g.dart`, `texts_<locale>.g.dart` |
/// | `l10n/app_<locale>.arb` (Crowdin)             | `texts_<locale>.g.dart`              |
/// | Titel und Suchbegriffe daraus (L10N-013)      | `search_index.g.dart`, `search_index_<locale>.g.dart` |
/// | `tools/**/contrib/<punkt>.dart`               | `<punkt>_registry.g.dart` je Punkt   |
/// | `tools/crypto/multi_tool/members_data.dart`   | `multi_tool_registry.g.dart`         |
/// | `tools/symbol_tables/*/` (TOOL-037)           | `symbol_tables.g.dart`               |
/// | `../gcw_app/lib/tools/*/*/{view,painter}.dart`| `../gcw_app/lib/tools/generated/custom_views.g.dart` (deferred, ADR-0051) |
///
/// Warum getrennte Dateien? Jede Datei hat **eine** Rolle. Die App lädt beim
/// Start nur Definitionen (Daten), Tool-Module erst beim Öffnen. `coords.dart`
/// braucht nur die Formatliste, nicht alle Tools (Dependency Inversion).
///
/// Der Generator nutzt nur `dart:io`, reguläre Ausdrücke und die
/// Such-Normalisierung des Kerns (`src/search_text.dart`) – keine
/// Abhängigkeit, keine Analyse-Bibliothek, Laufzeit wenige Sekunden.
library;

import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/src/search_text.dart';

/// Erweiterungspunkte: Dateiname im Ordner `contrib/` → (Typ, Typdatei, Liste).
///
/// Ein neuer Erweiterungspunkt ist **eine Zeile** hier plus seine Typdatei in
/// `lib/src/` (EXT-021). Ein neuer *Eintrag* braucht diese Datei nie.
const _extensionPoints = <String, (String, String, String, String)>{
  'coordinate_formats': (
    'CoordinateFormatInfo',
    'src/coords_types.dart',
    'coordinateFormats',
    'format_registry.g.dart',
  ),
  'unit_categories': (
    'UnitCategory',
    'src/units.dart',
    'unitCategories',
    'unit_registry.g.dart',
  ),
  'constants': (
    'ConstantInfo',
    'src/constants.dart',
    'constants',
    'constant_registry.g.dart',
  ),
  'alphabets': (
    'AlphabetInfo',
    'src/alphabets.dart',
    'alphabets',
    'alphabet_registry.g.dart',
  ),
};

const _header = '// GENERIERT von tool/gen.dart – nicht bearbeiten (ADR-0040).';

void main(List<String> args) {
  final check = args.contains('--check');
  final outputs = <String, String>{};

  // 1. Tools ---------------------------------------------------------------
  final runs = _files('lib/tools', (p) => p.endsWith('/run.dart'));
  if (runs.isEmpty) _fail('keine Tools gefunden');
  final ids = <String>{};
  for (final run in runs) {
    if (!File(run).readAsStringSync().contains('ToolEntry createEntry()')) {
      _fail('$run: Top-Level-Funktion createEntry() fehlt (TOOL-038)');
    }
    if (!ids.add(_toolId(run))) _fail('doppelte Tool-ID ${_toolId(run)}');
  }
  // opensTools (TOOL-051, NAV-023): unbekannte Ziel-IDs sind ein Fehler.
  for (final run in runs) {
    final unknown = openedToolIds(File(_definitionPath(run)).readAsStringSync())
        .where((id) => !ids.contains(id));
    if (unknown.isNotEmpty) {
      _fail(
        '${_definitionPath(run)}: opensTools nennt unbekannte Tool-ID(s) '
        '${unknown.join(', ')} (TOOL-051)',
      );
    }
  }

  // 1b. Symboltabellen: Ordner mit Daten, kein `run.dart` (TOOL-037) --------
  final tables = <SymbolTableFolder>[];
  for (final MapEntry(key: key, value: files) in _symbolTableFiles().entries) {
    final config = File('$_symbolTablesRoot/$key/assets/config.file');
    final arb = File('$_symbolTablesRoot/$key/l10n/en.arb');
    final texts = arb.existsSync()
        ? _readArb(arb.path).keys.toSet()
        : const <String>{};
    final problems = symbolTableProblems(key, files, texts: texts);
    if (problems.isNotEmpty) _fail(problems.join('\n'));
    if (!ids.add('symboltables_$key')) _fail('doppelte Tool-ID für $key');
    tables.add((
      key: key,
      archive: _imageArchives(files).single,
      hasHooks: files.contains('hooks.dart'),
      hasLicenses: files.contains('licenses.dart'),
      described: texts.contains('symboltables_$key.description'),
      hasExample: texts.contains('symboltables_$key.example'),
      config: config.existsSync()
          ? jsonDecode(config.readAsStringSync()) as Map<String, Object?>
          : const {},
    ));
  }
  outputs['lib/symbol_tables.g.dart'] = renderSymbolTables(tables);
  // Für `opensTools` von Tools, die jede Tabelle öffnen dürfen (TOOL-051).
  outputs['lib/symbol_table_registry.g.dart'] =
      '$_header\n'
      '/// Tool-IDs aller Symboltabellen in tools/symbol_tables/<key>/.\n'
      'const symbolTableIds = [\n'
      '${tables.map((t) => "  'symboltables_${t.key}',\n").join()}'
      '];\n';
  // Die Decoder als Daten; die App zeigt daraus Auswahl und Titel (EXT-016).
  // Handgeschriebene Dateien dürfen kein Tool importieren (ARCH-022).
  outputs['lib/multi_tool_registry.g.dart'] =
      '$_header\n'
      "export 'tools/crypto/multi_tool/members_data.dart' "
      'show multiToolMembers;\n';

  final definitions = StringBuffer()
    ..writeln(_header)
    ..writeln('// Nur Daten beim Start; jedes Tool-Modul ist ein eigener')
    ..writeln('// `deferred`-Import und wird erst beim Öffnen geladen (P4).')
    ..writeln("import 'src/tool.dart';")
    ..writeln("import 'symbol_tables.g.dart';");
  for (var i = 0; i < runs.length; i++) {
    definitions
      ..writeln("import '${_rel(_definitionPath(runs[i]))}' as s$i;")
      ..writeln("import '${_rel(runs[i])}' deferred as d$i;");
  }
  definitions
    ..writeln()
    ..writeln('/// Alle Tool-Definitionen (Metadaten, keine Logik).')
    ..writeln('final List<ToolDefinition> toolDefinitions = [');
  for (var i = 0; i < runs.length; i++) {
    definitions.writeln('  s$i.${_definitionName(runs[i])},');
  }
  definitions
    ..writeln('  ...symbolTableDefinitions,')
    ..writeln('];')
    ..writeln()
    ..writeln('/// Lädt genau ein Tool-Modul und liefert seinen Eintrag.')
    ..writeln('Future<ToolEntry> loadTool(String id) async {')
    ..writeln('  switch (id) {');
  for (var i = 0; i < runs.length; i++) {
    definitions
      ..writeln("    case '${_toolId(runs[i])}':")
      ..writeln('      await d$i.loadLibrary();')
      ..writeln('      return d$i.createEntry();');
  }
  definitions
    ..writeln('  }')
    ..writeln(
      '  if (await loadSymbolTable(id) case final entry?) return entry;',
    )
    ..writeln('  throw UnknownToolException(id);')
    ..writeln('}');
  outputs['lib/tool_summaries.g.dart'] = definitions.toString();

  final entries = StringBuffer()
    ..writeln(_header)
    ..writeln(
      '// Alle Tools sofort geladen: für Server und Tests, nie für die App.',
    )
    ..writeln("import 'src/tool.dart';");
  for (var i = 0; i < runs.length; i++) {
    entries.writeln("import '${_rel(runs[i])}' as t$i;");
  }
  entries
    ..writeln()
    ..writeln('final List<ToolEntry> toolEntries = [');
  for (var i = 0; i < runs.length; i++) {
    entries.writeln('  t$i.createEntry(),');
  }
  entries.writeln('];');
  outputs['lib/tool_entries.g.dart'] = entries.toString();

  // 2. Texte ---------------------------------------------------------------
  final sources = [
    'lib/l10n/common_en.arb',
    ..._files('lib/tools', (p) => p.endsWith('/l10n/en.arb')),
    ..._files('lib/domain', (p) => p.endsWith('/l10n/en.arb')),
  ];
  final english = <String, String>{};
  for (final file in sources) {
    for (final entry in _readArb(file).entries) {
      final existing = english[entry.key];
      if (existing != null && existing != entry.value) {
        _fail('Schlüssel doppelt mit anderem Text: ${entry.key} ($file)');
      }
      english[entry.key] = entry.value;
    }
  }
  final catalogs = <String, Map<String, String>>{'en': english};
  for (final file in _files(
    'lib/l10n',
    (p) =>
        RegExp(r'/app_[A-Za-z-]+\.arb$').hasMatch(p) &&
        !p.endsWith('/$_crowdinSource'),
  )) {
    final locale = RegExp(r'app_([A-Za-z-]+)\.arb$')
        .firstMatch(file)!
        .group(1)!;
    final translated = _readArb(file);
    for (final key in translated.keys) {
      if (!english.containsKey(key))
        _fail('unbekannter Schlüssel in $file: $key');
    }
    catalogs[locale] = translated;
  }
  for (final MapEntry(key: locale, value: texts) in catalogs.entries) {
    final buffer = StringBuffer()
      ..writeln(_header)
      ..writeln('// Texte der Sprache „$locale“.')
      ..writeln('const Map<String, String> texts = {');
    for (final key in texts.keys.toList()..sort()) {
      buffer.writeln('  ${jsonEncode(key)}: ${_literal(texts[key])},');
    }
    buffer.writeln('};');
    outputs['lib/texts_$locale.g.dart'] = buffer.toString();
  }
  // Quelle für Crowdin (ADR-0019): alle englischen Texte in einer Datei.
  outputs['lib/l10n/$_crowdinSource'] =
      '${const JsonEncoder.withIndent('  ').convert({'@@locale': 'en', for (final key in english.keys.toList()..sort()) key: english[key]})}\n';
  final others = catalogs.keys.where((l) => l != 'en').toList()..sort();
  outputs['lib/texts.g.dart'] = _renderCatalogLoader(
    others,
    file: 'texts',
    name: 'texts',
    english: 'englishTexts',
    loader: 'loadTexts',
    what: 'Texte',
  );
  outputs['lib/languages.g.dart'] = _renderLanguages(catalogs);

  // 2b. Suchindex (L10N-013): dieselben Schlüssel, Text schon in Suchform -----
  for (final MapEntry(key: locale, value: texts) in catalogs.entries) {
    outputs['lib/search_index_$locale.g.dart'] = renderSearchIndex(
      locale,
      texts,
    );
  }
  outputs['lib/search_index.g.dart'] = _renderCatalogLoader(
    others,
    file: 'search_index',
    name: 'searchIndex',
    english: 'englishSearchIndex',
    loader: 'loadSearchIndex',
    what: 'Suchindex',
  );

  // 3. Erweiterungspunkte --------------------------------------------------
  final counts = <String, int>{};
  for (final MapEntry(key: point, value: (type, typeFile, list, output))
      in _extensionPoints.entries) {
    final files = _files(
      'lib/tools',
      (p) => p.endsWith('/contrib/$point.dart'),
    );
    counts[point] = files.length;
    final contributions = '${_camel(point)}Contributions';
    final buffer = StringBuffer()
      ..writeln(_header)
      ..writeln(
        '// Erweiterungspunkt „$point“: gesammelt aus tools/**/contrib/$point.dart.',
      )
      ..writeln("import '$typeFile';");
    for (var i = 0; i < files.length; i++) {
      final text = File(files[i]).readAsStringSync();
      if (!text.contains(contributions)) {
        _fail('${files[i]}: Liste `$contributions` fehlt');
      }
      buffer.writeln("import '${_rel(files[i])}' as c$i;");
    }
    buffer
      ..writeln()
      ..writeln(
        '/// Alle Beiträge in Pfad-Reihenfolge, innerhalb einer Datei wie notiert.',
      )
      ..writeln('final List<$type> $list = [');
    for (var i = 0; i < files.length; i++) {
      buffer.writeln('  ...c$i.$contributions,');
    }
    buffer.writeln('];');
    outputs['lib/$output'] = buffer.toString();
  }

  // 4. Assets (TOOL-014) ---------------------------------------------------
  // Jeder Ordner `assets/` unter `lib/tools` und `lib/domain` wird im
  // markierten Block der `pubspec.yaml` eingetragen. So liegt ein Asset im Tool-Ordner
  // (T1, T6), und niemand pflegt die `pubspec.yaml` von Hand (TOOL-015).
  final assetDirs = {
    for (final root in ['lib/domain', 'lib/tools'])
      for (final file in _files(root, (p) => p.contains('/assets/')))
        '${file.substring(0, file.indexOf('/assets/'))}/assets/',
  }.toList()..sort();
  final pubspec = File('pubspec.yaml').readAsStringSync();
  const begin = '# BEGIN GENERATED ASSETS';
  const end = '# END GENERATED ASSETS';
  final start = pubspec.indexOf(begin);
  final stop = pubspec.indexOf(end);
  if (start < 0 || stop < start)
    _fail('pubspec.yaml: Marker $begin/$end fehlen');
  final block = StringBuffer('$begin\n');
  if (assetDirs.isNotEmpty) {
    block.writeln('flutter:');
    block.writeln('  assets:');
    for (final dir in assetDirs) {
      block.writeln('    - $dir');
    }
  }
  final nextPubspec =
      pubspec.substring(0, start) + block.toString() + pubspec.substring(stop);
  if (check) {
    if (nextPubspec != pubspec)
      _fail('check-fehler: pubspec.yaml-Assetblock ist veraltet');
  } else {
    File('pubspec.yaml').writeAsStringSync(nextPubspec);
  }

  // 4b. Views und Maler der App (BODY-012/014, NAV-016, ADR-0051) -----------
  // Jeder App-Ordner `gcw_app/lib/tools/<kategorie>/<id>/` darf `view.dart`
  // (eigene View) und/oder `painter.dart` (Symbol-Maler) enthalten. Niemand
  // listet sie auf: Der Generator macht daraus `custom_views.g.dart` mit je
  // einem `deferred`-Import (Lazy Loading, P4). Gleicher Aufruf, gleicher
  // `--check` wie für den Kern (eine Pflegeroutine statt zwei).
  if (Directory(_appToolsRoot).existsSync()) {
    final appFiles = parseAppToolFiles([
      for (final p in _files(_appToolsRoot, (p) => p.endsWith('.dart')))
        p.substring('$_appToolsRoot/'.length),
    ]);
    final problems = appToolProblems(
      appFiles,
      readApp: (p) => File('$_appToolsRoot/$p').readAsStringSync(),
      readDefinition: (category, id) {
        if (category == _symbolTables) {
          // Tabellen-Ordner haben nur Daten; ihre Definition ist erzeugt.
          return tables.any((t) => t.key == id) ? 'SymbolTableBody(' : null;
        }
        final file = File('lib/tools/$category/$id/definition.dart');
        return file.existsSync() ? file.readAsStringSync() : null;
      },
    );
    if (problems.isNotEmpty) _fail(problems.join('\n'));
    if (!check) Directory('$_appToolsRoot/generated').createSync();
    outputs['$_appToolsRoot/generated/custom_views.g.dart'] = renderCustomViews(
      appFiles,
    );
  }

  // 5. Schreiben -----------------------------------------------------------
  for (final MapEntry(:key, :value) in outputs.entries) {
    _write(key, value, check);
  }
  stdout.writeln(
    '${check ? 'check-ok' : 'generiert'}: ${runs.length} Tools, '
    '${tables.length} Symboltabellen, '
    '${english.length} Texte in ${catalogs.length} Sprachen, '
    'Erweiterungen ${counts.entries.map((e) => '${e.key}=${e.value}').join(', ')}',
  );
}

/// Schlüssel, deren Text die Suche liest: Titel von Tools und Mitgliedern und
/// Suchbegriffe (TOOL-016, L10N-012), dazu die Beschreibung (L10N-013) und das
/// Beispiel. Der Fehlertext eines Tools kann auch so enden, das schadet nicht.
final _searchKey = RegExp(
  r'^(tool|member)\.|\.(title|keywords|description|example)$',
);

/// Erzeugt `search_index_<locale>.g.dart` (Inhalt vor dem Formatieren).
String renderSearchIndex(String locale, Map<String, String> texts) {
  final b = StringBuffer()
    ..writeln(_header)
    ..writeln('// Titel und Suchbegriffe der Sprache „$locale“ in Suchform.')
    ..writeln('const Map<String, String> searchIndex = {');
  for (final key in texts.keys.where(_searchKey.hasMatch).toList()..sort()) {
    b.writeln('  ${jsonEncode(key)}: ${_literal(indexText(texts[key]!))},');
  }
  b.writeln('};');
  return b.toString();
}

const _crowdinSource = 'app_en.arb';
const _languageName = 'language.name';

/// Sprachen mit Eigenbezeichnung und Anteil der übersetzten Texte. Liegt beim
/// Programm, damit die Sprachwahl keine Sprache laden muss.
String _renderLanguages(Map<String, Map<String, String>> catalogs) {
  final total = catalogs['en']!.length;
  final b = StringBuffer()
    ..writeln(_header)
    ..writeln(
      '/// Sprache: Eigenbezeichnung und Anteil übersetzter Texte in %.',
    )
    ..writeln('const languages = <String, ({String name, int percent})>{');
  for (final locale in catalogs.keys.toList()..sort()) {
    final texts = catalogs[locale]!;
    final name = texts[_languageName];
    if (name == null) _fail('app_$locale.arb: $_languageName fehlt');
    final percent = (texts.length * 100 / total).round().clamp(1, 100);
    b.writeln("  '$locale': (name: ${_literal(name)}, percent: $percent),");
  }
  b.writeln('};');
  return b.toString();
}

/// Lader zu einer Datei je Sprache: Englisch sofort, jede andere bei Bedarf.
String _renderCatalogLoader(
  List<String> others, {
  required String file,
  required String name,
  required String english,
  required String loader,
  required String what,
}) {
  final b = StringBuffer()
    ..writeln(_header)
    ..writeln('// Englisch ist immer geladen (Rückfall je Schlüssel, D1);')
    ..writeln('// jede andere Sprache wird erst bei Bedarf geladen (L10N-018).')
    ..writeln("import '${file}_en.g.dart' as en;");
  for (final locale in others) {
    b.writeln("import '${file}_$locale.g.dart' deferred as $locale;");
  }
  b
    ..writeln()
    ..writeln('/// Englisch: $what.')
    ..writeln('const Map<String, String> $english = en.$name;')
    ..writeln();
  if (file == 'texts') {
    b
      ..writeln('/// Alle Sprachen, für die es Texte gibt.')
      ..writeln(
        'const List<String> supportedLocales = '
        '[${['en', ...others].map(jsonEncode).join(', ')}];',
      )
      ..writeln();
  }
  b
    ..writeln('/// Lädt eine Sprache: $what (unbekannt → Englisch).')
    ..writeln('Future<Map<String, String>> $loader(String locale) async {')
    ..writeln('  switch (locale) {');
  for (final locale in others) {
    b
      ..writeln("    case '$locale':")
      ..writeln('      await $locale.loadLibrary();')
      ..writeln('      return $locale.$name;');
  }
  b
    ..writeln('  }')
    ..writeln('  return en.$name;')
    ..writeln('}');
  return b.toString();
}

const _symbolTables = 'symbol_tables';
const _symbolTablesRoot = 'lib/tools/$_symbolTables';

/// Dateien je Tabellen-Ordner, relativ zum Ordner. `_common` ist keiner.
Map<String, Set<String>> _symbolTableFiles() {
  final tables = <String, Set<String>>{};
  for (final path in _files(_symbolTablesRoot, (_) => true)) {
    final parts = path.substring(_symbolTablesRoot.length + 1).split('/');
    if (parts.first == '_common') continue;
    (tables[parts.first] ??= {}).add(parts.skip(1).join('/'));
  }
  return tables;
}

/// Eine Symboltabelle, wie der Generator sie einträgt.
typedef SymbolTableFolder = ({
  String key,
  String archive,
  bool hasHooks,
  bool hasLicenses,
  bool described,
  bool hasExample,
  Map<String, Object?> config,
});

/// Bild-ZIPs eines Ordners ohne das zweite ZIP der Sonderverschlüsselung.
List<String> _imageArchives(Set<String> files) => [
  for (final f in files)
    if (f.startsWith('assets/') &&
        f.endsWith('.zip') &&
        !f.endsWith('_encryption.zip'))
      f.substring('assets/'.length),
];

/// Prüft einen Tabellen-Ordner (TOOL-019). Leere Liste = in Ordnung.
List<String> symbolTableProblems(
  String key,
  Set<String> files, {
  required Set<String> texts,
}) {
  final where = '$_symbolTablesRoot/$key';
  final id = 'symboltables_$key';
  final archives = _imageArchives(files).length;
  return [
    if (!RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$').hasMatch(key))
      '$where: Ordnername nicht snake_case (ARCH-026)',
    if (archives != 1)
      '$where: genau ein Bild-ZIP erwartet, gefunden $archives',
    if (!files.contains('assets/logo.png')) '$where: assets/logo.png fehlt',
    for (final text in ['$id.title', '$id.keywords'])
      if (!texts.contains(text)) '$where/l10n/en.arb: Schlüssel $text fehlt',
    for (final file in ['definition.dart', 'run.dart'])
      if (files.contains(file)) '$where: $file gehört nicht hierher (TOOL-037)',
  ];
}

/// Erzeugt `symbol_tables.g.dart` (Inhalt vor dem Formatieren).
String renderSymbolTables(List<SymbolTableFolder> tables) {
  final b = StringBuffer()
    ..writeln(_header)
    ..writeln('// Symboltabellen aus tools/symbol_tables/<key>/ (TOOL-037).')
    ..writeln("import 'src/symbol_table_tool.dart';")
    ..writeln("import 'src/tool.dart';");
  for (final (i, t) in tables.indexed) {
    final folder = 'tools/symbol_tables/${t.key}';
    if (t.hasHooks) b.writeln("import '$folder/hooks.dart' deferred as h$i;");
    if (t.hasLicenses) b.writeln("import '$folder/licenses.dart' as l$i;");
  }
  b
    ..writeln()
    ..writeln('/// Definitionen aller Symboltabellen, nach Ordnername.')
    ..writeln('final List<ToolDefinition> symbolTableDefinitions = [');
  for (final (i, t) in tables.indexed) {
    b.writeln(
      '  symbolTableDefinition(${_literal(t.key)}, '
      'archive: ${_literal(t.archive)}'
      '${t.config.isEmpty ? '' : ', config: const ${_literal(t.config)}'}'
      '${t.hasLicenses ? ', licenses: l$i.symbolTableLicenses' : ''}'
      '${t.described ? ', described: true' : ''}'
      '${t.hasExample ? ', hasExample: true' : ''}),',
    );
  }
  b
    ..writeln('];')
    ..writeln()
    ..writeln(
      '/// Eintrag zu einer Tool-ID; `null`, wenn es keine Tabelle ist.',
    )
    ..writeln('Future<ToolEntry?> loadSymbolTable(String id) async {')
    ..writeln('  for (final definition in symbolTableDefinitions) {')
    ..writeln('    if (definition.id != id) continue;')
    ..writeln('    switch (id) {');
  for (final (i, t) in tables.indexed) {
    if (!t.hasHooks) continue;
    b
      ..writeln("      case 'symboltables_${t.key}':")
      ..writeln('        await h$i.loadLibrary();')
      ..writeln(
        '        return ToolEntry(SymbolTableTool(definition, h$i.symbolTableHooks));',
      );
  }
  b
    ..writeln('    }')
    ..writeln('    return ToolEntry(SymbolTableTool(definition));')
    ..writeln('  }')
    ..writeln('  return null;')
    ..writeln('}');
  return b.toString();
}

/// Ziel-IDs aus opensTools: [...] einer Definition (leer, wenn nicht gesetzt).
/// Öffentlich, damit der Generatortest sie ohne Dateien prüfen kann.
List<String> openedToolIds(String definitionSource) {
  final match = RegExp(r'opensTools:\s*\[([^\]]*)\]')
      .firstMatch(definitionSource);
  if (match == null) return const [];
  return [
    for (final m in RegExp(r"'([^']+)'").allMatches(match.group(1)!))
      m.group(1)!,
  ];
}

/// Wurzel der App-Tool-Ordner, vom Kern-Paket aus gesehen.
const _appToolsRoot = '../gcw_app/lib/tools';

/// Eine Datei eines App-Tool-Ordners: `view.dart` (eigene View) oder
/// `painter.dart` (Symbol-Maler).
typedef AppToolFile = ({String category, String id, bool isView});

/// Findet `view.dart`/`painter.dart` in Pfaden relativ zu `gcw_app/lib/tools/`
/// (z. B. `science/colors/view.dart`). `generated/` und andere Dateien werden
/// übergangen; falsch eingeordnete (`x/y/z/view.dart`) meldet
/// [appToolProblems]. Sortiert nach Pfad, damit die Ausgabe stabil ist.
List<AppToolFile> parseAppToolFiles(Iterable<String> relativePaths) {
  final out = <AppToolFile>[];
  for (final path in relativePaths.toList()..sort()) {
    final parts = path.split('/');
    final name = parts.last;
    if (name != 'view.dart' && name != 'painter.dart') continue;
    if (parts.first == 'generated') continue;
    // Falsche Tiefe: mit leerer ID eintragen, damit sie gemeldet wird.
    out.add((
      category: parts.length == 3 ? parts[0] : path,
      id: parts.length == 3 ? parts[1] : '',
      isView: name == 'view.dart',
    ));
  }
  return out;
}

/// Tool-ID zu einem App-Ordner. Bei Symboltabellen heißt der Ordner wie die
/// Tabelle, die ID hat den Vorsatz (TOOL-037).
String _appToolId(AppToolFile f) =>
    f.category == _symbolTables ? 'symboltables_${f.id}' : f.id;

String _appPath(AppToolFile f) =>
    '${f.category}/${f.id}/${f.isView ? 'view' : 'painter'}.dart';

/// Prüft die App-Tool-Ordner gegen die Kern-Definitionen (ARCH-035):
/// richtige Tiefe, passende Definition (`CustomBody` für `view.dart`,
/// `SymbolTableBody` für `painter.dart`) und die Einstiegsfunktion
/// `createView()` bzw. `createPainter()`. Leere Liste = in Ordnung.
List<String> appToolProblems(
  List<AppToolFile> files, {
  required String Function(String relativePath) readApp,
  required String? Function(String category, String id) readDefinition,
}) {
  final problems = <String>[];
  for (final f in files) {
    if (f.id.isEmpty) {
      problems.add(
        '${f.category}: view.dart/painter.dart gehört nach '
        'gcw_app/lib/tools/<kategorie>/<id>/ (BODY-012)',
      );
      continue;
    }
    final where = 'gcw_app/lib/tools/${_appPath(f)}';
    final definition = readDefinition(f.category, f.id);
    if (definition == null) {
      problems.add(
        '$where: kein Tool-Ordner gcw_core/lib/tools/${f.category}/${f.id}/ '
        '(Ordnername = Kategorie/ID, BODY-012)',
      );
      continue;
    }
    final needsBody = f.isView ? 'CustomBody' : 'SymbolTableBody';
    if (!RegExp('\\b$needsBody\\(').hasMatch(definition)) {
      problems.add(
        '$where: die Definition nutzt kein $needsBody (BODY-012/014)',
      );
    }
    final entry = f.isView ? 'createView' : 'createPainter';
    if (!RegExp('\\b$entry\\(\\)').hasMatch(readApp(_appPath(f)))) {
      problems.add('$where: Top-Level-Funktion $entry() fehlt (BODY-012/014)');
    }
  }
  return problems;
}

/// Erzeugt `custom_views.g.dart` (Inhalt vor dem Formatieren). Je Datei ein
/// `deferred`-Import; die Auflösung je Tool-ID lädt erst beim Öffnen.
String renderCustomViews(List<AppToolFile> files) {
  final valid = files.where((f) => f.id.isNotEmpty).toList();
  final views = valid.where((f) => f.isView).toList();
  final painters = valid.where((f) => !f.isView).toList();
  final b = StringBuffer()
    ..writeln(_header)
    ..writeln(
      '// Views und Maler der Tools: je Datei ein `deferred`-Import, geladen',
    )
    ..writeln(
      '// erst beim Öffnen des Tools (NAV-016, P4). Das Start-Bundle enthält',
    )
    ..writeln('// keinen View-Code.')
    ..writeln('// ignore_for_file: unused_import')
    ..writeln("import '../../src/views/symbol_painter.dart';")
    ..writeln("import '../../src/views/tool_view.dart';");
  final alias = <AppToolFile, String>{};
  var n = 0;
  for (final f in [...views, ...painters]) {
    alias[f] = '${f.isView ? 'v' : 'p'}${n++}';
    b.writeln(
      "import '../${f.category}/${f.id}/${f.isView ? 'view' : 'painter'}.dart' "
      'deferred as ${alias[f]};',
    );
  }
  String ids(List<AppToolFile> l) =>
      l.map((f) => "'${_appToolId(f)}'").join(', ');
  b
    ..writeln()
    ..writeln('/// Tool-IDs mit eigener View.')
    ..writeln('const Set<String> customViewIds = {${ids(views)}};')
    ..writeln()
    ..writeln('/// Lädt das Modul der View eines Tools und liefert die View.')
    ..writeln('Future<ToolViewBuilder> loadCustomViewModule(String id) async {')
    ..writeln('  switch (id) {');
  for (final f in views) {
    b
      ..writeln("    case '${_appToolId(f)}':")
      ..writeln('      await ${alias[f]}.loadLibrary();')
      ..writeln('      return ${alias[f]}.createView();');
  }
  b
    ..writeln('  }')
    ..writeln("  throw ArgumentError.value(id, 'id', 'keine View');")
    ..writeln('}')
    ..writeln()
    ..writeln('/// Tool-IDs mit Symbol-Maler.')
    ..writeln('const Set<String> symbolPainterIds = {${ids(painters)}};')
    ..writeln()
    ..writeln(
      '/// Lädt das Modul des Malers eines Tools und liefert den Maler.',
    )
    ..writeln(
      'Future<SymbolPainterBuilder> loadSymbolPainterModule(String id) async {',
    )
    ..writeln('  switch (id) {');
  for (final f in painters) {
    b
      ..writeln("    case '${_appToolId(f)}':")
      ..writeln('      await ${alias[f]}.loadLibrary();')
      ..writeln('      return ${alias[f]}.createPainter();');
  }
  b
    ..writeln('  }')
    ..writeln("  throw ArgumentError.value(id, 'id', 'kein Maler');")
    ..writeln('}');
  return b.toString();
}

String _definitionPath(String run) =>
    run.replaceFirst(RegExp(r'run\.dart$'), 'definition.dart');

String _definitionName(String run) {
  final text = File(_definitionPath(run)).readAsStringSync();
  final match = RegExp(r'(?:const|final)\s+(\w+)\s*=\s*ToolDefinition\(')
      .firstMatch(text);
  if (match == null) _fail('keine ToolDefinition in ${_definitionPath(run)}');
  return match.group(1)!;
}

String _toolId(String run) {
  final match = RegExp(r"\bid:\s*'([^']+)'")
      .firstMatch(File(_definitionPath(run)).readAsStringSync());
  if (match == null) _fail('keine id in ${_definitionPath(run)}');
  return match.group(1)!;
}

/// `unit_categories` → `unitCategories`.
String _camel(String snake) {
  final parts = snake.split('_');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

void _write(String path, String next, bool check) {
  final temp = File('$path.tmp')..writeAsStringSync(next);
  // Einheitlich formatieren, damit `dart format --set-exit-if-changed` grün bleibt.
  Process.runSync(Platform.resolvedExecutable, ['format', temp.path]);
  final formatted = temp.readAsStringSync();
  temp.deleteSync();
  final target = File(path);
  final current = target.existsSync() ? target.readAsStringSync() : '';
  if (check) {
    if (current != formatted) _fail('check-fehler: $path ist veraltet');
    return;
  }
  target.writeAsStringSync(formatted);
}

Map<String, String> _readArb(String path) {
  final decoded = jsonDecode(File(path).readAsStringSync());
  if (decoded is! Map) _fail('kein ARB-Objekt: $path');
  return {
    for (final MapEntry(:key, :value) in decoded.entries)
      if (!'$key'.startsWith('@'))
        '$key': value is String ? value : _fail('Nicht-String in $path: $key'),
  };
}

List<String> _files(String root, bool Function(String path) where) {
  final directory = Directory(root);
  if (!directory.existsSync()) return const [];
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where(where)
      .toList()
    ..sort();
}

String _rel(String path) =>
    path.startsWith('lib/') ? path.substring('lib/'.length) : path;

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}

/// JSON-Text ist gültiger Dart-Quelltext, nur `$` ist in Dart besonders.
String _literal(Object? value) => jsonEncode(value).replaceAll(r'$', r'\$');
