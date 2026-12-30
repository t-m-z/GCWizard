// Scanner für die Architekturtests (ARCH-017 ff., ARCH-032).
//
// Reine Dart-Dateiscans ohne Zusatzpaket. Alle Prüfungen sind **reine
// Funktionen** über (Dateipfad, Quelltext). Dadurch kann jede Regel auf einem
// Beispielstring getestet werden („Selbsttest“): Ein Scanner, der nichts findet,
// weil er nichts sieht, fällt so auf.
//
// Pfade sind immer relativ zum Ordner `packages/` und mit `/`, z. B.
// `gcw_core/lib/src/tool.dart`.
import 'dart:io';

/// Ein Verstoß gegen eine Spec-Regel. Die Meldung nennt Regel-ID und Datei.
class Violation {
  final String rule;
  final String file;
  final String message;
  final int? line;
  const Violation(this.rule, this.file, this.message, [this.line]);

  @override
  String toString() => '[$rule] $file${line == null ? '' : ':$line'}: $message';
}

/// Begründete Ausnahme (ARCH-031). Nie zum Abschwächen einer Regel benutzen:
/// ein Eintrag braucht Regel-ID, Datei, Datum und Grund und wird entfernt,
/// sobald er nicht mehr greift.
class ArchException {
  final String rule;
  final String file;
  final String date;
  final String reason;
  const ArchException(this.rule, this.file, this.date, this.reason);
}

/// Aktuelle Ausnahmen, jede mit Grund.
const archExceptions = <ArchException>[
  ArchException(
    'ARCH-017',
    'gcw_core/lib/src/symbol_table.dart',
    '2026-12-28',
    'package:archive entpackt die Bild-ZIPs der Symboltabellen (ADR-0011, '
        'DEP-008: reines Dart ist im Kern erlaubt; vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/files/file_type.dart',
    '2026-12-30',
    'package:archive liest ZIP-, TAR-, GZIP- und BZIP2-Dateien (DEP-008; '
        'Paket vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/text/text.dart',
    '2026-12-28',
    'package:diacritic entfernt Akzente wie in der alten App (DEP-008: reines '
        'Dart ist im Kern erlaubt; vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/images/image_file.dart',
    '2026-12-28',
    'package:image liest und schreibt Bilddateien (ADR-0011, DEP-008: reines '
        'Dart ist im Kern erlaubt; vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/substitution/quadgrams.dart',
    '2026-12-29',
    'package:archive entpackt die Häufigkeitstabellen: 0,3 statt 1,2 MB je '
        'Sprache (DEP-008; Paket vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/coordinates/formats/mapcode.dart',
    '2026-12-29',
    'package:archive entpackt die Rechtecke der Gebiete: 0,2 statt 0,9 MB '
        '(DEP-008; Paket vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/hashes/hashes.dart',
    '2026-12-29',
    'package:pointycastle berechnet Hashes wie in der alten App (DEP-008: '
        'reines Dart ist im Kern erlaubt; vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/aes/aes.dart',
    '2026-12-30',
    'package:pointycastle verschlüsselt mit AES (DEP-008; Paket vom Maintainer '
        'freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/domain/barcodes/barcode_reader.dart',
    '2026-12-30',
    'package:zxing_lib liest QR-Codes und Strichcodes (DEP-008: reines Dart ist '
        'im Kern erlaubt; vom Maintainer freigegeben)',
  ),
  ArchException(
    'ARCH-017',
    'gcw_core/lib/src/qr.dart',
    '2026-12-28',
    'package:qr berechnet QR-Codes (NAV-032; DEP-008: reines Dart ist im Kern '
        'erlaubt; vom Maintainer freigegeben)',
  ),
];

/// Trennt Verstöße in „gilt“ und „ausgenommen“; liefert zusätzlich Ausnahmen,
/// die nichts mehr ausnehmen (veraltet).
({List<Violation> open, List<ArchException> stale}) applyExceptions(
  List<Violation> violations,
  List<ArchException> exceptions,
) {
  final used = <ArchException>{};
  final open = <Violation>[];
  for (final v in violations) {
    final match = exceptions
        .where((e) => e.rule == v.rule && e.file == v.file)
        .toList();
    if (match.isEmpty) {
      open.add(v);
    } else {
      used.addAll(match);
    }
  }
  return (
    open: open,
    stale: exceptions.where((e) => !used.contains(e)).toList(),
  );
}

// ---------------------------------------------------------------- Quelltext

/// Entfernt `//`- und `/* */`-Kommentare, lässt Zeichenketten unberührt und
/// behält alle Zeilenumbrüche (Zeilennummern bleiben gültig).
String stripComments(String source) {
  final out = StringBuffer();
  var i = 0;
  String? quote; // aktuelle Zeichenkette: ', ", ''' oder """
  while (i < source.length) {
    final c = source[i];
    if (quote != null) {
      out.write(c);
      if (c == r'\' && i + 1 < source.length) {
        out.write(source[i + 1]);
        i += 2;
        continue;
      }
      if (source.startsWith(quote, i)) {
        out.write(quote.substring(1));
        i += quote.length;
        quote = null;
        continue;
      }
      i++;
      continue;
    }
    if (source.startsWith('//', i)) {
      while (i < source.length && source[i] != '\n') {
        i++;
      }
      continue;
    }
    if (source.startsWith('/*', i)) {
      final end = source.indexOf('*/', i + 2);
      final stop = end < 0 ? source.length : end + 2;
      for (var k = i; k < stop; k++) {
        if (source[k] == '\n') out.write('\n');
      }
      i = stop;
      continue;
    }
    if (c == "'" || c == '"') {
      quote = source.startsWith(c * 3, i) ? c * 3 : c;
      out.write(quote);
      i += quote.length;
      continue;
    }
    out.write(c);
    i++;
  }
  return out.toString();
}

/// `import`/`export` einer Quelldatei (ohne Kommentare).
class Directive {
  final String uri;
  final int line;
  const Directive(this.uri, this.line);
}

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

List<Directive> directives(String source) {
  final text = stripComments(source);
  return [
    for (final m in _directive.allMatches(text))
      Directive(
        m.group(1)!,
        '\n'.allMatches(text.substring(0, m.start)).length + 1,
      ),
  ];
}

/// Löst einen Import in einen Pfad relativ zu `packages/` auf (`null` bei
/// `dart:` und fremden Paketen).
String? resolveImport(String from, String uri) {
  if (uri.startsWith('dart:')) return null;
  if (uri.startsWith('package:')) {
    final rest = uri.substring('package:'.length);
    final slash = rest.indexOf('/');
    if (slash < 0) return null;
    final pkg = rest.substring(0, slash);
    if (!pkg.startsWith('gcw_')) return null;
    return '$pkg/lib/${rest.substring(slash + 1)}';
  }
  return Uri.parse(from).resolve(uri).path;
}

String? packageOf(String file) {
  final slash = file.indexOf('/');
  return slash < 0 ? null : file.substring(0, slash);
}

// ---------------------------------------------------------------- Dateisystem

/// Ordner `packages/`, egal ob aus dem Workspace-Ordner oder aus einem
/// Paket gestartet wurde.
Directory packagesDir() {
  for (final candidate in ['.', '..']) {
    if (Directory('$candidate/gcw_core/lib').existsSync()) {
      return Directory(candidate);
    }
  }
  throw StateError('packages/ nicht gefunden (cwd: ${Directory.current.path})');
}

/// Alle `.dart`-Dateien von `lib/` der drei Pakete: Pfad → Quelltext.
Map<String, String> loadLibSources([Directory? packages]) {
  final root = packages ?? packagesDir();
  final result = <String, String>{};
  for (final pkg in ['gcw_core', 'gcw_app', 'gcw_server']) {
    final lib = Directory('${root.path}/$pkg/lib');
    if (!lib.existsSync()) continue;
    for (final entity in lib.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final rel = entity.path.replaceAll(r'\', '/');
      final index = rel.indexOf('$pkg/lib/');
      result[rel.substring(index)] = entity.readAsStringSync();
    }
  }
  return result;
}

// ---------------------------------------------------------------- Regeln

/// Erlaubte `dart:`-Bibliotheken je Paket (ARCH-017, ARCH-019).
const _coreDart = {'async', 'convert', 'math', 'typed_data', 'collection'};

/// `isolate` nur im Server (ADR-0053): Der Kern bleibt ohne Isolates, damit er
/// im Web gleich läuft (RUN-009, ARCH-017).
const _serverDart = {..._coreDart, 'io', 'isolate'};

/// ARCH-017, ARCH-018, ARCH-019: Importgrenzen je Paket.
List<Violation> importBoundaryViolations(String file, String source) {
  final pkg = packageOf(file);
  final out = <Violation>[];
  for (final d in directives(source)) {
    final uri = d.uri;
    void bad(String rule, String why) =>
        out.add(Violation(rule, file, '$why: $uri', d.line));
    if (uri.startsWith('dart:')) {
      final lib = uri.substring(5);
      if (pkg == 'gcw_core' && !_coreDart.contains(lib)) {
        bad('ARCH-017', 'Kern importiert unerlaubtes dart:-Paket');
      }
      if (pkg == 'gcw_server' && !_serverDart.contains(lib)) {
        bad('ARCH-019', 'Server importiert unerlaubtes dart:-Paket');
      }
      continue;
    }
    if (!uri.startsWith('package:')) continue; // relativ: ARCH-025 ff.
    final name = uri.substring(8).split('/').first;
    final path = uri.substring(8 + name.length + 1);
    switch (pkg) {
      case 'gcw_core':
        if (name != 'gcw_core') {
          bad('ARCH-017', 'Kern importiert ein fremdes Paket');
        }
      case 'gcw_server':
        if (name != 'gcw_core') {
          bad('ARCH-019', 'Server importiert außer gcw_core nichts');
        } else if (path != 'gcw_core.dart' && path != 'all_tools.dart') {
          bad('ARCH-018', 'Zugriff an der öffentlichen Oberfläche vorbei');
        }
      case 'gcw_app':
        if (name == 'gcw_server') {
          bad('ARCH-001', 'App importiert den Server');
        } else if (name == 'gcw_core' && path != 'gcw_core.dart') {
          bad('ARCH-018', 'Zugriff an der öffentlichen Oberfläche vorbei');
        }
    }
  }
  return out;
}

/// Tool-Ordner relativ zu `gcw_core/lib/tools/`: `<kategorie>/<tool>` oder null.
String? toolKey(String path) {
  const marker = 'gcw_core/lib/tools/';
  if (!path.startsWith(marker)) return null;
  final parts = path.substring(marker.length).split('/');
  return parts.length < 3 ? null : '${parts[0]}/${parts[1]}';
}

/// ARCH-021: Ein Tool importiert kein anderes Tool; `_common` nur aus der
/// eigenen Kategorie.
List<Violation> crossToolViolations(String file, String source) {
  final own = toolKey(file);
  if (own == null) return const [];
  final out = <Violation>[];
  for (final d in directives(source)) {
    final target = resolveImport(file, d.uri);
    if (target == null) continue;
    final other = toolKey(target);
    if (other == null || other == own) continue;
    final sameCategory = other.split('/').first == own.split('/').first;
    if (other.endsWith('/_common') && sameCategory) continue;
    out.add(
      Violation(
        'ARCH-021',
        file,
        'importiert ein anderes Tool: ${d.uri}',
        d.line,
      ),
    );
  }
  return out;
}

/// ARCH-022: Außerhalb der Tool-Ordner importieren nur generierte Dateien Tools.
List<Violation> centralDependencyViolations(String file, String source) {
  if (file.startsWith('gcw_core/lib/tools/') || file.endsWith('.g.dart')) {
    return const [];
  }
  final out = <Violation>[];
  for (final d in directives(source)) {
    final target = resolveImport(file, d.uri);
    if (target != null && target.startsWith('gcw_core/lib/tools/')) {
      out.add(
        Violation(
          'ARCH-022',
          file,
          'handgeschriebene Datei hängt von einem Tool ab: ${d.uri}',
          d.line,
        ),
      );
    }
  }
  return out;
}

/// ARCH-023: Externe Pakete (weder Flutter-Rahmen noch eigene) nur in den
/// benannten Wrapper-Dateien.
List<Violation> wrapperViolations(
  String file,
  String source,
  Map<String, List<String>> wrappers,
) {
  if (packageOf(file) != 'gcw_app') return const [];
  const frame = {'flutter', 'material_ui', 'gcw_core'};
  final out = <Violation>[];
  for (final d in directives(source)) {
    if (!d.uri.startsWith('package:')) continue;
    final name = d.uri.substring(8).split('/').first;
    if (frame.contains(name) || name.startsWith('gcw_')) continue;
    if (!(wrappers[name] ?? const []).contains(file)) {
      out.add(
        Violation(
          'ARCH-023',
          file,
          'Paket `$name` außerhalb seines Wrappers: ${d.uri}',
          d.line,
        ),
      );
    }
  }
  return out;
}

/// Namen der Pakete unter `dependencies:` einer `pubspec.yaml`.
Set<String> pubspecDependencies(String yaml) {
  final result = <String>{};
  var inDeps = false;
  for (final line in yaml.split('\n')) {
    if (RegExp(r'^\S').hasMatch(line)) {
      inDeps = line.startsWith('dependencies:');
      continue;
    }
    if (inDeps) {
      final m = RegExp(r'^  (\w+):').firstMatch(line);
      if (m != null) result.add(m.group(1)!);
    }
  }
  return result;
}

/// ARCH-017/019/023: Pakete unter `dependencies:` sind erlaubt oder in der
/// Wrapper-Tabelle benannt.
List<Violation> dependencyViolations(
  String pubspecPath,
  String yaml,
  Set<String> allowed,
  Map<String, List<String>> wrappers,
) {
  return [
    for (final dep in pubspecDependencies(yaml))
      if (!allowed.contains(dep) && !wrappers.containsKey(dep))
        Violation(
          'ARCH-023',
          pubspecPath,
          'Abhängigkeit `$dep` ohne Wrapper-Eintrag',
        ),
  ];
}

/// ARCH-024: Textschlüssel dürfen nicht zusammengesetzt werden
/// (`'tool.' + id`, `'tool.$id'`). Widget-Schlüssel (`ValueKey(...)`) sind
/// keine Textschlüssel.
List<Violation> composedKeyViolations(String file, String source) {
  final out = <Violation>[];
  final patterns = [
    RegExp(r'''['"](?:tool|member|group|unit|constant|alphabet|coord)\.\$'''),
    RegExp(r'''['"][a-z_0-9]+\.['"]\s*\+'''),
    RegExp(r'''['"]error_\$'''),
    RegExp(r'''['"]error_[a-z_]*['"]\s*\+'''),
  ];
  final lines = stripComments(source).split('\n');
  for (var i = 0; i < lines.length; i++) {
    final text = lines[i];
    if (text.contains('Key(')) continue;
    if (patterns.any((p) => p.hasMatch(text))) {
      out.add(
        Violation(
          'ARCH-024',
          file,
          'zusammengesetzter Textschlüssel: ${text.trim()}',
          i + 1,
        ),
      );
    }
  }
  return out;
}

/// Dotted-Schlüssel-Literale (`'tool.x'`, `'x.y'`, `'error_x'`) einer Datei.
/// Alte IDs in `ToolAlias` können Punkte enthalten, sind aber keine Schlüssel.
Set<String> keyLiterals(String source) {
  final text = stripComments(source)
      .replaceAll(RegExp(r"ToolAlias\(\s*'[^']*'"), 'ToolAlias(');
  return {
    for (final m in RegExp(
      r'''['"]([a-z][a-z_0-9]*(?:\.[A-Za-z_0-9]+)+|error_[a-z_0-9]+)['"]''',
    ).allMatches(text))
      if (!RegExp(r'\.(dart|json|arb|png|zip)$').hasMatch(m.group(1)!))
        m.group(1)!,
  };
}

/// ARCH-025: Findet einen Importzyklus (Liste der Dateien) oder `null`.
List<String>? findCycle(Map<String, Set<String>> graph) {
  final state = <String, int>{}; // 1 = in Arbeit, 2 = fertig
  final stack = <String>[];
  List<String>? cycle;
  void visit(String node) {
    if (cycle != null) return;
    state[node] = 1;
    stack.add(node);
    for (final next in graph[node] ?? const <String>{}) {
      if (cycle != null) break;
      if (state[next] == 1) {
        cycle = [...stack.sublist(stack.indexOf(next)), next];
      } else if (state[next] == null) {
        visit(next);
      }
    }
    stack.removeLast();
    state[node] = 2;
  }

  for (final node in graph.keys) {
    if (state[node] == null) visit(node);
  }
  return cycle;
}

/// Importgraph über alle bekannten Dateien (`import` und `export`).
Map<String, Set<String>> importGraph(Map<String, String> sources) {
  return {
    for (final entry in sources.entries)
      entry.key: {
        for (final d in directives(entry.value))
          if (resolveImport(entry.key, d.uri) case final target?)
            if (sources.containsKey(target)) target,
      },
  };
}

final snakeCase = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$');

/// ARCH-020: Tool-Ordner-Vertrag. `files` sind Pfade relativ zu `lib/tools/`.
/// Eine Symboltabelle ist ein Ordner mit Daten ohne `run.dart` (TOOL-019/037).
List<Violation> toolFolderViolations(Iterable<String> files) {
  const required = ['definition.dart', 'model.dart', 'run.dart', 'l10n/en.arb'];
  const requiredForTable = ['l10n/en.arb', 'assets/logo.png'];
  const optionalDirs = {'l10n', 'assets', 'contrib', 'logic'};
  final byTool = <String, Set<String>>{};
  final out = <Violation>[];
  for (final file in files) {
    final parts = file.split('/');
    if (parts.length < 3) {
      out.add(
        Violation(
          'ARCH-020',
          'gcw_core/lib/tools/$file',
          'Datei direkt in der Kategorie, erwartet `<kategorie>/<tool>/…`',
        ),
      );
      continue;
    }
    byTool
        .putIfAbsent('${parts[0]}/${parts[1]}', () => {})
        .add(parts.sublist(2).join('/'));
  }
  for (final entry in byTool.entries) {
    final path = 'gcw_core/lib/tools/${entry.key}';
    final names = entry.key.split('/');
    final isCommon = names[1] == '_common';
    if (!snakeCase.hasMatch(names[0]) ||
        (!isCommon && !snakeCase.hasMatch(names[1]))) {
      out.add(Violation('ARCH-020', path, 'Ordnername nicht snake_case'));
    }
    if (isCommon) {
      for (final name in ['definition.dart', 'run.dart']) {
        if (entry.value.contains(name)) {
          out.add(
            Violation(
              'ARCH-020',
              path,
              '`_common` ist kein Tool, enthält `$name`',
            ),
          );
        }
      }
      continue;
    }
    final isTable = names[0] == 'symbol_tables';
    if (isTable && entry.value.contains('run.dart')) {
      out.add(
        Violation('ARCH-020', path, 'Symboltabelle ohne `run.dart` erwartet'),
      );
    }
    for (final name in isTable ? requiredForTable : required) {
      if (!entry.value.contains(name)) {
        out.add(Violation('ARCH-020', path, 'Pflichtdatei fehlt: $name'));
      }
    }
    for (final name in entry.value) {
      final parts = name.split('/');
      if (parts.length > 1 && !optionalDirs.contains(parts.first)) {
        out.add(
          Violation(
            'ARCH-020',
            path,
            'unbekannter Unterordner: ${parts.first}/',
          ),
        );
      }
    }
  }
  return out;
}

/// ARCH-020: Ordnername = `id`, Kategorie-Ordner = `category` der Definition.
List<Violation> definitionFolderViolations(
  String file,
  String definitionSource,
) {
  final parts = file.split('/');
  final i = parts.indexOf('tools');
  if (i < 0 || parts.length < i + 4) return const [];
  final category = parts[i + 1];
  final folder = parts[i + 2];
  final text = stripComments(definitionSource);
  final id = RegExp(r'''\bid:\s*['"]([^'"]+)['"]''').firstMatch(text)?.group(1);
  final cat = RegExp(r'''\bcategory:\s*['"]([^'"]+)['"]''')
      .firstMatch(text)
      ?.group(1);
  return [
    if (id != folder)
      Violation('ARCH-020', file, 'id `$id` passt nicht zum Ordner `$folder`'),
    if (cat != category)
      Violation(
        'ARCH-020',
        file,
        'category `$cat` passt nicht zum Ordner `$category`',
      ),
  ];
}

/// ARCH-027: `codec: true` in der Definition ⇔ `extends CodecTool` in `run.dart`.
List<Violation> codecViolations(
  String file,
  String definitionSource,
  String runSource,
) {
  final flag = RegExp(r'\bcodec:\s*true\b')
      .hasMatch(stripComments(definitionSource));
  final isCodec = RegExp(r'\bextends\s+CodecTool\b')
      .hasMatch(stripComments(runSource));
  if (flag == isCodec) return const [];
  return [
    Violation(
      'ARCH-027',
      file,
      flag ? '`codec: true`, aber `run.dart` erbt nicht von CodecTool' : '`run.dart` erbt von CodecTool, aber die Definition hat kein `codec: true`',
    ),
  ];
}

/// ARCH-029: verbotene APIs im Kern und im Server (`print`, `dynamic`,
/// Mirrors); in der App `print` und Mirrors.
List<Violation> forbiddenApiViolations(String file, String source) {
  final pkg = packageOf(file);
  final out = <Violation>[];
  final lines = stripComments(source).split('\n');
  final rules = <String, RegExp>{
    'dart:mirrors': RegExp(r'dart:mirrors'),
    '`print(...)`': RegExp(r'(?<![\w.])print\s*\('),
    if (pkg != 'gcw_app') '`dynamic`': RegExp(r'\bdynamic\b'),
    if (pkg != 'gcw_app') '`debugPrint`': RegExp(r'\bdebugPrint\b'),
  };
  for (var i = 0; i < lines.length; i++) {
    for (final rule in rules.entries) {
      if (rule.value.hasMatch(lines[i])) {
        out.add(
          Violation('ARCH-029', file, 'verbotene API ${rule.key}', i + 1),
        );
      }
    }
  }
  return out;
}

// ------------------------------------------- Views und Maler (ADR-0051)

final _appToolFile = RegExp(
  r'^gcw_app/lib/tools/([^/]+)/([^/]+)/(view|painter)\.dart$',
);

/// ARCH-033: `view.dart` und `painter.dart` eines Tools kommen **nur** über die
/// generierte Datei in die App, und dort immer `deferred` (Lazy Loading, NAV-016).
/// Handgeschriebene Dateien importieren sie nicht, auch nicht aus einem anderen
/// Tool-Ordner. Innerhalb des eigenen Tool-Ordners ist das erlaubt.
List<Violation> viewImportViolations(String file, String source) {
  if (packageOf(file) != 'gcw_app') return const [];
  final out = <Violation>[];
  final generated = file.endsWith('.g.dart');
  final ownFolder = file.startsWith('gcw_app/lib/tools/') && !generated
      ? file.substring(0, file.lastIndexOf('/'))
      : null;
  final text = stripComments(source);
  for (final d in directives(source)) {
    final target = resolveImport(file, d.uri);
    if (target == null || !_appToolFile.hasMatch(target)) continue;
    if (generated) {
      final statement =
          RegExp("import\\s+['\"]${RegExp.escape(d.uri)}['\"][^;]*;")
              .firstMatch(text)
              ?.group(0) ??
          '';
      if (!statement.contains(' deferred as ')) {
        out.add(
          Violation(
            'ARCH-033',
            file,
            'Import ohne `deferred as` (Start-Bundle): ${d.uri}',
            d.line,
          ),
        );
      }
    } else if (ownFolder == null ||
        target.substring(0, target.lastIndexOf('/')) != ownFolder) {
      out.add(
        Violation(
          'ARCH-033',
          file,
          'View/Maler nur über die generierte Datei importieren: ${d.uri}',
          d.line,
        ),
      );
    }
  }
  return out;
}

/// ARCH-034: Keine handgeschriebene Datei zählt mehrere Tools mit View oder
/// Maler auf (Tool-IDs als Zeichenketten): ab zwei verschiedenen ist es eine
/// Handregistrierung. Ausgenommen sind generierte Dateien und Tool-Ordner.
List<Violation> handListViolations(
  String file,
  String source,
  Set<String> ids,
) {
  if (file.endsWith('.g.dart') || file.contains('/lib/tools/')) return const [];
  final text = stripComments(source);
  final found = [
    for (final id in ids)
      if (text.contains("'$id'") || text.contains('"$id"')) id,
  ]..sort();
  return found.length < 2
      ? const []
      : [
          Violation(
            'ARCH-034',
            file,
            'zählt Tools mit View/Maler von Hand auf: ${found.join(', ')}',
          ),
        ];
}

/// IDs aus `customViewIds`/`symbolPainterIds` der generierten Datei.
Set<String> generatedViewIds(String generatedSource) => {
  for (final set in RegExp(
    r'(?:customViewIds|symbolPainterIds)\s*=\s*\{([^}]*)\}',
  ).allMatches(generatedSource))
    for (final id in RegExp(r"'([^']+)'").allMatches(set.group(1)!))
      id.group(1)!,
};
