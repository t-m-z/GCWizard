import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
    restoreAllDefaultPreferences();
  });

  testWidgets('content is shown and hidden by tapping the title', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: GCWExpandableCard(title: 'Title', child: Text('Content')))),
    ));
    expect(find.text('Content'), findsNothing);

    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Content'), findsOneWidget);

    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Content'), findsNothing);
  });
}
