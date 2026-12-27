
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/navigation/navigation_service.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/settings/widget/settings_general.dart';
import 'package:gc_wizard/application/theme/text_size.dart';
import 'package:gc_wizard/main.dart';
import 'package:gc_wizard/tools/games/bowling/widget/bowling.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/periodic_table/widget/periodic_table.dart';
import 'package:gc_wizard/tools/science_and_technology/physical_constants/widget/physical_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/resistor/resistor_colorcodecalculator/widget/resistor_colorcodecalculator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prefs/prefs.dart';

/// scales small fonts by 2, large fonts by 1.5
class _NonLinearTextScaler extends TextScaler {
  const _NonLinearTextScaler();

  @override
  double scale(double fontSize) => fontSize * (fontSize < 20 ? 2 : 1.5);

  @override
  double get textScaleFactor => 2;
}

void main() {
  group('text scaler', () {
    double scale(double system, GCWTextSize size) => gcwTextScaler(TextScaler.linear(system), size).scale(16) / 16;

    test('multiplies the system scale', () {
      expect(scale(1, GCWTextSize.small), 0.875);
      expect(scale(1, GCWTextSize.medium), 1.0);
      expect(scale(1, GCWTextSize.big), 1.25);
      expect(scale(2, GCWTextSize.small), 1.75);
      expect(scale(2, GCWTextSize.big), 2.5);
    });

    test('is limited to 0.8 - 3.0', () {
      expect(scale(0.85, GCWTextSize.small), closeTo(0.8, 1e-9));
      expect(scale(0.5, GCWTextSize.medium), closeTo(0.8, 1e-9));
      expect(scale(2.5, GCWTextSize.big), closeTo(3.0, 1e-9));
      expect(scale(3.5, GCWTextSize.medium), closeTo(3.0, 1e-9));
    });

    test('keeps non-linear system scaling', () {
      var scaler = gcwTextScaler(const _NonLinearTextScaler(), GCWTextSize.big);
      expect(scaler.scale(10), 25);
      expect(scaler.scale(40), 75);
    });

    test('equal inputs give equal scalers', () {
      expect(gcwTextScaler(const TextScaler.linear(1.3), GCWTextSize.big),
          gcwTextScaler(const TextScaler.linear(1.3), GCWTextSize.big));
    });
  });

  test('font sizes of older versions are mapped to the nearest step', () {
    var expected = {
      10.0: GCWTextSize.small,
      14.0: GCWTextSize.small,
      15.0: GCWTextSize.medium,
      16.0: GCWTextSize.medium,
      17.0: GCWTextSize.medium,
      18.0: GCWTextSize.big,
      20.0: GCWTextSize.big,
      30.0: GCWTextSize.big,
    };
    expected.forEach((fontSize, size) => expect(GCWTextSize.fromFontSize(fontSize), size, reason: '$fontSize'));
  });

  group('app', () {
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

    Future<void> pumpTool(WidgetTester tester, Widget tool) async {
      await tester.runAsync(() async {
        var appLanguage = AppLanguage();
        await appLanguage.fetchLocale();
        await tester.pumpWidget(App(appLanguage: appLanguage));
        for (var i = 0; i < 100 && find.byType(Scaffold).evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
        }
      });
      NavigationService.instance.navigationKey.currentState!.push(MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: SafeArea(child: SingleChildScrollView(primary: true, child: tool)))));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('segmented button stores the size and scales the app', (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpTool(tester, const GeneralSettings());
      await tester.tap(find.text('Theme')); // expands the card
      await tester.pumpAndSettle();
      double scale() => MediaQuery.textScalerOf(tester.element(find.byType(GeneralSettings))).scale(16) / 16;
      expect(scale(), closeTo(1.2, 1e-9));

      for (var entry in {'Big': (20.0, 1.5), 'Small': (14.0, 1.05), 'Medium': (16.0, 1.2)}.entries) {
        await tester.ensureVisible(find.text(entry.key));
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();

        expect(Prefs.getDouble(PREFERENCE_THEME_FONT_SIZE), entry.value.$1);
        expect(scale(), closeTo(entry.value.$2, 1e-9));
        expect(tester.widget<SegmentedButton<GCWTextSize>>(find.byType(SegmentedButton<GCWTextSize>)).selected.single,
            currentTextSize());
      }
    });

    for (var tool in <Widget>[
      const Bowling(),
      const PeriodicTable(),
      const PhysicalConstants(),
      const ResistorColorCodeCalculator()
    ]) {
      testWidgets('${tool.runtimeType} is laid out with big text', (tester) async {
        setTextSize(GCWTextSize.big);
        await pumpTool(tester, tool);
        expect(tester.takeException(), isNull);
        expect(find.byType(tool.runtimeType), findsOneWidget);
      });
    }

  });
}
