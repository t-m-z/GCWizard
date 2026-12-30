// Creates the migration inventory for the 4.0 rebuild from the legacy code.
//
// Usage (repository root):
//   dart run tool/migration/inventory.dart          write inventory.csv and inventory.md
//   dart run tool/migration/inventory.dart --check  exit code 1 if the files are outdated
//
// Input:  lib/application/registry.dart, lib/**, test/**, packages/gcw_core/** (once it exists)
//         spec_families.csv, spec_exceptions.csv (extracted from the UI specification, chapters 09b and 09a)
import 'dart:io';

const _registryPath = 'lib/application/registry.dart';
const _directory = 'tool/migration';
const _coreToolsPath = 'packages/gcw_core/lib/tools';

/// Legacy input widgets and the field kind of the new model (handbook, chapter 85, section 4).
const _inputWidgets = {
  'GCWTextField': 'text',
  'GCWIntegerTextField': 'integer',
  'GCWIntegerSpinner': 'integer',
  'GCWDoubleTextField': 'decimal',
  'GCWDoubleSpinner': 'decimal',
  'GCWOnOffSwitch': 'flag',
  'GCWSwitch': 'flag',
  'GCWCheckBox': 'flag',
  'GCWTwoOptionsSwitch': 'codec|choice|flag',
  'GCWThreeOptionsSwitch': 'choice',
  'GCWDropDown': 'choice',
  'GCWDropDownSpinner': 'choice',
  'GCWCoords': 'coordinate',
  'GCWUnitDropDown': 'unit',
  'GCWUnitInput': 'unit',
  'GCWDistance': 'unit',
  'GCWAlphabetDropDown': 'alphabet',
  'GCWLanguagesAlphabetDropDown': 'alphabet',
  'GCWOpenFile': 'file',
};

/// Widgets that need more than the standard form.
const _specials = {
  'GCWAsyncExecuter': 'async',
  'GCWMapView': 'map',
  'CustomPainter': 'painter',
  'GCWOpenFile': 'file',
};

/// Legacy links are not unique here, so the new IDs are set by hand.
const _newIds = {
  'IAUSingleConstellation': 'iau_single_constellation',
  'TauDecimalRange': 'tau_irrationalnumbers_decimalrange',
};

class _Entry {
  final String widgetClass;
  final String id;
  final String prefix;
  final String categories;
  final String aliases;
  final bool isSymbolTable;

  late String newId = _newIds[widgetClass] ?? linkId.replaceAll(RegExp('[.-]'), '_');
  String kind = '';
  String family = '';
  String wave = '';
  String source = '';
  Set<String> fields = {};
  Set<String> markers = {};
  Set<String> foreignTools = {};
  bool hasTests = false;
  bool migrated = false;

  _Entry(this.widgetClass, this.id, this.prefix, this.categories, this.aliases, {this.isSymbolTable = false});

  /// ID in legacy links; becomes an alias if it differs from [newId].
  String get linkId => prefix + id;

  /// Key under which favorites and usage counters are stored today (GCWTool.longId).
  String get legacyStorageKey => '${widgetClass}_$id';

  List<String> get row => [
        newId,
        linkId,
        legacyStorageKey,
        widgetClass,
        categories,
        kind,
        family,
        wave,
        migrated ? 'migrated' : 'open',
        (fields.toList()..sort()).join(' '),
        (markers.toList()..sort()).join(' '),
        hasTests ? 'yes' : 'no',
        (foreignTools.toList()..sort()).join(' '),
        aliases,
        source,
      ];
}

const _header = [
  'id', 'legacy_link_id', 'legacy_storage_key', 'widget_class', 'categories', 'kind', 'family', 'wave', 'status', //
  'fields', 'markers', 'tests', 'foreign_tools', 'aliases', 'source',
];

void main(List<String> arguments) {
  if (!File(_registryPath).existsSync()) {
    stderr.writeln('Please run from the repository root.');
    exit(2);
  }

  final entries = _readRegistry(File(_registryPath).readAsStringSync());
  final families = {for (final row in _readCsv('$_directory/spec_families.csv')) row[0]: row[1]};
  final exceptions = {for (final row in _readCsv('$_directory/spec_exceptions.csv')) row[1]: row};
  final sources = _SourceIndex();

  for (final entry in entries) {
    _classify(entry, families, exceptions, sources);
  }
  entries.sort((a, b) => _compare([a.wave, a.family, a.newId, a.widgetClass], [b.wave, b.family, b.newId, b.widgetClass]));

  final outputs = {
    '$_directory/inventory.csv': _toCsv(entries),
    '$_directory/inventory.md': _toMarkdown(entries, families, exceptions),
  };

  if (arguments.contains('--check')) {
    final outdated = outputs.entries.where((output) {
      final file = File(output.key);
      return !file.existsSync() || file.readAsStringSync().replaceAll('\r\n', '\n') != output.value;
    }).map((output) => output.key);
    if (outdated.isNotEmpty) {
      stderr.writeln('Outdated: ${outdated.join(', ')}. Run: dart run $_directory/inventory.dart');
      exit(1);
    }
    stdout.writeln('Inventory is up to date.');
    return;
  }

  outputs.forEach((path, content) => File(path).writeAsStringSync(content));
  stdout.writeln('${entries.length} entries written.');
}

int _compare(List<String> a, List<String> b) {
  for (var i = 0; i < a.length; i++) {
    final result = a[i].compareTo(b[i]);
    if (result != 0) return result;
  }
  return 0;
}

// Registry ------------------------------------------------------------------------------------------------------------

List<_Entry> _readRegistry(String source) {
  final entries = <_Entry>[];
  for (final match in RegExp(r'\b(GCWTool|GCWSymbolTableTool)\(').allMatches(source)) {
    final block = _callArguments(source, match.end);
    final aliases = _strings(RegExp(r'deeplinkAlias:\s*(?:const\s*)?\[([^\]]*)\]').firstMatch(block)?.group(1) ?? '');

    if (match.group(1) == 'GCWSymbolTableTool') {
      final key = RegExp(r"symbolKey:\s*'([^']+)'").firstMatch(block)!.group(1)!;
      entries.add(_Entry('SymbolTable', 'symboltables_$key', '', 'SYMBOL_TABLES', aliases, isSymbolTable: true));
      continue;
    }

    final categories = RegExp(r'ToolCategory\.(\w+)').allMatches(block).map((m) => m.group(1)!).toSet().join(' ');
    entries.add(_Entry(
      RegExp(r'\btool:\s*(?:const\s+)?(\w+)').firstMatch(block)!.group(1)!,
      RegExp(r"\bid:\s*'([^']*)'").firstMatch(block)!.group(1)!,
      RegExp(r"\bid_prefix:\s*'([^']*)'").firstMatch(block)?.group(1) ?? '',
      categories,
      aliases,
    ));
  }
  return entries;
}

String _strings(String list) => RegExp(r"'([^']*)'").allMatches(list).map((m) => m.group(1)!).join(' ');

/// Text up to the bracket that closes the call; brackets inside of strings are ignored.
String _callArguments(String source, int start) {
  var depth = 1;
  String? quote;
  for (var i = start; i < source.length; i++) {
    final char = source[i];
    if (quote != null) {
      if (char == r'\') {
        i++;
      } else if (char == quote) {
        quote = null;
      }
    } else if (char == "'" || char == '"') {
      quote = char;
    } else if (char == '(') {
      depth++;
    } else if (char == ')' && --depth == 0) {
      return source.substring(start, i);
    }
  }
  throw FormatException('Unclosed call in $_registryPath', null, start);
}

// Classification ------------------------------------------------------------------------------------------------------

void _classify(_Entry entry, Map<String, String> families, Map<String, List<String>> exceptions, _SourceIndex sources) {
  final declaration = sources.classes[entry.widgetClass];
  entry.source = declaration?.path ?? '';

  if (entry.isSymbolTable) {
    entry
      ..kind = 'symbol_table'
      ..wave = 'A'
      ..source = 'lib/tools/symbol_tables/_common/assets/${entry.id.substring('symboltables_'.length)}'
      ..migrated = _exists('$_coreToolsPath/symbol_tables/${entry.id.substring('symboltables_'.length)}');
    return;
  }

  final exception = exceptions[entry.widgetClass];
  if (exception != null) entry.newId = exception[0];
  entry.family = families[entry.newId] ?? '';

  if (declaration?.superclass == 'GCWSelection') {
    entry.kind = 'selection';
  } else if (exception?[3] == 'AppPage' || entry.source.startsWith('lib/application/')) {
    entry.kind = 'app_page';
  } else if (exception != null && exception[2] != 'STANDARD') {
    entry
      ..kind = 'exception'
      ..wave = 'D';
    entry.markers.add(exception[3]);
  } else if (entry.family.isNotEmpty) {
    entry
      ..kind = 'family_member'
      ..wave = 'B';
  } else {
    entry
      ..kind = 'single'
      ..wave = 'C';
  }

  if (declaration == null || entry.wave.isEmpty) return;

  final usage = sources.usage(entry.source);
  entry
    ..fields = usage.fields
    ..markers.addAll(usage.markers)
    ..foreignTools = usage.foreignTools
    ..hasTests = usage.hasTests
    ..migrated = sources.migratedTools.contains(entry.family.isNotEmpty ? entry.family : entry.newId) ||
        sources.definitions.any((text) => text.contains("'${entry.legacyStorageKey}'"));
}

bool _exists(String path) => Directory(path).existsSync();

class _Declaration {
  final String path;
  final String superclass;

  _Declaration(this.path, this.superclass);
}

class _Usage {
  final fields = <String>{};
  final markers = <String>{};
  final foreignTools = <String>{};
  bool hasTests = false;
}

class _SourceIndex {
  final classes = <String, _Declaration>{};
  final migratedTools = <String>{};

  /// Definitions of migrated tools; their aliases also name tools that moved into the family of another tool.
  final definitions = <String>[];
  final _contents = <String, String>{};
  final _testDirectories = <String>{};
  final _usages = <String, _Usage>{};

  _SourceIndex() {
    final classPattern = RegExp(r'^(?:abstract |final |base |sealed )*class (\w+)(?:<[^{]*?>)? extends (\w+)', multiLine: true);
    for (final path in _dartFiles('lib')) {
      if (path == _registryPath) continue;
      // Data tables contain no widgets
      if (File(path).lengthSync() > 1000000) continue;
      final content = File(path).readAsStringSync();
      if (path.startsWith('lib/tools/')) _contents[path] = content;
      for (final match in classPattern.allMatches(content)) {
        if (match.group(1)!.startsWith('_')) continue;
        classes[match.group(1)!] = _Declaration(_mainFile(path, content), match.group(2)!);
      }
    }
    for (final path in _dartFiles('test/tools')) {
      if (path.endsWith('_test.dart')) _testDirectories.add(path.substring('test/'.length, path.lastIndexOf('/')));
    }
    if (_exists(_coreToolsPath)) {
      migratedTools.addAll(_dartFiles(_coreToolsPath)
          .where((path) => path.endsWith('/run.dart'))
          .map((path) => path.split('/').reversed.elementAt(1)));
      definitions.addAll(_dartFiles(_coreToolsPath)
          .where((path) => path.endsWith('/definition.dart'))
          .map((path) => File(path).readAsStringSync()));
      // The data of a symbol table names its aliases in config.file.
      definitions.addAll(Directory('$_coreToolsPath/symbol_tables')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('config.file'))
          .map((file) => file.readAsStringSync().replaceAll('"', "'")));
    }
  }

  static Iterable<String> _dartFiles(String root) {
    if (!_exists(root)) return const [];
    final files = Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .where((path) => path.endsWith('.dart'))
        .toList();
    return files..sort();
  }

  /// A `part of` file belongs to the library that contains it.
  static String _mainFile(String path, String content) {
    final part = RegExp(r"^part of '([^']+)';", multiLine: true).firstMatch(content)?.group(1);
    if (part == null) return path;
    if (part.startsWith('package:gc_wizard/')) return part.replaceFirst('package:gc_wizard/', 'lib/');
    return Uri.parse(path).resolve(part).path;
  }

  /// Folder of the tool: everything above `widget/`.
  static String _toolDirectory(String path) {
    final widget = path.indexOf('/widget/');
    return path.substring(0, widget < 0 ? path.lastIndexOf('/') : widget);
  }

  _Usage usage(String source) => _usages.putIfAbsent(source, () {
        final directory = _toolDirectory(source);
        final usage = _Usage();

        _contents.forEach((path, content) {
          if (!path.startsWith('$directory/')) return;
          _inputWidgets.forEach((widget, field) {
            if (RegExp('\\b$widget\\(').hasMatch(content)) usage.fields.add(field);
          });
          _specials.forEach((widget, marker) {
            if (RegExp('\\b$widget\\b').hasMatch(content)) usage.markers.add(marker);
          });
          for (final match in RegExp(r"import 'package:gc_wizard/(tools/[^']+)/(?:logic|widget)/[^']*'").allMatches(content)) {
            final target = match.group(1)!;
            // The first two folders (category/tool or category/group) belong together
            final own = target.split('/').take(3).join('/') == directory.split('/').skip(1).take(3).join('/');
            if (!own && !target.contains('/_common')) usage.foreignTools.add(target.substring('tools/'.length));
          }
        });

        final testDirectory = directory.substring('lib/'.length);
        usage.hasTests = _testDirectories.any((path) => path == testDirectory || path.startsWith('$testDirectory/'));
        return usage;
      });
}

// Output --------------------------------------------------------------------------------------------------------------

List<List<String>> _readCsv(String path) =>
    File(path).readAsLinesSync().skip(1).where((line) => line.isNotEmpty).map((line) => line.split(',')).toList();

String _toCsv(List<_Entry> entries) {
  final rows = [_header, ...entries.map((entry) => entry.row)];
  return '${rows.map((row) => row.join(',')).join('\n')}\n';
}

String _toMarkdown(List<_Entry> entries, Map<String, String> families, Map<String, List<String>> exceptions) {
  final out = StringBuffer()
    ..writeln('# Migrations-Inventar')
    ..writeln()
    ..writeln('Erzeugt mit `dart run $_directory/inventory.dart`, nicht von Hand ändern. Einzelheiten je Tool: `inventory.csv`.')
    ..writeln()
    ..writeln('## Fortschritt')
    ..writeln()
    ..writeln('| Welle | Inhalt | Tools | Migriert | Tests im selben Ordner |')
    ..writeln('| --- | --- | ---: | ---: | ---: |');

  void row(String name, String text, Iterable<_Entry> group, {bool tests = true}) => out.writeln('| $name | $text | '
      '${group.length} | ${group.where((e) => e.migrated).length} | ${tests ? group.where((e) => e.hasTests).length : '-'} |');

  Iterable<_Entry> wave(String name) => entries.where((entry) => entry.wave == name);
  row('A', 'Symboltabellen', wave('A'), tests: false);
  row('B', 'Familien', wave('B'));
  row('C', 'Einzeltools', wave('C'));
  row('D', 'Sonderfälle', wave('D'));
  row('', 'Summe', entries.where((entry) => entry.wave.isNotEmpty), tests: false);
  out
    ..writeln()
    ..writeln('Nicht migriert, sondern neu gebaut: ${entries.where((e) => e.kind == 'selection').length} Auswahlseiten '
        'und ${entries.where((e) => e.kind == 'app_page').length} App-Seiten.')
    ..writeln()
    ..writeln('## Familien')
    ..writeln()
    ..writeln('| Familie | Tools in Welle B | Sonderfälle in Welle D |')
    ..writeln('| --- | ---: | ---: |');
  final names = families.values.toSet().toList()..sort();
  for (final name in names) {
    out.writeln('| $name | ${wave('B').where((e) => e.family == name).length} | ${wave('D').where((e) => e.family == name).length} |');
  }

  final usedBy = <String, int>{};
  for (final entry in entries) {
    for (final tool in entry.foreignTools) {
      usedBy[tool] = (usedBy[tool] ?? 0) + 1;
    }
  }
  final shared = usedBy.entries.toList()
    ..sort((a, b) => a.value != b.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
  out
    ..writeln()
    ..writeln('## Geteilte Logik')
    ..writeln()
    ..writeln('Tools, deren Code andere Tools importieren. Er muss vor der Migration nach `_common` oder `core/domain`.')
    ..writeln()
    ..writeln('| Ordner unter `lib/tools` | Benutzt von Einträgen |')
    ..writeln('| --- | ---: |');
  for (final tool in shared.take(25)) {
    out.writeln('| ${tool.key} | ${tool.value} |');
  }
  out
    ..writeln()
    ..writeln('Insgesamt ${shared.length} Ordner.')
    ..writeln()
    ..writeln('## Auffälligkeiten')
    ..writeln();

  final issues = <String>[];
  final ids = <String, List<_Entry>>{};
  final linkIds = <String, List<_Entry>>{};
  final storageKeys = <String, List<_Entry>>{};
  for (final entry in entries) {
    ids.putIfAbsent(entry.newId, () => []).add(entry);
    linkIds.putIfAbsent(entry.linkId, () => []).add(entry);
    storageKeys.putIfAbsent(entry.legacyStorageKey, () => []).add(entry);
    if (entry.source.isEmpty) issues.add('Keine Quelldatei gefunden: `${entry.newId}` (${entry.widgetClass})');
    if (!RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$').hasMatch(entry.newId)) issues.add('Neue ID ist nicht snake_case: `${entry.newId}`');
    if (entry.newId != entry.linkId && entry.wave.isNotEmpty) issues.add('Alias nötig: `${entry.linkId}` wird `${entry.newId}`');
  }
  linkIds.forEach((id, group) {
    if (group.length > 1) issues.add('Alter Link nicht eindeutig: `$id` (${group.map((e) => e.widgetClass).join(', ')})');
  });
  ids.forEach((id, group) {
    if (group.length > 1) issues.add('Neue ID mehrfach vergeben: `$id` (${group.map((e) => e.widgetClass).join(', ')})');
  });
  storageKeys.forEach((key, group) {
    if (group.length > 1) issues.add('Speicherschlüssel mehrfach vergeben: `$key`');
  });
  for (final id in families.keys) {
    if (!ids.containsKey(id)) issues.add('Familienmitglied der Spezifikation fehlt im Code: `$id` (${families[id]})');
  }
  final classes = entries.map((entry) => entry.widgetClass).toSet();
  exceptions.forEach((widgetClass, row) {
    if (!classes.contains(widgetClass)) issues.add('Sonderfall der Spezifikation fehlt in der Registry: `${row[0]}` ($widgetClass)');
  });
  issues.sort();
  for (final issue in issues) {
    out.writeln('- $issue');
  }
  if (issues.isEmpty) out.writeln('Keine.');
  return out.toString();
}
