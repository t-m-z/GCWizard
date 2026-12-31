// Beweist, dass der Generator nichts „vergessen“ kann (T1/T2, EXT-021, L10N-001).
//
// Vier Prüfungen:
//   1. Jeder Tool-Ordner mit `run.dart` steckt in `toolEntries` und in
//      `toolDefinitions` (gleiche IDs, gleiche Reihenfolge).
//   2. Jede Beitragsdatei `contrib/<punkt>.dart` wird eingebunden.
//   3. Jede englische Textquelle (`l10n/en.arb`, `common_en.arb`) steht im Katalog.
//   4. Jede Übersetzungsdatei `lib/l10n/app_<locale>.arb` steht im Katalog.
//
// Der Test liest Quelldateien und vergleicht mit der generierten API. Das ist
// bewusst grob: Er prüft die Kette Ordner → Generator → öffentliche API.
import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:test/test.dart';

void main() {
  final lib = Directory('lib').existsSync()
      ? Directory('lib')
      : Directory('gcw_core/lib');

  List<String> filesWithSuffix(String suffix) => lib
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where((path) => path.endsWith(suffix))
      .toList();

  String generated(String name) =>
      File('${lib.path}/$name').readAsStringSync().replaceAll(r'\', '/');

  Map<String, String> readArb(String path) {
    final decoded = jsonDecode(File(path).readAsStringSync()) as Map;
    return {
      for (final entry in decoded.entries)
        if (!entry.key.toString().startsWith('@'))
          entry.key.toString(): entry.value as String,
    };
  }

  test('jede Tool-Datei ist in Registry und Definitionsliste', () {
    final runs = filesWithSuffix('/run.dart');
    expect(
      toolEntries.length,
      runs.length,
      reason: 'Generator ausführen: dart run tool/gen.dart',
    );
    final ids = toolEntries.map((entry) => entry.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'IDs müssen eindeutig sein');
    expect(toolDefinitions.map((d) => d.id).toList(), [
      ...ids,
      ...symbolTableDefinitions.map((d) => d.id),
    ]);
  });

  test('jeder Symboltabellen-Ordner ist ein Tool ohne run.dart (TOOL-037)', () {
    final folders =
        Directory('${lib.path}/tools/symbol_tables')
            .listSync()
            .whereType<Directory>()
            .map((d) => d.path.replaceAll(r'\', '/').split('/').last)
            .where((name) => name != '_common')
            .toList()
          ..sort();
    expect(folders, isNotEmpty);
    expect(symbolTableDefinitions.map((d) => d.id), [
      for (final name in folders) 'symboltables_$name',
    ]);
    for (final d in symbolTableDefinitions) {
      expect(d.category, 'symbolTables');
      expect(d.server, ServerExposure.omitted);
      expect(d.body, isA<SymbolTableBody>());
    }
  });

  test('Aliase sind eindeutig und gültig (TOOL-003)', () {
    expect(aliasProblems(toolDefinitions), isEmpty);
  });

  const points = {
    'coordinate_formats': 'format_registry.g.dart',
    'unit_categories': 'unit_registry.g.dart',
    'constants': 'constant_registry.g.dart',
    'alphabets': 'alphabet_registry.g.dart',
  };
  for (final MapEntry(key: point, value: output) in points.entries) {
    test('jede Beitragsdatei „$point“ wird eingesammelt', () {
      final contributions = filesWithSuffix('/contrib/$point.dart');
      expect(contributions, isNotEmpty);
      final source = generated(output);
      for (final path in contributions) {
        final relative = path.substring(path.indexOf('lib/') + 4);
        expect(source, contains(relative), reason: 'fehlt in $output');
      }
    });
  }

  test('jede englische Textquelle steht im Katalog', () {
    final sources =
        filesWithSuffix('_en.arb') + filesWithSuffix('/l10n/en.arb');
    expect(sources, isNotEmpty);
    for (final path in sources) {
      for (final entry in readArb(path).entries) {
        expect(englishTexts[entry.key], entry.value, reason: '$path');
      }
    }
  });

  test('jede Gruppe hat eine Beschreibung (ui:APP-82)', () {
    expect(groupDescriptionKeys.keys, toolGroups(toolDefinitions).keys);
  });

  test('jedes Tool hat eine Beschreibung für die Listen (ui:APP-97)', () {
    expect([
      for (final tool in toolDefinitions)
        if (tool.descriptionKey == null) tool.id,
    ], isEmpty);
  });

  test('jeder Textschlüssel aus Definitionen und Beiträgen hat einen Text', () {
    final keys = <String>{
      for (final tool in toolDefinitions) ...[
        tool.titleKey,
        ?tool.descriptionKey,
        ?tool.exampleKey,
        ...tool.groups,
        ...tool.keywords, // Suchbegriffe sind ARB-Schlüssel (L10N-012)
        for (final field in tool.body.fields) ...[
          field.labelKey,
          ...switch (field.kind) {
            ChoiceFieldKind(:final options) ||
            MultiFieldKind(:final options) => options.map((o) => o.labelKey),
            _ => const <String>[],
          },
        ],
        if (tool.body case FamilyBody(:final members))
          ...members.map((m) => m.labelKey),
      ],
      for (final c in unitCategories) ...[
        c.labelKey,
        ...c.units.map((u) => u.labelKey),
      ],
      ...constants.map((c) => c.labelKey),
      ...alphabets.map((a) => a.labelKey),
      for (final f in coordinateFormats) ...[
        f.titleKey,
        ...f.parts.map((p) => p.labelKey),
        ...f.subtypes.map((s) => s.titleKey),
      ],
    };
    for (final key in keys) {
      expect(englishTexts, contains(key));
    }
  });

  test('jede Übersetzungsdatei steht im Katalog', () async {
    final translations = filesWithSuffix('.arb')
        .where((path) => path.contains('/l10n/app_'))
        .toList();
    expect(translations, isNotEmpty, reason: 'Prototyp: app_de.arb');
    for (final path in translations) {
      final locale = RegExp(r'app_([A-Za-z-]+)\.arb$').firstMatch(path)!;
      expect(supportedLocales, contains(locale.group(1)));
      final catalog = await loadTexts(locale.group(1)!);
      for (final entry in readArb(path).entries) {
        expect(catalog[entry.key], entry.value, reason: '$path ${entry.key}');
      }
    }
  });

  test('Übersetzungen haben dieselben Platzhalter wie das Original', () async {
    List<String> placeholders(String text) => [
      for (final match in RegExp(r'\{\w+\}').allMatches(text.toLowerCase()))
        match[0]!,
    ]..sort();
    expect(languages.keys, unorderedEquals(supportedLocales));
    for (final locale in supportedLocales) {
      for (final MapEntry(:key, :value) in (await loadTexts(locale)).entries) {
        expect(
          value.trim().isEmpty,
          englishTexts[key]!.trim().isEmpty,
          reason: '$locale $key',
        );
        expect(
          placeholders(value),
          placeholders(englishTexts[key]!),
          reason: '$locale $key',
        );
      }
    }
  });
}
