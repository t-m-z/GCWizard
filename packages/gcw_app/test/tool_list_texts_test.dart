// Beschreibung und Beispiel in den Toollisten (ui:APP-97, ui:ST-167/168).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/legacy_import.dart';
import 'package:gcw_app/src/profile.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tool_list_texts.dart';
import 'package:gcw_app/src/tool_tile.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

final _description = englishTexts['abaddon.description']!;
final _example = englishTexts['abaddon.example']!;

Future<AppServices> _favorites(WidgetTester tester, Profile profile) async {
  final services = inMemoryServices();
  await services.favorites.addAll({'abaddon', 'wherigo', 'morse'});
  await services.profile.setProfile(profile);
  await pumpApp(tester, services: services);
  await visit(tester, '/favorites');
  return services;
}

void main() {
  testWidgets('„Neu hier“: zwei Zeilen Beschreibung und das Beispiel', (
    tester,
  ) async {
    await _favorites(tester, Profile.newcomer);
    expect(tester.widget<Text>(find.text(_description)).maxLines, 2);
    expect(tester.widget<Text>(find.text(_example)).maxLines, 1);
    // Morse hat keine Beschreibung, dort steht die Kategorie.
    final morse = find.byWidgetPredicate(
      (w) => w is ToolTile && w.tool.id == 'morse',
    );
    expect(
      find.descendant(
        of: morse,
        matching: find.text(
          englishTexts[MainCategory.of(tester.widget<ToolTile>(morse).tool)!
              .titleKey]!,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('„Erfahren“: eine Zeile, kein Beispiel', (tester) async {
    await _favorites(tester, Profile.expert);
    expect(tester.widget<Text>(find.text(_description)).maxLines, 1);
    expect(find.text(_example), findsNothing);
  });

  testWidgets('Die Suche zeigt kein Beispiel', (tester) async {
    await _favorites(tester, Profile.newcomer);
    await visit(tester, '/search');
    await tester.enterText(find.byKey(const ValueKey('search')), 'abaddon');
    await tester.pumpAndSettle();
    expect(find.text(_description), findsWidgets);
    expect(find.text(_example), findsNothing);
  });

  testWidgets('Beide Schalter gehen dem Profil vor und bleiben', (
    tester,
  ) async {
    final services = await _favorites(tester, Profile.newcomer);
    await visit(tester, '/settings');
    for (final name in ['list_descriptions', 'list_examples']) {
      final toggle = find.byKey(ValueKey('settings.$name'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
    }
    await visit(tester, '/favorites');
    expect(find.text(_description), findsNothing);
    expect(find.text(_example), findsNothing);
    final stored = await ToolListTexts.load(services.storage);
    expect((stored.descriptions, stored.examples), (false, false));
  });

  test('Die alten Schalter kommen mit (ui:ST-167/168)', () async {
    final services = inMemoryServices();
    await importLegacyData(services, {
      'toollist_show_descriptions': false,
      'toollist_show_examples': true,
    }, replace: true);
    final texts = await ToolListTexts.load(services.storage);
    expect((texts.descriptions, texts.examples), (false, true));
  });

  test('Ohne eigene Wahl gilt die Vorgabe des Profils', () async {
    final none = await ToolListTexts.load(inMemoryServices().storage);
    expect(none.showsExamples(Profile.newcomer), isTrue);
    expect(none.showsExamples(Profile.expert), isFalse);
    expect(none.showsDescriptions(Profile.expert), isTrue);
    expect(
      const ToolListTexts(examples: true).forRow(Profile.expert).example,
      isTrue,
    );
  });
}
