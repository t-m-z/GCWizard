// Die App startet mit einem Link (NAV-004, NAV-005).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

Future<void> _start(WidgetTester tester, String path, String route) async {
  // Im Web meldet Flutter den Teil hinter `#` als Startroute.
  tester.platformDispatcher.defaultRouteNameTestValue = route;
  addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  setSurface(tester, const Size(500, 1500));
  await preloadViews(tester);
  await tester.pumpWidget(
    GcWizardApp(
      services: inMemoryServices(),
      startLink: Uri.parse('https://gcwizard.net$path'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('alter Hash-Link öffnet das Tool mit Eingabe', (tester) async {
    await _start(tester, '/#/rot13?input=Hello', '/rot13?input=Hello');
    expect(find.text('ROT-13'), findsWidgets);
    expect(find.text('Uryyb'), findsWidgets);
  });

  testWidgets('alter Link eines Familienmitglieds', (tester) async {
    const old = '/fibonacci_numbersequence_nth?index=10';
    await _start(tester, '/#$old', old);
    expect(find.text('55'), findsWidgets);
  });

  testWidgets('unbekannte ID: Startseite, kein Fehlerdialog', (tester) async {
    await _start(tester, '/#/gibt_es_nicht', '/gibt_es_nicht');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Search tools'), findsOneWidget);
  });
}
