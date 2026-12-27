import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/category_views/links/link_view.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
    restoreAllDefaultPreferences();
  });

  testWidgets('a section shows its links only when it is opened', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: LinkView())));

    expect(find.byIcon(Icons.chevron_right), findsWidgets);
    expect(find.text('CyberChef'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_right).first);
    await tester.pump();
    expect(find.text('CyberChef'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    expect(find.text('CyberChef'), findsNothing);
  });
}
