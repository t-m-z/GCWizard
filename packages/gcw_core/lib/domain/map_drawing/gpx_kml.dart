/// GPX und KML lesen und schreiben. Kreise kennen beide nicht; sie stehen als
/// Linie in der Datei und werden beim Lesen wieder erkannt.
library;

import '../coordinates/geodesy.dart';
import 'map_drawing.dart';
import 'xml.dart';

/// Farben für Wegpunkte von Geocaches, wie in der alten App.
const _parkingColor = 0x448AFF;
const _stageColor = 0x009688;

/// `null`, wenn [source] weder GPX noch KML ist.
MapDrawing? readGpxOrKml(String source) {
  final root = parseXml(source);
  final drawing = switch (root?.name) {
    'gpx' => _readGpx(root!),
    'kml' => _readKml(root!),
    _ => null,
  };
  return drawing
    ?..restoreCircles()
    ..mergeEqual();
}

/// `null` bei fehlenden oder unmöglichen Werten.
Coordinate? readCoordinate(Object? latitude, Object? longitude) {
  double? number(Object? value) => switch (value) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s.trim()),
    _ => null,
  };
  final lat = number(latitude), lon = number(longitude);
  if (lat == null || lon == null || !lon.isFinite) return null;
  return lat.abs() <= 90 ? Coordinate(lat, normalizeLongitude(lon)) : null;
}

MapDrawing _readGpx(XmlNode root) {
  final drawing = MapDrawing();
  DrawnPoint? read(XmlNode node) {
    final coordinate = readCoordinate(
      node.attributes['lat'],
      node.attributes['lon'],
    );
    if (coordinate == null) return null;
    final name = node.child('name')?.text ?? '';
    if (name.isEmpty) {
      return DrawnPoint(coordinate, name: node.child('desc')?.text ?? '');
    }
    return DrawnPoint(
      coordinate,
      name: name,
      color: name.startsWith('P')
          ? _parkingColor
          // Kennungen von geocaching.com (01ABCDE) und Opencaching (OC1234-01).
          : name.startsWith(RegExp('[0-9]')) || name.contains(RegExp(r'-.{2}$'))
          ? _stageColor
          : drawnPointColor,
    );
  }

  for (final node in root.all({'wpt'})) {
    if (read(node) case final point?) drawing.points.add(point);
  }
  for (final node in root.all({'rte', 'trkseg'})) {
    _addLine(drawing, [
      for (final point in node.all({'rtept', 'trkpt'})) ?read(point),
    ]);
  }
  return drawing;
}

void _addLine(MapDrawing drawing, List<DrawnPoint> points, {int? color}) {
  drawing.points.addAll(points);
  if (points.length > 1) {
    drawing.lines.add(DrawnLine(points, color: color ?? drawnLineColor));
  }
}

final _kmlCoordinate = () {
  const number = r'([-+]?[\d.]+(?:[eE][-+]?\d+)?)';
  return RegExp('$number\\s*,\\s*$number(?:\\s*,\\s*$number)?');
}();

MapDrawing _readKml(XmlNode root) {
  final styles = <String, XmlNode>{
    for (final node in root.all({'Style', 'StyleMap'}))
      ?node.attributes['id']: node,
  };

  /// Die Farbe des Stils, zuerst die für [part] (`IconStyle`, `LineStyle`).
  int? color(XmlNode placemark, String part) {
    var style =
        placemark.child('Style') ??
        styles[placemark.child('styleUrl')?.text.split('#').last];
    if (style?.name == 'StyleMap') {
      final pairs = style!.children.where((node) => node.name == 'Pair');
      final pair = pairs.firstWhere(
        (node) => node.child('key')?.text == 'normal',
        orElse: () => pairs.firstOrNull ?? style!,
      );
      style =
          pair.child('Style') ??
          styles[pair.child('styleUrl')?.text.split('#').last];
    }
    if (style == null) return null;
    final text =
        style.child(part)?.child('color')?.text ??
        style.child('color')?.text ??
        '';
    // aabbggrr
    final value = text.length == 8 ? int.tryParse(text, radix: 16) : null;
    if (value == null) return null;
    return (value & 0xFF) << 16 | value & 0xFF00 | (value >> 16) & 0xFF;
  }

  final drawing = MapDrawing();
  for (final placemark in root.all({'Placemark'})) {
    var name = placemark.child('name')?.text ?? '';
    if (name.isEmpty) name = placemark.child('description')?.text ?? '';
    for (final shape in placemark.all({'Point', 'LineString', 'LinearRing'})) {
      final points = [
        for (final match in _kmlCoordinate.allMatches(
          shape.child('coordinates')?.text ?? '',
        ))
          if (readCoordinate(match[2], match[1]) case final coordinate?)
            DrawnPoint(coordinate, name: name),
      ];
      if (shape.name == 'Point') {
        for (final point in points) {
          point.color = color(placemark, 'IconStyle') ?? drawnPointColor;
        }
        drawing.points.addAll(points);
      } else {
        _addLine(drawing, points, color: color(placemark, 'LineStyle'));
      }
    }
  }
  return drawing;
}

/// Ohne `e`: `1e-7` verstehen nicht alle Programme.
String _number(double value) {
  final text = '$value';
  return text.contains('e') ? value.toStringAsFixed(12) : text;
}

const _header = '<?xml version="1.0" encoding="UTF-8"?>';

/// GPX 1.0 mit den Erweiterungen von Groundspeak und GSAK: Der erste Punkt ist
/// der Geocache, die übrigen sind seine Stationen. [title] benennt ihn, wenn er
/// keinen Namen hat.
String writeGpx(MapDrawing drawing, {required String title}) {
  final points = drawing.points;
  final cache = xmlEscape(
    points.isEmpty || points.first.name.isEmpty ? title : points.first.name,
  );
  final out = StringBuffer()
    ..writeln(_header)
    ..writeln(
      '<gpx version="1.0" creator="GC Wizard" '
      'xmlns="http://www.topografix.com/GPX/1/0" '
      'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
      'xmlns:groundspeak="http://www.groundspeak.com/cache/1/0/1" '
      'xmlns:gsak="http://www.gsak.net/xmlv1/6" '
      'xsi:schemaLocation="http://www.topografix.com/GPX/1/0 '
      'http://www.topografix.com/GPX/1/0/gpx.xsd '
      'http://www.groundspeak.com/cache/1/0/1 '
      'http://www.groundspeak.com/cache/1/0/1/cache.xsd '
      'http://www.gsak.net/xmlv1/6 http://www.gsak.net/xmlv1/6/gsak.xsd">',
    );
  String at(Coordinate c) =>
      'lat="${_number(c.latitude)}" lon="${_number(c.longitude)}"';

  for (final (i, point) in points.indexed) {
    final name = xmlEscape(point.name);
    out.writeln('  <wpt ${at(point.coordinate)}>');
    if (i == 0) {
      out
        ..writeln('    <name>$cache</name>')
        ..writeln('    <desc>$name</desc>')
        ..writeln('    <urlname>$cache</urlname>')
        ..writeln('    <sym>Geocache</sym>')
        ..writeln('    <type>Geocache|User defined cache</type>')
        ..writeln('    <groundspeak:cache>')
        ..writeln('      <groundspeak:name>$cache</groundspeak:name>')
        ..writeln('      <groundspeak:placed_by>You</groundspeak:placed_by>')
        ..writeln(
          '      <groundspeak:type>User defined cache</groundspeak:type>',
        )
        ..writeln(
          '      <groundspeak:container>Unknown</groundspeak:container>',
        )
        ..writeln('      <groundspeak:short_description html="False"/>')
        ..writeln('    </groundspeak:cache>');
    } else {
      if (name.isNotEmpty) out.writeln('    <name>$name</name>');
      out
        ..writeln('    <sym>Virtual Stage</sym>')
        ..writeln('    <type>Waypoint|Virtual Stage</type>')
        ..writeln('    <gsak:wptExtension>')
        ..writeln('      <gsak:Parent>$cache</gsak:Parent>')
        ..writeln('    </gsak:wptExtension>');
    }
    out.writeln('  </wpt>');
  }
  void track(String name, List<Coordinate> path) {
    out
      ..writeln('  <trk>')
      ..writeln('    <name>$name</name>')
      ..writeln('    <trkseg>');
    for (final c in path) {
      out.writeln('      <trkpt ${at(c)}/>');
    }
    out
      ..writeln('    </trkseg>')
      ..writeln('  </trk>');
  }

  for (final point in points) {
    if (point.radius case final radius?) {
      track('circle', circlePath(point.coordinate, radius));
    }
  }
  for (final line in drawing.lines) {
    track('line', [for (final point in line.points) point.coordinate]);
  }
  out.writeln('</gpx>');
  return out.toString();
}

String writeKml(MapDrawing drawing) {
  final circles = [
    for (final point in drawing.points)
      if (point.radius != null) point,
  ];
  final lineColors = {
    for (final point in circles) point.shownCircleColor,
    for (final line in drawing.lines) line.color,
  };
  String hex(int value) => value.toRadixString(16).padLeft(6, '0');

  /// aabbggrr
  String kmlColor(int color) =>
      'ff${hex((color & 0xFF) << 16 | color & 0xFF00 | color >> 16)}';

  final out = StringBuffer()
    ..writeln(_header)
    ..writeln('<kml xmlns="http://www.opengis.net/kml/2.2">')
    ..writeln('  <Document>')
    ..writeln('    <name>GC Wizard</name>');

  /// Der Umweg über `StyleMap` ist nur für die alte App nötig.
  void style(String id, String content) => out
    ..writeln('    <StyleMap id="$id">')
    ..writeln('      <Pair>')
    ..writeln('        <key>normal</key>')
    ..writeln('        <styleUrl>#$id-normal</styleUrl>')
    ..writeln('      </Pair>')
    ..writeln('    </StyleMap>')
    ..writeln('    <Style id="$id-normal">')
    ..writeln('      $content')
    ..writeln('    </Style>');

  for (final color in {for (final point in drawing.points) point.color}) {
    style(
      'point-${hex(color)}',
      '<IconStyle><color>${kmlColor(color)}</color><Icon><href>'
          'https://maps.google.com/mapfiles/kml/pal4/icon61.png'
          '</href></Icon></IconStyle>',
    );
  }
  for (final color in lineColors) {
    style(
      'line-${hex(color)}',
      '<LineStyle><color>${kmlColor(color)}</color><width>3</width></LineStyle>',
    );
  }

  String at(Coordinate c) => '${_number(c.longitude)},${_number(c.latitude)}';
  if (drawing.points.isNotEmpty) {
    out
      ..writeln('    <Folder>')
      ..writeln('      <name>Waypoints</name>');
    for (final point in drawing.points) {
      out.writeln('      <Placemark>');
      if (point.name.isNotEmpty) {
        out.writeln('        <name>${xmlEscape(point.name)}</name>');
      }
      out
        ..writeln('        <styleUrl>#point-${hex(point.color)}</styleUrl>')
        ..writeln(
          '        <Point><coordinates>${at(point.coordinate)}'
          '</coordinates></Point>',
        )
        ..writeln('      </Placemark>');
    }
    out.writeln('    </Folder>');
  }
  void line(List<Coordinate> path, int color) => out
    ..writeln('    <Placemark>')
    ..writeln('      <styleUrl>#line-${hex(color)}</styleUrl>')
    ..writeln('      <LineString>')
    ..writeln('        <tessellate>1</tessellate>')
    ..writeln('        <coordinates>')
    ..writeln([for (final c in path) '          ${at(c)}'].join('\n'))
    ..writeln('        </coordinates>')
    ..writeln('      </LineString>')
    ..writeln('    </Placemark>');

  for (final point in circles) {
    line(circlePath(point.coordinate, point.radius!), point.shownCircleColor);
  }
  for (final item in drawing.lines) {
    line([for (final point in item.points) point.coordinate], item.color);
  }
  out
    ..writeln('  </Document>')
    ..writeln('</kml>');
  return out.toString();
}
