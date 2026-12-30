// Ellipsoid: Vorgabe aus den Einstellungen und Feld im Tool.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tool_form.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

ToolForm _form(Map<String, Object?> initial, String standard) => ToolForm(
  toolDefinitions.firstWhere((d) => d.id == 'waypoint_projection'),
  initial: initial,
  defaultEllipsoid: standard,
);

bool _visible(ToolForm form) => form.visibleFields.contains(ellipsoidField);

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  test('Vorgabe nur für leere Formulare; Links rechnen überall gleich', () {
    final plain = _form({}, 'WGS84');
    expect(_visible(plain), isFalse);
    expect(plain.values(), isNot(contains('ellipsoid')));

    for (final initial in [
      <String, Object?>{},
      {'member': 'geodetic'},
    ]) {
      final own = _form(initial, 'Bessel 1841');
      expect(_visible(own), isTrue);
      expect(own.values()['ellipsoid'], 'Bessel 1841');
    }

    // Ein Link ohne Ellipsoid meint WGS84, sagt es aber sichtbar.
    final link = _form({'start': '1 2'}, 'Bessel 1841');
    expect(link.ellipsoid, Ellipsoid.wgs84);
    expect(_visible(link), isTrue);

    final other = _form({'ellipsoid': '6370000 / 300'}, 'WGS84');
    expect(_visible(other), isTrue);
    expect(other.ellipsoid.a, 6370000);
  });

  testWidgets('Eigene Werte in den Einstellungen gelten im Tool', (
    tester,
  ) async {
    final services = await pumpApp(tester, services: inMemoryServices());
    await visit(tester, '/settings');
    final field = find.descendant(
      of: _key('settings.ellipsoid'),
      matching: find.byType(DropdownButton<String>),
    );

    Future<void> choose(String label) async {
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      // Das Menü ist länger als der Schirm.
      await tester.ensureVisible(find.text(label).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await choose('Custom…');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('WGS84'), findsOneWidget);

    await choose('Custom…');
    await tester.enterText(_key('dialog.text'), '6370000');
    await tester.tap(_key('dialog.done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unknown ellipsoid'), findsOneWidget);
    await tester.enterText(_key('dialog.text'), '6370000/250.5');
    await tester.tap(_key('dialog.done'));
    await tester.pumpAndSettle();
    expect(
      await services.storage.readString('v1/settings/coord.ellipsoid'),
      '6370000 / 250.5',
    );

    await visit(tester, '/tool/coords_antipodes');
    expect(find.text('6370000 / 250.5'), findsOneWidget);
  });

  testWidgets('Untertyp und Längeneinheit aus den Einstellungen im Tool', (
    tester,
  ) async {
    final services = await pumpApp(tester, services: inMemoryServices());
    await visit(tester, '/settings');
    Future<void> choose(Finder field, String label) async {
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(label).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await choose(_key('settings.coordinate.format.coords_dmm'), 'Gauss-Krüger');
    await choose(
      _key('settings.coordinate.subtype.coords_gausskrueger'),
      'GK 4: Middle Germany',
    );
    await choose(_key('settings.length_unit'), 'Foot');
    expect(
      await services.storage.readString('v1/settings/coord.default_subtype'),
      'coords_gausskrueger_gk4',
    );
    expect(
      await services.storage.readString('v1/settings/length_unit'),
      'foot',
    );
    await visit(tester, '/tool/distance_bearing?member=geodetic');
    expect(find.text('GK 4: Middle Germany'), findsNWidgets(2));
    expect(find.textContaining('Foot (ft)'), findsOneWidget);
  });

  testWidgets('Die Karte misst mit der Vorgabe', (tester) async {
    final start = DrawnPoint(const Coordinate(0, 0));
    final end = DrawnPoint(const Coordinate(0, 1));
    final map = writeDrawing(
      MapDrawing(
        [start, end],
        [
          DrawnLine([start, end]),
        ],
      ),
    );
    for (final (ellipsoid, length) in [
      ('WGS84', '111.319 km'),
      ('Bessel 1841', '111.307 km'),
    ]) {
      final storage = InMemoryKeyValueStore();
      await storage.writeString('v1/settings/coord.ellipsoid', ellipsoid);
      await storage.writeString(
        'v1/tool_data/coords_openmap',
        '{"v":1,"data":$map}',
      );
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, services: inMemoryServices(storage: storage));
      await visit(tester, '/tool/coords_openmap');
      expect(find.textContaining(length), findsOneWidget, reason: ellipsoid);
    }
  });

  testWidgets('Ergebnis im Format UTM nutzt dasselbe Ellipsoid', (
    tester,
  ) async {
    await pumpApp(tester);
    await visit(
      tester,
      '/tool/coordinate_format?input=52.5%2013.4&format=coords_dec'
      '&ellipsoid=Bessel%201841',
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final choice = _key('result.format.coords_dmm');
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await tester.tap(find.text('UTM').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('391404.0164'), findsOneWidget);
  });
}
