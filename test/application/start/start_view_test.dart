import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/start_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/main.dart';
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

  group('tool history', () {
    final time = DateTime(2026, 12, 27, 10);

    test('moves a tool to the top and keeps it only once', () {
      var history = <ToolHistoryEntry>[];
      for (var (index, id) in ['a', 'b', 'a'].indexed) {
        history = updatedToolHistory(history, id, time.add(Duration(minutes: index)));
      }

      expect(history.map((entry) => entry.toolId), ['a', 'b']);
      expect(history.first.lastUsed, time.add(const Duration(minutes: 2)));
    });

    test('is limited', () {
      var history = <ToolHistoryEntry>[];
      for (var i = 0; i < MAX_TOOL_HISTORY_ENTRIES + 5; i++) {
        history = updatedToolHistory(history, 'tool$i', time);
      }

      expect(history.length, MAX_TOOL_HISTORY_ENTRIES);
      expect(history.first.toolId, 'tool${MAX_TOOL_HISTORY_ENTRIES + 4}');
    });

    test('survives saving and ignores invalid entries', () {
      Prefs.setStringList(PREFERENCE_TOOL_HISTORY,
          ['no json', '{"id":"x"}', ToolHistoryEntry(toolId: 'a', lastUsed: time).toJson()]);

      final history = readToolHistory();
      expect(history.length, 1);
      expect(history.single.toolId, 'a');
      expect(history.single.lastUsed, time);
    });
  });

  test('frequency: most calls first, then by name, without unused tools', () {
    expect(toolIdsByFrequency({'c': 2, 'b': 2, 'a': 1, 'd': 0, 'e': 9}, (id) => id), ['e', 'b', 'c', 'a']);
  });

  testWidgets('start page shows the stored tools and records opened tools', (tester) async {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, true);
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, MAINVIEW_TAB_START);
    Prefs.setInt(PREFERENCE_START_COUNT_RECENT, 1);
    Prefs.setString(PREFERENCE_TOOL_COUNT, '{"Caesar_caesar":3,"Morse_morse":1}');
    Prefs.setStringList(PREFERENCE_TOOL_HISTORY, [
      ToolHistoryEntry(toolId: 'Caesar_caesar', lastUsed: DateTime.now()).toJson(),
      ToolHistoryEntry(toolId: 'Morse_morse', lastUsed: DateTime.now()).toJson(),
    ]);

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

    var startView = tester.widget<StartView>(find.byType(StartView));
    expect(startView.recentlyUsed.map((entry) => entry.tool.longId), ['Caesar_caesar']);
    expect(startView.frequentlyUsed.map((tool) => tool.longId), ['Caesar_caesar', 'Morse_morse']);

    // Morse is only in the block of the frequently used tools
    final morse = find.text(startView.frequentlyUsed.last.toolName!);
    await tester.ensureVisible(morse);
    await tester.tap(morse);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(readToolHistory().first.toolId, 'Morse_morse');
    expect(readToolCounts()['Morse_morse'], 2);
  });
}
