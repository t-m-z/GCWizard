// Adresse der App lesen und von außen ändern, wie es der Browser tut.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:material_ui/material_ui.dart';

/// Was in der Browserzeile steht.
String locationOf(WidgetTester tester) =>
    '${Router.of(navigatorKey.currentContext!).routeInformationProvider!.value.uri}';

/// Neue Adresse von außen: Link, Zurück oder Vorwärts im Browser.
Future<void> visit(WidgetTester tester, String location) async {
  await tester.binding.handlePushRoute(location);
  await tester.pumpAndSettle();
}
