// Generator für Views und Maler (ADR-0051, BODY-012/014, ARCH-035, TEST-039).
//
// „Neues Tool mit View braucht nur den eigenen Ordner“: Der Test füttert den
// Generator mit einem **erfundenen** Tool-Ordner im Speicher, ohne Datei im
// Projekt, und prüft, dass genau die erwartete Zeile entsteht und sonst nichts.
import 'package:test/test.dart';

import '../tool/gen.dart';

String? _definitions(String category, String id) => switch ('$category/$id') {
  'demo/spiral' => 'const d = ToolDefinition(id: "spiral", body: CustomBody(',
  'demo/runes' =>
    'const d = ToolDefinition(id: "runes", body: SymbolTableBody(',
  'demo/plain' => 'const d = ToolDefinition(id: "plain", body: FormBody(',
  _ => null,
};

List<String> _problems(Map<String, String> app) => appToolProblems(
  parseAppToolFiles(app.keys),
  readApp: (p) => app[p]!,
  readDefinition: _definitions,
);

void main() {
  group('parseAppToolFiles', () {
    test('findet view.dart und painter.dart, sortiert, ohne generated/', () {
      final files = parseAppToolFiles([
        'symbols/runes/painter.dart',
        'generated/custom_views.g.dart',
        'demo/spiral/view.dart',
        'demo/spiral/helper.dart',
        'demo/spiral/src/util.dart',
      ]);
      expect(files, [
        (category: 'demo', id: 'spiral', isView: true),
        (category: 'symbols', id: 'runes', isView: false),
      ]);
    });

    test('falsche Tiefe wird gemeldet statt still ignoriert', () {
      final problems = _problems({'demo/spiral/ui/view.dart': 'createView()'});
      expect(problems.single, contains('gehört nach'));
      expect(problems.single, contains('BODY-012'));
    });
  });

  group('appToolProblems (ARCH-035)', () {
    test('gültige Ordner: keine Meldung', () {
      expect(
        _problems({
          'demo/spiral/view.dart': 'ToolViewBuilder createView() => x;',
          'demo/runes/painter.dart':
              'SymbolPainterBuilder createPainter() => x;',
        }),
        isEmpty,
      );
    });

    test('Ordner ohne Kern-Tool, falscher Body, fehlende Einstiegsfunktion', () {
      final problems = _problems({
        'demo/ghost/view.dart': 'createView()',
        'demo/plain/view.dart': 'createView()',
        'demo/runes/view.dart': 'createView()', // Maler-Tool, aber view.dart
        'demo/spiral/painter.dart':
            'createPainter()', // View-Tool, aber painter
        'demo/spiral/view.dart': '// kein Einstieg',
      }).join('\n');
      expect(problems, contains('demo/ghost/view.dart: kein Tool-Ordner'));
      expect(
        problems,
        contains('demo/plain/view.dart: die Definition nutzt kein CustomBody'),
      );
      expect(
        problems,
        contains('demo/runes/view.dart: die Definition nutzt kein CustomBody'),
      );
      expect(
        problems,
        contains(
          'demo/spiral/painter.dart: die Definition nutzt kein SymbolTableBody',
        ),
      );
      expect(
        problems,
        contains(
          'demo/spiral/view.dart: Top-Level-Funktion createView() fehlt',
        ),
      );
    });
  });

  group('renderCustomViews (T1: nur der eigene Ordner)', () {
    final base = parseAppToolFiles(['science/colors/view.dart']);

    test('ein neues Tool fügt genau seine Einträge hinzu, deferred', () {
      final before = renderCustomViews(base);
      final after = renderCustomViews([
        ...base,
        ...parseAppToolFiles([
          'demo/spiral/view.dart',
          'demo/runes/painter.dart',
        ]),
      ]);
      expect(before, contains("'colors'"));
      expect(before, isNot(contains('spiral')));
      expect(after, contains("import '../demo/spiral/view.dart' deferred as"));
      expect(
        after,
        contains("import '../demo/runes/painter.dart' deferred as"),
      );
      expect(after, contains("customViewIds = {'colors', 'spiral'}"));
      expect(after, contains("symbolPainterIds = {'runes'}"));
      expect(after, contains("case 'spiral':"));
      // Jeder Import eines Tool-Ordners ist deferred (ARCH-033, NAV-016).
      final imports = RegExp(
        r"import '\.\./\w+/\w+/(view|painter)\.dart'[^;]*;",
      ).allMatches(after).map((m) => m.group(0)!);
      expect(imports, hasLength(3));
      expect(imports.every((i) => i.contains(' deferred as ')), isTrue);
    });

    test('Symboltabelle: Ordner heißt wie die Tabelle, ID mit Vorsatz', () {
      final text = renderCustomViews(
        parseAppToolFiles(['symbol_tables/runes/painter.dart']),
      );
      expect(text, contains("import '../symbol_tables/runes/painter.dart'"));
      expect(text, contains("symbolPainterIds = {'symboltables_runes'}"));
      expect(text, contains("case 'symboltables_runes':"));
    });

    test('Ausgabe ist stabil: Reihenfolge der Eingabe ist egal', () {
      final a = renderCustomViews(
        parseAppToolFiles(['b/y/view.dart', 'a/x/view.dart']),
      );
      final b = renderCustomViews(
        parseAppToolFiles(['a/x/view.dart', 'b/y/view.dart']),
      );
      expect(a, b);
    });

    test('ohne Views: gültige leere Mengen', () {
      final text = renderCustomViews(const []);
      expect(text, contains('customViewIds = {}'));
      expect(text, contains('symbolPainterIds = {}'));
    });
  });
}
