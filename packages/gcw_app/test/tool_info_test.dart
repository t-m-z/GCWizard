// Info zu einem Tool und Beschreibung der Gruppen (ui:APP-82, 104, 109, 131–135).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_app/src/manual_link.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

const _sheet = ValueKey('tool_info_sheet');

Future<void> _open(
  WidgetTester tester,
  String id, {
  bool works = true,
  List<Uri>? opened,
  Size size = const Size(360, 800),
  double textScale = 1,
}) async {
  await pumpTool(
    tester,
    id,
    locale: 'de',
    services: inMemoryServices(
      openUrl: (url) async {
        opened?.add(url);
        return works;
      },
    ),
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.byKey(const ValueKey('tool_info')));
  await tester.pumpAndSettle();
}

Finder _inSheet(String text) => find.descendant(
  of: find.byKey(_sheet),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('Der Titel öffnet Beschreibung, Beispiel und Handbuch', (
    tester,
  ) async {
    final opened = <Uri>[];
    await _open(tester, 'abaddon', opened: opened);
    expect(_inSheet('Verschlüsselungen und Codes'), findsOneWidget);
    expect(_inSheet(tr('de', 'abaddon.description')), findsOneWidget);
    expect(_inSheet(tr('de', 'abaddon.example')), findsOneWidget);
    expect(_inSheet('/tools/abaddon'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tool_info_manual')));
    await tester.pumpAndSettle();
    expect(
      '${opened.single}',
      startsWith('https://blog.gcwizard.net/manual/de/search/abaddon'),
    );
  });

  testWidgets('Familie: Auswahl und Info nennen das Mitglied', (tester) async {
    await pumpTool(tester, 'numbersequence_nth', locale: 'de');
    final own = tr('de', 'member.numbersequence_factorial.description');
    final example = tr('de', 'member.numbersequence_factorial.example');
    expect(find.text(own), findsOneWidget);
    expect(find.text(example), findsNothing);
    await tester.tap(find.text(own));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tool_info')));
    await tester.pumpAndSettle();
    expect(_inSheet(own), findsOneWidget);
    expect(
      _inSheet(tr('de', 'numbersequence_nth.description')),
      findsOneWidget,
    );
    expect(_inSheet(example), findsOneWidget);
  });

  test('Mitglied ohne eigene Beschreibung zeigt die der Familie', () {
    final hashes = toolDefinitions.singleWhere((tool) => tool.id == 'hashes');
    final member = (hashes.body as FamilyBody).members.first.id;
    expect(textKeysOf(hashes, member), (
      description: hashes.descriptionKey,
      example: null,
    ));
  });

  testWidgets('Handbuch geht nicht auf: Hinweis mit Adresse', (tester) async {
    await _open(tester, 'abaddon', works: false);
    await tester.tap(find.byKey(const ValueKey('tool_info_manual')));
    await tester.pumpAndSettle();
    expect(find.text('Der Link konnte nicht geöffnet werden.'), findsOneWidget);
    expect(_inSheet('blog.gcwizard.net/manual/de'), findsOneWidget);
  });

  testWidgets('Breit ein Dialog', (tester) async {
    await _open(tester, 'abaddon', size: const Size(1200, 800));
    expect(
      find.ancestor(of: find.byKey(_sheet), matching: find.byType(Dialog)),
      findsOneWidget,
    );
  });

  testWidgets('Doppelte Schrift passt aufs kleine Handy', (tester) async {
    await _open(tester, 'symboltables_adlam', textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(_sheet), findsOneWidget);
  });

  testWidgets('„Info und Handbuch“ steht im Zeilenmenü', (tester) async {
    final services = inMemoryServices();
    await services.favorites.addAll({'abaddon'});
    await pumpApp(tester, services: services);
    await visit(tester, '/favorites');
    await tester.longPress(find.byKey(const ValueKey('tool.abaddon')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tool.menu.info')));
    await tester.pumpAndSettle();
    expect(find.byKey(_sheet), findsOneWidget);
  });

  testWidgets('Gruppen zeigen Beschreibung und Zahl der Tools', (tester) async {
    await pumpApp(tester);
    await visit(tester, '/category/cryptography');
    final group = find.byKey(const ValueKey('group.group.letter_codes'));
    await tester.enterText(
      find.byKey(const ValueKey('search')),
      englishTexts['group.letter_codes']!,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: group,
        matching: find.text(englishTexts['group.letter_codes.description']!),
      ),
      findsOneWidget,
    );
  });

  test('Suchwörter fürs Handbuch aus dem Titel', () {
    expect(
      [
        for (final title in [
          'Caesar Chiffre',
          'Enigma (Rotoren)',
          "D'ni",
          'ROT-13',
          'Code',
          'Zahlenfolgen: n-te Zahl',
        ])
          manualSearchWords(title),
      ],
      ['caesar', 'enigma rotoren', "d'ni", 'rot 13', 'code', 'zahlenfolgen'],
    );
  });

  test('Ohne Handbuch in der Sprache gilt Englisch', () {
    expect('${manualLink('fr', _tool('abaddon'))}', contains('/manual/en/'));
  });
}

ToolDefinition _tool(String id) =>
    toolDefinitions.singleWhere((tool) => tool.id == id);
