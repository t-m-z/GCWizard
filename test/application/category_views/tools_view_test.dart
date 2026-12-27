import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/category_views/all_tools_selection.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/selector_lists/rotation_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/symbol_table_selection.dart';
import 'package:gc_wizard/application/category_views/start_view.dart';
import 'package:gc_wizard/application/category_views/tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/widget/gcw_filtered_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolsearchfield.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/main.dart';
import 'package:gc_wizard/tools/symbol_tables/symbol_tables_examples_select/widget/symbol_tables_examples_select.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prefs/prefs.dart';

Future<void> _pumpToolsView(WidgetTester tester) async {
  await tester.runAsync(() async {
    var appLanguage = AppLanguage();
    await appLanguage.fetchLocale();
    await tester.pumpWidget(App(appLanguage: appLanguage));
    // the language files are loaded with real async I/O
    for (var i = 0; i < 100 && find.byType(ToolsView).evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    }
  });
  await tester.pump();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
        appName: 'GC Wizard', packageName: 'de.sts.gc_wizard', version: '1.0.0', buildNumber: '1', buildSignature: '');
    await GCWPackageInfo.init();
  });

  setUp(() async {
    await Prefs.init();
    restoreAllDefaultPreferences();
  });

  test('stored numbers of removed or unknown tabs lead to the tools page', () {
    expect(validMainViewTab(MAINVIEW_TAB_START), MAINVIEW_TAB_START);
    expect(validMainViewTab(MAINVIEW_TAB_FAVORITES), MAINVIEW_TAB_FAVORITES);
    expect(validMainViewTab(1), MAINVIEW_TAB_TOOLS); // former tab "All tools"
    expect(validMainViewTab(99), MAINVIEW_TAB_TOOLS);
  });

  test('section letters', () {
    expect(toolSectionLetter('Affine'), 'A');
    expect(toolSectionLetter('Übersicht'), 'U');
    expect(toolSectionLetter('7-Segment'), '#');
    expect(toolSectionLetter(null), '#');
  });

  testWidgets('tools page shows the categories and opens the list of all tools', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, 1);

    await _pumpToolsView(tester);

    final toolsView = tester.widget<ToolsView>(find.byType(ToolsView));
    expect(toolsView.categories.length, 9);
    expect(toolsView.categories.every((entry) => entry.toolCount > 0), true);
    expect(find.text(toolsView.categories.first.tool.toolName!), findsOneWidget);

    await tester.tap(find.textContaining('(A–Z)'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final allTools = tester.widget<AllToolsSelection>(find.byType(AllToolsSelection));
    expect(allTools.toolList.length, toolsView.allTools.length);
    expect(readToolHistory(), isEmpty); // the list itself is no tool

    final rows = find.byType(GCWToolRow);
    expect(rows, findsWidgets);

    final searchField = find.descendant(of: find.byType(AllToolsSelection), matching: find.byType(GCWTextField));
    await tester.enterText(searchField, 'caesar');
    await tester.pump();
    expect(rows, findsWidgets);
    expect(tester.widgetList<GCWToolRow>(rows).every((row) => row.tool.indexedSearchStrings.contains('caesar')), true);

    // neither used tools nor favorites with this name
    await tester.tap(find.byIcon(Icons.history));
    await tester.pump();
    expect(rows, findsNothing);

    // the navigation bar stays visible and leads back to the main view
    expect(find.byType(MainNavigationBar), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AllToolsSelection), findsNothing);
    expect(find.byType(StartView), findsOneWidget);
  });

  testWidgets('categories have a search field and only filter their own tools', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_TOOLS);
    Prefs.setStringList(PREFERENCE_FAVORITES, ['Caesar_caesar']);

    await _pumpToolsView(tester);

    final toolsView = tester.widget<ToolsView>(find.byType(ToolsView));
    final category = toolsView.categories.firstWhere((entry) => entry.tool.tool is SymbolTableSelection);
    final categoryRow = find.text(category.tool.toolName!);
    await tester.ensureVisible(categoryRow);
    await tester.tap(categoryRow);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GCWFilteredToolList), findsOneWidget);
    expect(find.byType(MainNavigationBar), findsOneWidget);
    expect(tester.widgetList<GCWToolRow>(find.byType(GCWToolRow)).first.tool.tool, isA<SymbolTableExamplesSelect>());

    // Caesar is a favorite, but no symbol table
    final list = find.byType(GCWFilteredToolList);
    await tester.tap(find.descendant(of: list, matching: find.byIcon(Icons.star)).first);
    await tester.pump();
    expect(find.byType(GCWToolRow), findsNothing);
  });

  testWidgets('lists within the categories are cards in alphabetical order', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_TOOLS);
    Prefs.setBool(PREFERENCE_TOOL_COUNT_SORT, true); // is not used here

    await _pumpToolsView(tester);

    openTool(tester.element(find.byType(ToolsView)), filterFirstTool(RotationSelection));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GCWToolCardList), findsOneWidget);
    final names = tester
        .widgetList<GCWToolRow>(find.byType(GCWToolRow))
        .map((row) => normalizedToolName(row.tool.toolName))
        .toList();
    expect(names.length, greaterThan(1));
    expect(names, [...names]..sort());

    // above the card and in the letter bar
    expect(find.text(toolSectionLetter(names.first)), findsNWidgets(2));
    expect(find.byType(GCWToolSearchField), findsNothing);
  });

  testWidgets('favorites are sorted by frequency, then by name, search results are displayed in blocks', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_TOOLS);
    Prefs.setStringList(PREFERENCE_FAVORITES, ['Atbash_atbash', 'Caesar_caesar', 'Morse_morse']);
    Prefs.setString(PREFERENCE_TOOL_COUNT, '{"Morse_morse":3}');

    await _pumpToolsView(tester);

    final rows = find.descendant(of: find.byType(GCWToolCardList), matching: find.byType(GCWToolRow));
    await tester.tap(find.descendant(of: find.byType(MainNavigationBar), matching: find.byIcon(Icons.star)));
    await tester.pump();
    expect(tester.widgetList<GCWToolRow>(rows).map((row) => row.tool.longId),
        ['Morse_morse', 'Atbash_atbash', 'Caesar_caesar']);

    await tester.enterText(find.byType(GCWToolSearchField), 'morse');
    await tester.pump();
    expect(rows, findsWidgets);
    expect(tester.widgetList<GCWToolRow>(rows).every((row) => row.tool.indexedSearchStrings.contains('morse')), true);
  });

  for (final showDescriptions in [true, false]) {
    testWidgets('descriptions of the categories follow the setting: $showDescriptions', (tester) async {
      Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
      Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_TOOLS);
      Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS, showDescriptions);

      await _pumpToolsView(tester);

      final toolsView = tester.widget<ToolsView>(find.byType(ToolsView));
      expect(find.text(toolsView.categories.first.tool.description!), showDescriptions ? findsOneWidget : findsNothing);
    });
  }
}
