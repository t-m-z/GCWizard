// Info-Panel neben den Listen auf breiten Bildschirmen (ui:APP-107/108).
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';

final _panel = find.byKey(const ValueKey('tool_panel'));

Finder _row(String id) => find.byKey(ValueKey('tool.$id'));

Finder _inPanel(String key) =>
    find.descendant(of: _panel, matching: find.text(englishTexts[key]!));

/// Kryptografie auf breitem Bildschirm, gefiltert mit [query].
Future<AppServices> _start(
  WidgetTester tester, {
  String query = 'abaddon',
  Size size = const Size(1200, 900),
  String page = '/category/cryptography',
}) async {
  final services = await pumpApp(tester, size: size);
  await visit(tester, page);
  if (query.isNotEmpty) {
    await tester.enterText(find.byKey(const ValueKey('search')), query);
    await tester.pumpAndSettle();
  }
  return services;
}

void main() {
  testWidgets('zeigt den ersten Eintrag, dann den überfahrenen', (
    tester,
  ) async {
    await _start(tester, query: 'cipher');
    final rows = tester
        .widgetList(
          find.byWidgetPredicate(
            (w) => w is ListTile && '${w.key}'.contains('tool.'),
          ),
        )
        .map((w) => (w.key! as ValueKey<String>).value.substring(5))
        .toList();
    expect(_inPanel('tool.${rows.first}'), findsOneWidget);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(_row(rows[1])));
    await tester.pumpAndSettle();
    expect(_inPanel('tool.${rows[1]}'), findsOneWidget);

    // Neben der Liste bleibt der Eintrag stehen.
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(_inPanel('tool.${rows[1]}'), findsOneWidget);

    // Nicht mehr in der Liste: wieder der erste.
    await tester.enterText(find.byKey(const ValueKey('search')), 'abaddon');
    await tester.pumpAndSettle();
    expect(_inPanel('tool.abaddon'), findsOneWidget);
    expect(_inPanel('abaddon.description'), findsOneWidget);
    expect(_inPanel('abaddon.example'), findsOneWidget);
  });

  testWidgets('folgt dem Tastaturfokus', (tester) async {
    await _start(tester, query: 'cipher');
    String shown() => tester
        .widget<Text>(
          find
              .descendant(
                of: _panel,
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Text &&
                      w.style ==
                          Theme.of(tester.element(_panel)).textTheme.titleLarge,
                ),
              )
              .first,
        )
        .data!;
    final first = shown();
    for (var i = 0; i < 40 && shown() == first; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(shown(), isNot(first));
  });

  testWidgets('Stern und Öffnen', (tester) async {
    final services = await _start(tester);
    await tester.tap(find.byKey(const ValueKey('tool_panel.favorite')));
    await tester.pumpAndSettle();
    expect(services.favorites.contains('abaddon'), isTrue);
    await tester.tap(find.byKey(const ValueKey('tool_panel.open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('field:input')), findsOneWidget);
  });

  testWidgets('Rechtsklick öffnet das Menü der Zeile', (tester) async {
    await _start(tester);
    await tester.tap(_row('abaddon'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tool.menu.info')), findsOneWidget);
  });

  testWidgets('Umschalt+F10 öffnet das Menü der Zeile', (tester) async {
    await _start(tester);
    Focus.of(
      tester.element(
        find.descendant(
          of: _row('abaddon'),
          matching: find.text('Abaddon Code'),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tool.menu.info')), findsOneWidget);
  });

  testWidgets('zeigt auch Gruppen', (tester) async {
    await _start(tester, query: englishTexts['group.letter_codes']!);
    expect(_inPanel('group.letter_codes.description'), findsOneWidget);
  });

  testWidgets('fehlt schmal und bei Symboltabellen', (tester) async {
    await _start(tester, size: const Size(1000, 900));
    expect(_panel, findsNothing);
    await _start(tester, page: '/category/symbol_tables', query: '');
    expect(_panel, findsNothing);
  });
}
