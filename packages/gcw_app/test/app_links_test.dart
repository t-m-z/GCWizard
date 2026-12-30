// App Links (NAV-017/018, ui:WEB-10/12/13/21): Manifest und Verhalten der App,
// wenn das System ihr eine vollständige https-Adresse gibt.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/deeplink.dart';
import 'package:gcw_app/src/services.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';

const _link = 'https://gcwizard.net/tool/rotation_rot13?input=abc';

Finder _input(String text) => find.descendant(
  of: find.byKey(const ValueKey('field:input')),
  matching: find.text(text),
);

/// Die App startet durch einen Link, wie nach einem Tipp in einem Messenger.
Future<AppServices> _start(WidgetTester tester, String link) {
  tester.platformDispatcher.defaultRouteNameTestValue = link;
  addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  return pumpApp(tester);
}

void main() {
  test('Manifest: Filter für genau die Adressen der Teilen-Links', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final filter = RegExp(
      r'<intent-filter android:autoVerify="true">(.*?)</intent-filter>',
      dotAll: true,
    ).allMatches(manifest).single.group(1)!;
    expect(filter, contains('android.intent.action.VIEW'));
    expect(filter, contains('android.intent.category.DEFAULT'));
    expect(filter, contains('android.intent.category.BROWSABLE'));
    String data(String name) =>
        RegExp('android:$name="([^"]*)"').allMatches(filter).last.group(1)!;
    final shared = Uri.parse(
      buildToolLink('quadratic_equation', const {'a': 1}),
    );
    expect(shared.scheme, data('scheme'));
    expect(shared.host, data('host'));
    expect(shared.path, startsWith(data('pathPrefix')));
    // Der Rest bleibt, wie er war (ui:WEB-12).
    expect(manifest, contains('android.intent.category.LAUNCHER'));
    expect(manifest, contains('android:launchMode="singleTop"'));
    expect(
      manifest,
      matches(RegExp(r'flutter_deeplinking_enabled"\s+android:value="true"')),
    );
  });

  testWidgets('Start durch einen Link: Tool mit Eingabe', (tester) async {
    await _start(tester, _link);
    expect(locationOf(tester), '/tool/rotation_rot13?input=abc');
    expect(_input('abc'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/');
  });

  testWidgets('Link bei laufender App: kein Tab, offene Tabs bleiben', (
    tester,
  ) async {
    await pumpApp(tester);
    await visit(tester, '/tool/quadratic_equation');
    await tester.tap(find.byTooltip('Copy to new tab'));
    await tester.pumpAndSettle();
    await visit(tester, _link);
    expect(locationOf(tester), '/tool/rotation_rot13?input=abc');
    expect(_input('abc'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('nav.tabs.counter')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('alte ID und unbekanntes Tool', (tester) async {
    await _start(tester, 'https://gcwizard.net/tool/rot13?input=abc');
    expect(locationOf(tester), '/tool/rotation_rot13?input=abc');
    await visit(tester, 'https://gcwizard.net/tool/gibt_es_nicht');
    expect(locationOf(tester), '/404');
  });
}
