import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/start_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/main_menu/main_menu.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/settings/widget/settings_saverestore.dart';
import 'package:gc_wizard/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prefs/prefs.dart';

Finder _menuText(String text) => find.descendant(of: find.byType(MainMenu), matching: find.text(text));

Future<void> _tapMenuText(WidgetTester tester, String text) async {
  await tester.ensureVisible(_menuText(text));
  await tester.pump();
  await tester.tap(_menuText(text));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _pumpMainMenu(WidgetTester tester) async {
  Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
  Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_START);

  await tester.runAsync(() async {
    var appLanguage = AppLanguage();
    await appLanguage.fetchLocale();
    await tester.pumpWidget(App(appLanguage: appLanguage));
    // the language files are loaded with real async I/O
    for (var i = 0; i < 100 && find.byType(StartView).evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    }
  });
  await tester.pump();

  await tester.tap(find.byIcon(Icons.menu));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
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

  test('hidden skins are no valid tabs', () {
    expect(visibleMainViewTabs(), containsAll([MAINVIEW_TAB_GCC, MAINVIEW_TAB_MOPSOS]));

    Prefs.setBool(PREFERENCE_SKIN_GCC, false);
    expect(validMainViewTab(MAINVIEW_TAB_GCC), MAINVIEW_TAB_TOOLS);
    expect(validMainViewTab(MAINVIEW_TAB_MOPSOS), MAINVIEW_TAB_MOPSOS);
  });

  testWidgets('expert mode switches the profile', (tester) async {
    await _pumpMainMenu(tester);

    await _tapMenuText(tester, 'Expert Mode');
    expect(Prefs.getString(PREFERENCE_WELCOME_PROFILE), WELCOME_PROFILE_EXPERIENCED);
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS), false);

    await _tapMenuText(tester, 'Expert Mode');
    expect(Prefs.getString(PREFERENCE_WELCOME_PROFILE), WELCOME_PROFILE_ROOKIE);
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS), true);
  });

  testWidgets('skins are shown and hidden in the navigation bar', (tester) async {
    int destinations() => tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations.length;

    await _pumpMainMenu(tester);
    expect(destinations(), 6);
    expect(_menuText('Skins'), findsNothing);

    await _tapMenuText(tester, 'Settings');
    await _tapMenuText(tester, 'Skins');
    await _tapMenuText(tester, 'GCC');
    expect(Prefs.getBool(PREFERENCE_SKIN_GCC), false);
    expect(destinations(), 5);

    await _tapMenuText(tester, 'Mopsos');
    expect(destinations(), 4);

    await _tapMenuText(tester, 'GCC');
    expect(destinations(), 5);
  });

  testWidgets('save and load opens the existing page', (tester) async {
    await _pumpMainMenu(tester);
    await _tapMenuText(tester, 'Save and Load');

    expect(find.byType(MainMenu), findsNothing);
    expect(find.byType(SaveRestoreSettings), findsOneWidget);
  });
}
