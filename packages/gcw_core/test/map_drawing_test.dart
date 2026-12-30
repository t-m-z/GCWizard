import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/domain/map_drawing/xml.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Zwei Punkte mit Kreis und Eigenheiten, eine Linie über drei Punkte.
MapDrawing _sample() {
  final a = DrawnPoint(
    const Coordinate(52.5, 13.4),
    name: 'Start <&> "1"',
    format: 'coords_dms',
    color: 0x4CAF50,
    radius: 161,
    circleColor: 0x2196F3,
  );
  final b = DrawnPoint(
    const Coordinate(52.6, 13.5),
    name: 'Ziel',
    movable: false,
    visible: false,
  );
  final c = DrawnPoint(const Coordinate(-0.0000001, 13.9));
  return MapDrawing(
    [a, b, c],
    [
      DrawnLine([a, b, c], color: 0x123456, course: Course.rhumbline),
    ],
  );
}

Uint8List _zip(Map<String, String> files) {
  final archive = Archive();
  for (final MapEntry(:key, :value) in files.entries) {
    archive.addFile(ArchiveFile.string(key, value));
  }
  return ZipEncoder().encodeBytes(archive);
}

String _gpx(String content) => '<?xml version="1.0"?><gpx>$content</gpx>';

void main() {
  group('Karte', () {
    test('Punkt löschen kürzt Linien und entfernt zu kurze', () {
      final drawing = _sample();
      final [a, b, _] = drawing.points;
      drawing.removePoint(b);
      expect(drawing.lines.single.points, hasLength(2));
      drawing.removePoint(a);
      expect(drawing.lines, isEmpty);
      expect(drawing.points, hasLength(1));
    });

    test('Linie mit Punkten löschen verschont Punkte anderer Linien', () {
      final drawing = _sample();
      final [a, b, c] = drawing.points;
      final other = DrawnLine([a, c]);
      drawing.lines.add(other);
      drawing.removeLine(drawing.lines.first, withPoints: true);
      expect(drawing.points, [a, c]);
      expect(drawing.lines, [other]);
      expect(b.name, 'Ziel');
    });

    test('Punkte unter 1,8 m werden einer, auch an der Datumsgrenze', () {
      final a = DrawnPoint(const Coordinate(0, 179.999995));
      final b = DrawnPoint(const Coordinate(0, -179.999995), name: 'B');
      final far = DrawnPoint(const Coordinate(0, -179.9999));
      final drawing = MapDrawing(
        [a, b, far],
        [
          DrawnLine([a, b, far]),
          DrawnLine([a, b]),
        ],
      );
      expect(drawing.mergeClose(), 1);
      expect(drawing.points, [a, far]);
      expect(a.name, 'B');
      expect(a.coordinate.longitude.abs(), closeTo(180, 1e-9));
      expect(drawing.lines.single.points, [a, far]);
    });

    test('Länge und Weg je nach Linienart', () {
      DrawnLine line(Course course) => DrawnLine([
        DrawnPoint(const Coordinate(50, 0)),
        DrawnPoint(const Coordinate(50, 90)),
      ], course: course);
      final short = line(Course.geodetic), long = line(Course.rhumbline);
      expect(short.length(), lessThan(long.length()));
      expect(long.sections().single.bearingAToB, closeTo(90, 1e-9));
      final path = short.path();
      expect(path.first, const Coordinate(50, 0));
      expect(path.last, const Coordinate(50, 90));
      expect(path[path.length ~/ 2].latitude, greaterThan(59));
    });
  });

  group('JSON', () {
    test('Schreiben und Lesen ändert nichts', () {
      final text = writeDrawing(_sample());
      expect(writeDrawing(readDrawingText(text)!), text);
      expect(jsonDecode(text), {
        'points': [
          {
            'uid': '1',
            'name': 'Start <&> "1"',
            'lat': 52.5,
            'lon': 13.4,
            'format': 'coords_dms',
            'color': '#4CAF50',
            'radius': 161,
            'sameColor': false,
            'circleColor': '#2196F3',
            'edit': true,
          },
          {
            'uid': '2',
            'name': 'Ziel',
            'lat': 52.6,
            'lon': 13.5,
            'visible': false,
            'color': '#000000',
          },
          {
            'uid': '3',
            'lat': -1e-7,
            'lon': 13.9,
            'color': '#000000',
            'edit': true,
          },
        ],
        'polylines': [
          {
            'uid': '4',
            'pointIDs': ['1', '2', '3'],
            'color': '#123456',
            'type': 'rhumb',
          },
        ],
      });
    });

    test('liest die langen Namen aus dem Speicher der alten App', () {
      final drawing = readDrawingText(
        '{"id":1,"name":"","points":[{"uuid":"a-b","name":null,"latitude":1.0,'
        '"longitude":2.0,"coordinateFormat":"coords_utm","isVisible":true,'
        '"color":"#FF0000","radius":5.0,"circleColorSameAsColor":true,'
        '"circleColor":"#00FF00","isEditable":false},{"uuid":"c","latitude":3,'
        '"longitude":4}],"polylines":[{"uuid":"d","pointUUIDs":["a-b","c"],'
        '"color":"#0000FF","type":"geodetic"}]}',
      )!;
      final point = drawing.points.first;
      expect(point.name, '');
      expect(point.format, 'coords_utm');
      expect((point.radius, point.circleColor), (5, null));
      expect(point.shownCircleColor, 0xFF0000);
      expect(point.movable, isFalse);
      expect(drawing.lines.single.points, drawing.points);
      expect(drawing.lines.single.color, 0x0000FF);
    });

    test('Link der alten App: gepackt und mit anderen Zeichen', () {
      final text = writeDrawing(_sample());
      final packed = base64
          .encode(const GZipEncoder().encodeBytes(utf8.encode(text)))
          .replaceAll('/', '_')
          .replaceAll('+', '-')
          .replaceAll('=', '~');
      for (final input in [
        packed,
        'https://gcwizard.net/#/coords_openmap?content=$packed',
        'https://x.y/#/coords_openmap?content=${Uri.encodeComponent(text)}',
      ]) {
        expect(writeDrawing(readDrawingText(input)!), text);
      }
    });

    test('Unlesbares und unmögliche Werte', () {
      for (final text in [
        '',
        'abc',
        'aGFsbG8=',
        '{',
        '{}',
        '[]',
        '1',
        '<a/>',
      ]) {
        expect(readDrawingText(text), isNull, reason: text);
      }
      expect(
        readDrawingText('{"points":[{"lat":91,"lon":0},{"lat":"x"},3]}')!
            .points,
        isEmpty,
      );
    });
  });

  group('GeoJSON', () {
    test('alle Formen, auch mit Höhe und verschachtelt', () {
      MapDrawing read(String text) => readDrawingText(text)!;
      final point = read(
        '{"type":"Feature","geometry":{"type":"Point","coordinates":'
        '[125.6,10.1,30]},"properties":{"name":"Dinagat"}}',
      ).points.single;
      expect(point.coordinate, const Coordinate(10.1, 125.6));
      expect(point.name, 'Dinagat');
      for (final (text, points, lines) in [
        ('{"type":"Point","coordinates":[100,0]}', 1, 0),
        ('{"type":"MultiPoint","coordinates":[[100,0],[101,1]]}', 2, 0),
        ('{"type":"LineString","coordinates":[[100,0],[101,1]]}', 2, 1),
        ('{"type":"Polygon","coordinates":[[[0,0],[1,0],[1,1],[0,0]]]}', 3, 1),
        (
          '{"type":"GeometryCollection","geometries":[{"type":"Point",'
              '"coordinates":[5,5]},{"type":"MultiPolygon","coordinates":'
              '[[[[0,0],[1,0],[1,1],[0,0]]],[[[5,5],[6,5],[6,6],[5,5]]]]}]}',
          6,
          2,
        ),
      ]) {
        final drawing = read(text);
        expect(drawing.points, hasLength(points), reason: text);
        expect(drawing.lines, hasLength(lines), reason: text);
      }
      expect(readDrawingText('{"type":"Unknown"}'), isNull);
    });
  });

  group('XML', () {
    test('Kommentare, CDATA, Zeichen und Vorsätze', () {
      final root = parseXml(
        '<?xml version="1.0"?><!DOCTYPE a [<!ENTITY x "y>">]>'
        '<a:gpx one=\'"1"\' x:two = "a &gt; b>">'
        '<!-- <b> --><b>&#65;&#x42; &amp;&foo;<![CDATA[<&>]]></b><c/></a:gpx>',
      )!;
      expect(root.name, 'gpx');
      expect(root.attributes, {'one': '"1"', 'two': 'a > b>'});
      expect(root.child('b')!.text, 'AB &&foo;<&>');
      expect(root.child('c')!.children, isEmpty);
    });

    test('unvollständig', () {
      for (final text in [
        '<a>',
        '<a><b></a>',
        '</a>',
        '<a',
        '<a/><b/>',
        '<a><!-- </a>',
        '< a/>',
      ]) {
        expect(parseXml(text), isNull, reason: text);
      }
    });
  });

  group('GPX und KML', () {
    for (final (name, write) in [
      ('GPX', (MapDrawing d) => writeGpx(d, title: 'x')),
      ('KML', writeKml),
      ('GeoJSON', writeGeoJson),
    ]) {
      test('$name: Punkte, Kreis und Linie kommen zurück', () {
        final before = _sample();
        final after = readDrawingText(write(before))!;
        expect(
          [for (final point in after.points) point.name],
          [for (final point in before.points) point.name],
        );
        for (final (i, point) in after.points.indexed) {
          expect(
            equalsCoordinate(point.coordinate, before.points[i].coordinate),
            isTrue,
          );
        }
        expect(after.points.first.radius, closeTo(161, 1e-3));
        expect(after.points[1].radius, isNull);
        expect(after.lines.single.points, after.points);
        if (name == 'KML') {
          expect(after.points.first.color, 0x4CAF50);
          expect(after.points.first.circleColor, 0x2196F3);
          expect(after.lines.single.color, 0x123456);
        }
      });
    }

    test('zwei gleich große Kreise bleiben bei ihren Punkten', () {
      final drawing = MapDrawing([
        for (final longitude in [0.0, 0.001, 179.9995])
          DrawnPoint(Coordinate(1, longitude), radius: 500),
      ]);
      final after = readDrawingText(writeKml(drawing))!;
      expect(after.lines, isEmpty);
      for (final point in after.points) {
        expect(point.radius, closeTo(500, 1e-3));
      }
    });

    test('geschlossene Linien ohne Mittelpunkt bleiben Linien', () {
      final points = [
        for (final c in circlePath(const Coordinate(10, 10), 100).skip(1))
          DrawnPoint(c),
      ];
      final drawing = MapDrawing(
        [DrawnPoint(const Coordinate(10, 10.0005)), ...points],
        [
          DrawnLine([...points, points.first]),
        ],
      );
      final after = readDrawingText(writeGpx(drawing, title: 'x'))!;
      expect(after.lines, hasLength(1));
      expect(after.points, hasLength(361));
      expect(after.points.first.radius, isNull);
    });

    test('GPX: Farben, Routen und kaputte Punkte', () {
      final drawing = readDrawingText(
        _gpx(
          '<wpt lat="1" lon="2"><name>P1ABCDE</name></wpt>'
          '<wpt lat="1.5" lon="2"><name>01ABCDE</name></wpt>'
          '<wpt lat="1.6" lon="2"><name>OC1234-01</name></wpt>'
          '<wpt lat="1.7" lon="2"><name/><desc>nur Text</desc></wpt>'
          '<wpt lat="x" lon="2"/><wpt lat="95" lon="2"/>'
          '<rte><name>r</name><rtept lat="3" lon="4"/><rtept lat="4" lon="4"/>'
          '</rte><trk><trkseg><trkpt lat="5" lon="5"/></trkseg></trk>',
        ),
      )!;
      expect(
        [for (final point in drawing.points.take(4)) point.color],
        [0x448AFF, 0x009688, 0x009688, 0],
      );
      expect(drawing.points[3].name, 'nur Text');
      expect(drawing.points, hasLength(7));
      expect(drawing.lines, hasLength(1));
    });

    test('KML: Ordner ohne Document, Stile direkt und über StyleMap', () {
      final drawing = readDrawingText('''
<kml xmlns="http://www.opengis.net/kml/2.2"><Folder>
<StyleMap id="m"><Pair><key>highlight</key><styleUrl>#h</styleUrl></Pair>
<Pair><key>normal</key><styleUrl>#n</styleUrl></Pair></StyleMap>
<Style id="n"><LineStyle><color>ff0000aa</color></LineStyle>
<IconStyle><color>ffbbccdd</color></IconStyle></Style>
<Placemark><name>A</name><styleUrl>#m</styleUrl>
<Point><coordinates> 9.5,47.25,100 </coordinates></Point></Placemark>
<Placemark><Style><LineStyle><color>7f00ff00</color></LineStyle></Style>
<MultiGeometry><LineString><coordinates>1,2 3,4,0
5e0,-6</coordinates></LineString><Polygon><outerBoundaryIs><LinearRing>
<coordinates>1,1 2,1 2,2 1,1</coordinates></LinearRing></outerBoundaryIs>
</Polygon></MultiGeometry></Placemark>
</Folder></kml>''')!;
      final point = drawing.points.first;
      expect(point.name, 'A');
      expect(point.coordinate, const Coordinate(47.25, 9.5));
      expect(point.color, 0xDDCCBB);
      expect(drawing.lines, hasLength(2));
      expect(drawing.lines.first.color, 0x00FF00);
      expect(drawing.lines.first.points, hasLength(3));
      expect(drawing.points, hasLength(7));
    });
  });

  group('Dateien', () {
    test('ZIP mit mehreren Karten, KMZ, UTF-16 und Latin-1', () {
      final zip = readDrawingFile(
        FileValue(
          'query.zip',
          _zip({
            'a.gpx': _gpx('<wpt lat="1" lon="2"><name>A</name></wpt>'),
            'a-wpts.gpx': _gpx('<wpt lat="3" lon="4"><name>B</name></wpt>'),
            'liesmich.txt': 'x',
          }),
        ),
      )!;
      expect([for (final p in zip.points) p.name], ['A', 'B']);
      expect(
        readDrawingFile(
          FileValue(
            'a.kmz',
            _zip({'files/x.png': 'x', 'doc.kml': writeKml(_sample())}),
          ),
        )!.points,
        hasLength(3),
      );
      final text = _gpx('<wpt lat="1" lon="2"><name>Höhle</name></wpt>');
      final utf16 = Uint8List.fromList([
        0xFF,
        0xFE,
        for (final unit in text.codeUnits) ...[unit & 0xFF, unit >> 8],
      ]);
      for (final bytes in [utf16, latin1.encode(text), utf8.encode(text)]) {
        expect(
          readDrawingFile(FileValue('a.gpx', bytes))!.points.single.name,
          'Höhle',
        );
      }
      expect(readDrawingFile(FileValue('a.gpx', Uint8List(3))), isNull);
      expect(readDrawingFile(FileValue('a.zip', _zip({'a.txt': '1'}))), isNull);
    });
  });

  group('Tool', () {
    test('listet Punkte und Linien', () async {
      final output = await runOk('coords_openmap', {
        'content': writeDrawing(_sample()),
      }) as SectionsOutput;
      final [points, lines] = output.sections;
      expect((points.output as TableOutput).rows.first, [
        '1',
        'Start <&> "1"',
        contains('52°'),
        '161.00',
      ]);
      expect((lines.output as TableOutput).rows.single.take(2), ['1', '1-2-3']);
    });

    test('Koordinaten je Zeile', () async {
      final output = await runOk('coords_openmap', {
        'content': 'N 52° 12.345 E 13° 10.000\n\n52.5 13.5',
      }) as SectionsOutput;
      expect((output.sections.single.output as TableOutput).rows, hasLength(2));
    });

    test('Fehler am Feld', () async {
      final error = await runErr('coords_openmap', {'content': 'nichts'});
      expect(error.code, 'error_coords_openmap_data');
      expect(error.fields['field'], 'content');
    });
  });
}
