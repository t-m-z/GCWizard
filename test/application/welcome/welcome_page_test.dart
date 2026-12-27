import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/settings/widget/settings_general.dart';
import 'package:gc_wizard/application/welcome/widget/welcome_page.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prefs/prefs.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
        appName: 'GC Wizard', packageName: 'de.sts.gc_wizard', version: '1.0.0', buildNumber: '1', buildSignature: '');
    await GCWPackageInfo.init();
  });

  setUp(() async {
    // MainView closes the preferences when it is disposed, so every test needs its own init
    await Prefs.init();
    restoreAllDefaultPreferences();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.runAsync(() async {
      var appLanguage = AppLanguage();
      await appLanguage.fetchLocale();
      await tester.pumpWidget(App(appLanguage: appLanguage));
      // the language files are loaded with real async I/O
      for (var i = 0; i < 100 && find.byType(Scaffold).evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pump();
  }

  bool switchValue(WidgetTester tester) => tester.widget<Switch>(find.byType(Switch)).value;

  GCWSwitchPosition selectedProfile(WidgetTester tester) => tester
      .widget<SegmentedButton<GCWSwitchPosition>>(find.byType(SegmentedButton<GCWSwitchPosition>))
      .selected
      .single;

  testWidgets('shows texts, stores the switches and opens the main view', (tester) async {
    await pumpApp(tester);

    for (var text in [
      'Welcome to the GC Wizard',
      'Your profile:',
      'Rookie',
      'need hints and examples',
      'Experienced',
      'no hints, fast access to tools, history etc.',
      'Do not show again',
      'This can be changed in the settings',
      'Start',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(selectedProfile(tester), GCWSwitchPosition.left);
    expect(switchValue(tester), false);

    await tester.tap(find.text('Experienced'));
    await tester.pumpAndSettle();
    expect(selectedProfile(tester), GCWSwitchPosition.right);
    expect(Prefs.getString(PREFERENCE_WELCOME_PROFILE), WELCOME_PROFILE_EXPERIENCED);

    // the active profile stays selected
    await tester.tap(find.text('Experienced'));
    await tester.pumpAndSettle();
    expect(selectedProfile(tester), GCWSwitchPosition.right);

    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(switchValue(tester), true);
    expect(Prefs.getBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN), true);

    await tester.ensureVisible(find.text('Start'));
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // the replaced route is removed after the transition
    await tester.pump();
    expect(find.byType(WelcomePage), findsNothing);
    expect(find.byType(MainView), findsOneWidget);
  });

  testWidgets('profile switches descriptions and examples of the tool lists', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Experienced'));
    await tester.pumpAndSettle();
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS), false);
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES), false);

    await tester.tap(find.text('Rookie'));
    await tester.pumpAndSettle();
    expect(Prefs.getString(PREFERENCE_WELCOME_PROFILE), WELCOME_PROFILE_ROOKIE);
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS), true);
    expect(Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES), true);
  });

  testWidgets('profile can be changed in the general settings', (tester) async {
    await pumpApp(tester);
    Navigator.of(tester.element(find.byType(WelcomePage))).push(MaterialPageRoute<void>(
        builder: (context) => const Scaffold(body: SingleChildScrollView(child: GeneralSettings()))));
    await tester.pumpAndSettle();

    for (var card in ['Tool List', 'Welcome Page']) {
      await tester.ensureVisible(find.text(card));
      await tester.tap(find.text(card));
      await tester.pumpAndSettle();
    }

    bool? settingValue(String title) => tester
        .widgetList<GCWOnOffSwitch>(find.byType(GCWOnOffSwitch))
        .firstWhere((element) => element.title == title)
        .value;

    for (var (name, profile, hints) in [
      ('Experienced', WELCOME_PROFILE_EXPERIENCED, false),
      ('Rookie', WELCOME_PROFILE_ROOKIE, true),
    ]) {
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(Prefs.getString(PREFERENCE_WELCOME_PROFILE), profile);
      // the switches on the same page follow the profile
      expect(settingValue('Descriptions'), hints);
      expect(settingValue('Examples'), hints);
    }
  });

  testWidgets('is skipped if it should not be shown again', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    await pumpApp(tester);

    expect(find.byType(WelcomePage), findsNothing);
    expect(find.byType(MainView), findsOneWidget);
  });
}
