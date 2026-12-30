// Koordinatenfeld, Koordinatenausgabe und Karte in der Oberfläche (UI-158…162,
// UI-218…221, COMP-004/006/009).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/platform/map/map_surface.dart';
import 'package:gcw_app/src/deeplink.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_map_surface.dart';
import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  String part(WidgetTester tester, String key) => tester
      .widget<TextField>(find.byKey(ValueKey('field:$key')))
      .controller!
      .text;

  group('Einfügen', () {
    Future<void> paste(WidgetTester tester, String text) async {
      mockSystemClipboard(tester);
      await Clipboard.setData(ClipboardData(text: text));
      await tester.tap(find.byKey(const ValueKey('paste:b')));
      await tester.pumpAndSettle();
    }

    testWidgets('erkennt das Format und setzt nur dieses Feld', (tester) async {
      await pumpTool(
        tester,
        'distance_bearing',
        values: {'member': 'geodetic'},
      );
      await paste(tester, '32 U 500000 5538630');
      expect(part(tester, 'b.lonZone'), '32');
      expect(part(tester, 'b.north'), startsWith('5538630.0'));
      expect(part(tester, 'a.latDeg'), isEmpty);
    });

    testWidgets('mehrere Treffer: der Nutzer wählt', (tester) async {
      await pumpTool(
        tester,
        'distance_bearing',
        values: {'member': 'geodetic'},
      );
      await paste(tester, '50.5 8.25');
      final dec = find.byKey(const ValueKey('paste.coords_dec'));
      if (dec.evaluate().isNotEmpty) {
        await tester.tap(dec);
        await tester.pumpAndSettle();
      }
      expect(part(tester, 'b'), '50.500 008.250');
    });

    testWidgets('nichts erkannt: Hinweis, Werte bleiben', (tester) async {
      await pumpTool(
        tester,
        'distance_bearing',
        values: {'member': 'geodetic', 'b': 'N 50 30.0 E 8 15.0'},
      );
      await paste(tester, 'kein Ort');
      expect(
        find.text('There is no coordinate in the clipboard.'),
        findsOneWidget,
      );
      expect(part(tester, 'b.latDeg'), '50');
    });
  });

  group('Wegpunktprojektion', () {
    const values = {
      'member': 'geodetic',
      'start': 'N 50 0.0 E 9 0.0',
      'distance': 1000,
      'bearing': 90,
    };

    testWidgets('Ergebnisformat wählen, Kopie in einer Zeile', (tester) async {
      final services = inMemoryServices();
      final system = mockSystemClipboard(tester);
      await pumpTool(
        tester,
        'waypoint_projection',
        values: values,
        services: services,
      );
      await run(tester);
      expect(find.textContaining("N 49° 59.9999"), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('result.format.coords_dmm')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTM').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('32 U 501000'), findsNothing);
      expect(find.textContaining('32 U 50099'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('gcw_copy')).first);
      await tester.pumpAndSettle();
      expect(system(), startsWith('32 U 50099'));
      expect(system(), isNot(contains('\n')));
    });

    testWidgets('mehrere Koordinaten als nummerierte Tabelle', (tester) async {
      final system = mockSystemClipboard(tester);
      var drawn = <MapMarker>[];
      await pumpTool(
        tester,
        'coords_segmentline',
        values: {
          'start': 'N 0 0.0 E 0 0.0',
          'end': 'N 0 0.0 E 3 0.0',
          'segments': 3,
        },
        services: inMemoryServices(
          mapSurface: FakeMapSurface(
            onBuild: (markers, lines) => drawn = markers,
            onCommand: (_) {},
          ),
        ),
      );
      await run(tester);
      expect(find.text('No.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('result.format.coords_dmm')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTM').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('31 N'), findsNWidgets(2));
      final copy = find.byKey(const ValueKey('gcw_copy')).at(1);
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(system()!.split('\n'), hasLength(2));

      final open = find.byKey(const ValueKey('result.map'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(drawn, hasLength(4));
      expect(find.text('Dividing point 2'), findsWidgets);
    });

    testWidgets('Karte öffnet erst auf Wunsch', (tester) async {
      var drawn = <MapMarker>[];
      var paths = <List<Coordinate>>[];
      final commands = <String>[];
      final opened = <Uri>[];
      final services = inMemoryServices(
        openUrl: (url) async {
          opened.add(url);
          return true;
        },
        mapSurface: FakeMapSurface(
          onBuild: (markers, lines) {
            drawn = markers;
            paths = lines;
          },
          onCommand: commands.add,
        ),
      );
      await pumpTool(
        tester,
        'waypoint_projection',
        values: values,
        services: services,
      );
      await run(tester);
      expect(drawn, isEmpty, reason: 'vorher keine Karte, keine Kacheln');

      final open = find.byKey(const ValueKey('result.map'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(drawn, hasLength(2));
      expect(paths.single, hasLength(3)); // 1000 m, alle 500 m ein Punkt
      expect(find.text('Destination'), findsWidgets);

      for (final key in ['map.zoom_in', 'map.zoom_out', 'map.fit']) {
        await tester.tap(find.byKey(ValueKey(key)));
      }
      expect(commands, ['in', 'out', 'fit']);
      await tester.tap(find.byKey(const ValueKey('map.attribution')));
      expect(opened.single.host, 'www.openstreetmap.org');

      await tester.tap(find.byKey(const ValueKey('map.close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map.attribution')), findsNothing);
    });

    testWidgets('Karte in die eigene übernehmen', (tester) async {
      await pumpApp(
        tester,
        services: inMemoryServices(mapSurface: const FakeMapSurface()),
      );
      await visit(
        tester,
        '/tool/${buildToolLink('waypoint_projection', values).split('/tool/').last}',
      );
      await tester.pumpAndSettle();
      await run(tester);
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key)).last;
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('result.map');
      await tap('map.keep');
      expect(find.byKey(const ValueKey('map.attribution')), findsNothing);
      expect(find.byKey(const ValueKey('view.coords_openmap')), findsOneWidget);
      expect(find.text('Destination'), findsOneWidget);
      // Erst der Nutzer entscheidet, ob sie in die gespeicherte kommt.
      expect(
        find.byKey(const ValueKey('coords_openmap.foreign')),
        findsOneWidget,
      );
      await tap('coords_openmap.keep');
      expect(
        find.byKey(const ValueKey('coords_openmap.foreign')),
        findsNothing,
      );
    });

    testWidgets('ohne Tabs kein Knopf zum Übernehmen', (tester) async {
      await pumpTool(
        tester,
        'waypoint_projection',
        values: values,
        services: inMemoryServices(mapSurface: const FakeMapSurface()),
      );
      await run(tester);
      final open = find.byKey(const ValueKey('result.map'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map.close')), findsOneWidget);
      expect(find.byKey(const ValueKey('map.keep')), findsNothing);
    });
  });
}
