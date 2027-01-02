// Kartenansicht: Listen, Karte ohne Netz (COMP-009), Speicher und Dateien.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/platform/map/flutter_map_surface.dart';
import 'package:gcw_app/platform/map/map_surface.dart';
import 'package:gcw_app/src/frame_data.dart' show lengthUnits;
import 'package:gcw_app/src/location_port.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/tools/coords/coords_openmap/lengths.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/fake_map_surface.dart';
import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String name) => find.byKey(ValueKey('coords_openmap.$name'));

final class _Location implements LocationPort {
  final controller = StreamController<LocationReading>();

  @override
  Stream<LocationReading> readings() => controller.stream;
}

void main() {
  late InMemoryKeyValueStore store;
  late List<MapMarker> markers;
  late List<MapPath> paths;
  late ValueChanged<Coordinate>? onTap, onLongPress;
  late List<FileValue> saved;

  setUp(() {
    store = InMemoryKeyValueStore();
    markers = [];
    paths = [];
    onTap = onLongPress = null;
    saved = [];
  });

  AppServices services({
    FileValue? file,
    LocationPort location = const UnwiredLocation(),
  }) => inMemoryServices(
    storage: store,
    location: location,
    filePicker: file == null ? null : FakeFilePicker(file),
    saveFile: (file) async {
      saved.add(file);
      return true;
    },
    mapSurface: FakeMapSurface(
      onBuild: (drawn, _) => markers = drawn,
      onGestures: (drawn, tap, longPress) {
        paths = drawn;
        onTap = tap;
        onLongPress = longPress;
      },
    ),
  );

  /// Die gespeicherte Karte.
  Future<MapDrawing?> stored() async {
    final raw = await store.readString('v1/tool_data/coords_openmap');
    if (raw == null) return null;
    return readDrawing((jsonDecode(raw) as Map<String, Object?>)['data']);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> paste(WidgetTester tester, String text) async {
    await tap(tester, _key('paste'));
    await tester.enterText(_key('text'), text);
    await tap(tester, _key('done'));
  }

  testWidgets('Zeichnen: Punkte, Linie, Verschieben, Löschen', (tester) async {
    await pumpTool(tester, 'coords_openmap', services: services());
    await tester.pumpAndSettle();
    expect(find.textContaining('No points yet'), findsOneWidget);
    await tap(tester, _key('open'));

    onLongPress!(const Coordinate(50, 8));
    await tester.pumpAndSettle();
    expect(markers, hasLength(1));
    expect(onTap, isNull, reason: 'Antippen setzt nur beim Zeichnen Punkte');

    // Linie: vorhandener Punkt, dann zwei neue Stellen.
    await tap(tester, _key('line_add'));
    await tap(tester, _key('pin.0'));
    onTap!(const Coordinate(51, 8));
    await tester.pumpAndSettle();
    onTap!(const Coordinate(51, 9));
    await tester.pumpAndSettle();
    expect(find.textContaining('map. '), findsOneWidget);
    await tap(tester, _key('line_done'));
    expect(paths.single.points.last, const Coordinate(51, 9));

    markers.first.onMove!(const Coordinate(50.5, 8), done: false);
    await tester.pumpAndSettle();
    expect(paths.single.points.first, const Coordinate(50.5, 8));
    expect((await stored())!.points.first.coordinate.latitude, 50);
    markers.first.onMove!(const Coordinate(50.25, 8), done: true);
    await tester.pumpAndSettle();
    expect((await stored())!.points.first.coordinate.latitude, 50.25);

    paths.single.onTap!();
    await tester.pumpAndSettle();
    expect(find.textContaining('Point 1 → Point 2'), findsOneWidget);
    await tap(tester, _key('action.delete'));
    await tap(tester, _key('keep_points'));
    expect(paths, isEmpty);

    await tap(tester, _key('pin.0'));
    await tap(tester, _key('action.delete'));
    expect(markers, hasLength(2));
    await tester.tap(find.byKey(const ValueKey('map.close')));
    await tester.pumpAndSettle();
    expect(find.text('Points (2)'), findsOneWidget);
    expect((await stored())!.points, hasLength(2));
  });

  test('Längen: Meter wechseln zu Kilometern, andere Einheiten bleiben', () {
    String text(double meters, String unit) =>
        lengthText(meters, lengthUnits.singleWhere((info) => info.key == unit));
    expect(text(999.5, 'meter'), '999.50 m');
    expect(text(12345.678, 'meter'), '12.346 km');
    expect(text(161, 'foot'), '528.22 ft');
    expect(text(161, 'mile'), '0.100 mi');
    expect(text(12345.678, 'foot'), '40504.19 ft');
  });

  testWidgets('Einheit aus den Einstellungen: Liste und neuer Kreis', (
    tester,
  ) async {
    final used = services();
    await store.writeString('v1/settings/length_unit', 'foot');
    await pumpApp(tester, services: used);
    await visit(tester, '/tool/coords_openmap');
    await paste(tester, 'N 52° 12.000 E 13° 10.000');
    await tap(tester, _key('point.0'));
    await tap(tester, find.byKey(const ValueKey('field:has_circle')));
    final radius = find.byKey(const ValueKey('field:radius'));
    String shown() => tester
        .widget<EditableText>(
          find.descendant(of: radius, matching: find.byType(EditableText)),
        )
        .controller
        .text;
    expect(shown(), '528.22');
    await tester.enterText(radius, '100');
    await tap(tester, _key('done'));
    expect(find.textContaining('Radius: 100.00 ft'), findsOneWidget);
    final exact = (await stored())!.points.single.radius!;
    expect(exact, closeTo(30.48, 1e-9));
    await tap(tester, _key('point.0'));
    expect(shown(), '100');
    await tap(tester, _key('done'));
    expect((await stored())!.points.single.radius, exact);
  });

  testWidgets('Punkt bearbeiten: Kreis, Farbe, Koordinate, Fehler', (
    tester,
  ) async {
    await pumpTool(tester, 'coords_openmap', services: services());
    await tester.pumpAndSettle();
    await paste(tester, 'N 52° 12.3456789 E 13° 10.000');
    final exact = (await stored())!.points.single.coordinate;
    await tap(tester, _key('point.0'));
    await tester.enterText(find.byKey(const ValueKey('field:name')), 'Ziel');
    await tap(tester, find.byKey(const ValueKey('field:has_circle')));
    await tester.enterText(find.byKey(const ValueKey('field:radius')), '0');
    await tap(tester, _key('done'));
    expect(find.text('The radius must be greater than 0.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field:radius')), '2,5');
    await tap(tester, _key('color.#F44336'));
    await tap(tester, find.byKey(const ValueKey('field:same_color')));
    await tester.enterText(_key('circle_color.hex'), '#102030');
    await tap(tester, _key('done'));

    final point = (await stored())!.points.single;
    expect(point.name, 'Ziel');
    expect(point.radius, 2.5);
    expect((point.color, point.circleColor), (0xF44336, 0x102030));
    expect(point.coordinate, exact, reason: 'nicht auf die Anzeige gerundet');
    expect(find.textContaining('Radius: 2.50 m'), findsOneWidget);

    await tap(tester, _key('point.0.delete'));
    expect(find.text('Points (1)'), findsNothing);
    await tap(tester, find.text('Undo'));
    expect((await stored())!.points.single.name, 'Ziel');
  });

  testWidgets('Karte aus einem Link ersetzt die eigene nicht von selbst', (
    tester,
  ) async {
    final own = writeDrawing(
      MapDrawing([DrawnPoint(const Coordinate(1, 2), name: 'Meins')]),
    );
    await store.writeString(
      'v1/tool_data/coords_openmap',
      '{"v":1,"data":$own}',
    );
    await pumpTool(
      tester,
      'coords_openmap',
      services: services(),
      values: {
        'content': writeDrawing(
          MapDrawing([DrawnPoint(const Coordinate(3, 4), name: 'Fremd')]),
        ),
      },
    );
    await tester.pumpAndSettle();
    expect(find.text('This map is not saved.'), findsOneWidget);
    await tap(tester, _key('point.0.delete'));
    await tap(tester, find.text('Undo'));
    expect((await stored())!.points.single.name, 'Meins');
    await tap(tester, _key('keep'));
    expect(
      [for (final point in (await stored())!.points) point.name],
      ['Meins', 'Fremd'],
    );
    expect(_key('foreign'), findsNothing);
  });

  testWidgets('Eigene Karte kommt beim Öffnen wieder; kaputte bleibt', (
    tester,
  ) async {
    await store.writeString(
      'v1/tool_data/coords_openmap',
      '{"v":1,"data":{"points":[{"lat":1,"lon":2,"name":"Meins"}]}}',
    );
    await pumpTool(tester, 'coords_openmap', services: services());
    await tester.pumpAndSettle();
    expect(find.text('Meins'), findsOneWidget);
    expect(_key('foreign'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await store.writeString('v1/tool_data/coords_openmap', 'kaputt');
    await pumpTool(tester, 'coords_openmap', services: services());
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be read'), findsOneWidget);
    await paste(tester, '1 2');
    expect(await store.readString('v1/tool_data/coords_openmap'), 'kaputt');
  });

  testWidgets('Datei öffnen und als GPX speichern', (tester) async {
    await pumpTool(
      tester,
      'coords_openmap',
      services: services(
        file: FileValue(
          'a.gpx',
          utf8.encode('<gpx><wpt lat="1" lon="2"><name>A</name></wpt></gpx>'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, _key('file'));
    expect(find.text('A'), findsOneWidget);
    await tap(tester, _key('export'));
    await tap(tester, find.text('GPX'));
    expect(saved.single.name, 'gcw_map.gpx');
    expect(readDrawingFile(saved.single)!.points.single.name, 'A');
  });

  testWidgets('Eigener Standort und seine Fehler', (tester) async {
    final location = _Location();
    await pumpTool(
      tester,
      'coords_openmap',
      services: services(location: location),
    );
    await tester.pumpAndSettle();
    await tap(tester, _key('open'));
    await tap(tester, _key('location'));
    location.controller.add((point: const Coordinate(50, 8), accuracy: 20));
    await tester.pumpAndSettle();
    expect(markers.single.centered, isTrue);
    expect(paths, hasLength(1));
    location.controller.addError(const LocationException(LocationProblem.off));
    await tester.pumpAndSettle();
    expect(markers, isEmpty);
    expect(find.textContaining('turned off'), findsOneWidget);
  });

  testWidgets('Unlesbarer Inhalt zeigt das Feld und den Weg zurück', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'coords_openmap',
      services: services(),
      values: {'content': 'nichts'},
    );
    await tester.pumpAndSettle();
    expect(find.text('nichts'), findsOneWidget);
    await tap(tester, _key('reset'));
    expect(_key('open'), findsOneWidget);
  });

  testWidgets('Echte Karte: Ziehen, Antippen und langes Drücken', (
    tester,
  ) async {
    final moves = <(Coordinate, bool)>[];
    var tapped = 0;
    final pressed = <Coordinate>[];
    final controller = MapSurfaceController();
    await tester.pumpWidget(
      MaterialApp(
        home: const FlutterMapSurface().build(
          markers: [
            MapMarker(
              key: const ValueKey('m'),
              coordinate: const Coordinate(50, 10),
              size: const Size(48, 48),
              onMove: (at, {required done}) => moves.add((at, done)),
              child: const ColoredBox(key: ValueKey('pin'), color: Colors.red),
            ),
          ],
          paths: [
            MapPath(
              const [Coordinate(49.99, 9.9), Coordinate(49.99, 10.1)],
              color: Colors.blue,
              onTap: () => tapped++,
            ),
          ],
          controller: controller,
          onLongPress: pressed.add,
        ),
      ),
    );
    await tester.pump();
    final center = controller.center!();
    await tester.drag(find.byKey(const ValueKey('pin')), const Offset(60, 0));
    await tester.pump();
    expect(moves.last.$2, isTrue);
    expect(moves.last.$1.latitude, closeTo(50, 1e-6));
    expect(moves.last.$1.longitude, greaterThan(10.001));
    expect(controller.center!(), center, reason: 'die Karte bleibt stehen');

    controller.moveTo!(const Coordinate(49.99, 10.05));
    await tester.pump();
    final middle = tester.getCenter(find.byType(MaterialApp));
    await tester.tapAt(middle);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tapped, 1);
    await tester.longPressAt(middle + const Offset(0, 120));
    await tester.pump(const Duration(milliseconds: 400));
    expect(pressed.single.longitude, closeTo(10.05, 1e-4));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Zeichnen auf der echten Karte', (tester) async {
    await pumpTool(
      tester,
      'coords_openmap',
      services: inMemoryServices(
        storage: store,
        mapSurface: const FlutterMapSurface(),
      ),
      values: {
        'content': writeDrawing(
          MapDrawing([
            DrawnPoint(const Coordinate(50, 8)),
            DrawnPoint(const Coordinate(50.1, 8.1), name: 'B'),
          ]),
        ),
      },
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_key('keep'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_key('open'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_key('line_add'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_key('pin.1'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(250, 300));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('km'), findsWidgets);
    await tester.tap(_key('line_done'));
    await tester.pump(const Duration(seconds: 1));
    await tester.longPress(_key('pin.0'));
    await tester.pump(const Duration(seconds: 1));
    expect(_key('action.edit'), findsOneWidget, reason: 'kein neuer Punkt');
    final drawing = (await stored())!;
    expect(drawing.points, hasLength(3));
    expect(drawing.lines.single.points, [drawing.points[1], drawing.points[2]]);
    await tester.pumpWidget(const SizedBox());
  });
}
