import 'dart:convert';

import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:latlong2/latlong.dart';

/// Export of the virtual map of the GC Wizard Script (MAPDRAWPOINT, MAPDRAWLINE, MAPDRAWCIRCLE, MAPDRAWTEXT)
enum GCWizardScriptMapExportFormat { JSON, GEOJSON, KML, GPX }

const Map<GCWizardScriptMapExportFormat, String> GCWizardScriptMapExportFileExtension = {
  GCWizardScriptMapExportFormat.JSON: 'json',
  GCWizardScriptMapExportFormat.GEOJSON: 'geojson',
  GCWizardScriptMapExportFormat.KML: 'kml',
  GCWizardScriptMapExportFormat.GPX: 'gpx',
};

String exportGCWizardScriptMap(List<GCWizardScriptMapElement> elements, GCWizardScriptMapExportFormat format) {
  switch (format) {
    case GCWizardScriptMapExportFormat.JSON:
      return _exportJson(elements);
    case GCWizardScriptMapExportFormat.GEOJSON:
      return _exportGeoJson(elements);
    case GCWizardScriptMapExportFormat.KML:
      return _exportKml(elements);
    case GCWizardScriptMapExportFormat.GPX:
      return _exportGpx(elements);
  }
}

String _typeName(GCWizardScriptMapElement element) {
  return element.type.toString().split('.').last;
}

List<int> _rgb(GCWizardScriptMapElement element) {
  var values = element.color.split(' ').map((value) => int.tryParse(value) ?? 0).toList();
  while (values.length < 3) {
    values.add(0);
  }
  return values.sublist(0, 3).map((value) => value.clamp(0, 255)).toList();
}

String _hex(int value) {
  return value.toRadixString(16).padLeft(2, '0');
}

/// #rrggbb
String _htmlColor(GCWizardScriptMapElement element) {
  var rgb = _rgb(element);
  return '#' + _hex(rgb[0]) + _hex(rgb[1]) + _hex(rgb[2]);
}

/// KML uses aabbggrr
String _kmlColor(GCWizardScriptMapElement element, {int alpha = 255}) {
  var rgb = _rgb(element);
  return _hex(alpha) + _hex(rgb[2]) + _hex(rgb[1]) + _hex(rgb[0]);
}

double _stroke(GCWizardScriptMapElement element) {
  return double.tryParse(element.stroke) ?? 1.0;
}

bool _isLine(GCWizardScriptMapElement element) {
  return element.type == GCWizardScriptMapElementType.LINE || element.type == GCWizardScriptMapElementType.POLYLINE;
}

bool _filled(GCWizardScriptMapElement element) {
  return element.fill != '0';
}

/// closed ring for polygons
List<LatLng> _ring(GCWizardScriptMapElement element) {
  if (element.coordinates.isEmpty) return [];
  return [...element.coordinates, element.coordinates.first];
}

/// length of a measured line, e.g. "1234 m"
String _lengthText(GCWizardScriptMapElement element, String prefix) {
  if (!_isLine(element) || !element.measure) return '';
  return prefix + element.length.round().toString() + ' m';
}

String _xml(String text) {
  return text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

String _exportJson(List<GCWizardScriptMapElement> elements) {
  var data = {
    'creator': 'GC Wizard Script',
    'mapElements': elements.map((element) {
      var entry = <String, Object?>{
        'type': _typeName(element),
        'text': element.label,
      };
      if (element.type == GCWizardScriptMapElementType.CIRCLE && element.center != null) {
        entry['center'] = {'lat': element.center!.latitude, 'lon': element.center!.longitude};
        entry['radius'] = element.radius;
      } else {
        entry['coordinates'] =
            element.coordinates.map((coord) => {'lat': coord.latitude, 'lon': coord.longitude}).toList();
      }
      if (element.type == GCWizardScriptMapElementType.POINT) entry['symbol'] = element.symbol;
      if (_isLine(element)) {
        entry['measure'] = element.measure;
        entry['orthodrome'] = element.orthodrome;
        entry['length'] = element.length;
      }
      entry['textsize'] = element.textSize;
      entry['color'] = _htmlColor(element);
      entry['stroke'] = _stroke(element);
      entry['fill'] = _filled(element);
      return entry;
    }).toList(),
  };
  return const JsonEncoder.withIndent('  ').convert(data);
}

/// GeoJSON (RFC 7946) with simplestyle properties
String _exportGeoJson(List<GCWizardScriptMapElement> elements) {
  List<double> position(LatLng coord) => [coord.longitude, coord.latitude];

  var features = elements.map((element) {
    Map<String, Object> geometry;
    var properties = <String, Object>{
      'type': _typeName(element),
      'name': element.label,
    };

    switch (element.type) {
      case GCWizardScriptMapElementType.POINT:
      case GCWizardScriptMapElementType.TEXT:
        geometry = {'type': 'Point', 'coordinates': position(element.coordinates.first)};
        properties['marker-color'] = _htmlColor(element);
        if (element.symbol != 0) properties['symbol'] = element.symbol;
        break;
      case GCWizardScriptMapElementType.LINE:
      case GCWizardScriptMapElementType.POLYLINE:
        geometry = {'type': 'LineString', 'coordinates': element.coordinates.map(position).toList()};
        properties['stroke'] = _htmlColor(element);
        properties['stroke-width'] = _stroke(element);
        properties['measure'] = element.measure;
        properties['length'] = element.length;
        break;
      case GCWizardScriptMapElementType.CIRCLE:
        geometry = {
          'type': 'Polygon',
          'coordinates': [_ring(element).map(position).toList()]
        };
        properties['stroke'] = _htmlColor(element);
        properties['stroke-width'] = _stroke(element);
        properties['fill'] = _htmlColor(element);
        properties['fill-opacity'] = _filled(element) ? 0.5 : 0.0;
        if (element.center != null) properties['center'] = position(element.center!);
        properties['radius'] = element.radius;
        break;
    }

    return {'type': 'Feature', 'geometry': geometry, 'properties': properties};
  }).toList();

  return const JsonEncoder.withIndent('  ').convert({'type': 'FeatureCollection', 'features': features});
}

String _exportKml(List<GCWizardScriptMapElement> elements) {
  String coordinates(List<LatLng> coords) =>
      coords.map((coord) => coord.longitude.toString() + ',' + coord.latitude.toString() + ',0').join(' ');

  var buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<kml xmlns="http://www.opengis.net/kml/2.2">');
  buffer.writeln('  <Document>');
  buffer.writeln('    <name>GC Wizard Script</name>');

  var i = 0;
  for (var element in elements) {
    var styleId = 'style' + i.toString();
    buffer.writeln('    <Style id="$styleId">');
    buffer.writeln('      <IconStyle><color>${_kmlColor(element)}</color></IconStyle>');
    buffer.writeln('      <LineStyle><color>${_kmlColor(element)}</color><width>${_stroke(element)}</width></LineStyle>');
    buffer.writeln(
        '      <PolyStyle><color>${_kmlColor(element, alpha: 0x80)}</color><fill>${_filled(element) ? 1 : 0}</fill></PolyStyle>');
    buffer.writeln('    </Style>');

    buffer.writeln('    <Placemark>');
    buffer.writeln('      <name>${_xml(element.label)}</name>');
    buffer.writeln('      <description>${_typeName(element)}${_lengthText(element, ', ')}</description>');
    buffer.writeln('      <styleUrl>#$styleId</styleUrl>');
    switch (element.type) {
      case GCWizardScriptMapElementType.POINT:
      case GCWizardScriptMapElementType.TEXT:
        buffer.writeln('      <Point><coordinates>${coordinates([element.coordinates.first])}</coordinates></Point>');
        break;
      case GCWizardScriptMapElementType.LINE:
      case GCWizardScriptMapElementType.POLYLINE:
        buffer.writeln('      <LineString><coordinates>${coordinates(element.coordinates)}</coordinates></LineString>');
        break;
      case GCWizardScriptMapElementType.CIRCLE:
        buffer.writeln('      <Polygon><outerBoundaryIs><LinearRing><coordinates>${coordinates(_ring(element))}'
            '</coordinates></LinearRing></outerBoundaryIs></Polygon>');
        break;
    }
    buffer.writeln('    </Placemark>');
    i++;
  }

  buffer.writeln('  </Document>');
  buffer.writeln('</kml>');
  return buffer.toString();
}

/// GPX 1.1: points and texts as waypoints, lines and circles as tracks
String _exportGpx(List<GCWizardScriptMapElement> elements) {
  var buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<gpx version="1.1" creator="GC Wizard Script" xmlns="http://www.topografix.com/GPX/1/1">');

  // GPX requires all waypoints before the tracks
  for (var element in elements.where((element) =>
      element.type == GCWizardScriptMapElementType.POINT || element.type == GCWizardScriptMapElementType.TEXT)) {
    var coord = element.coordinates.first;
    buffer.writeln('  <wpt lat="${coord.latitude}" lon="${coord.longitude}">');
    buffer.writeln('    <name>${_xml(element.label)}</name>');
    buffer.writeln('    <type>${_typeName(element)}</type>');
    buffer.writeln('  </wpt>');
  }

  for (var element in elements.where((element) =>
      _isLine(element) || element.type == GCWizardScriptMapElementType.CIRCLE)) {
    var coords = element.type == GCWizardScriptMapElementType.CIRCLE ? _ring(element) : element.coordinates;
    buffer.writeln('  <trk>');
    buffer.writeln('    <name>${_xml(element.label)}</name>');
    if (_isLine(element) && element.measure) {
      buffer.writeln('    <desc>${_lengthText(element, '')}</desc>');
    }
    buffer.writeln('    <type>${_typeName(element)}</type>');
    buffer.writeln('    <trkseg>');
    for (var coord in coords) {
      buffer.writeln('      <trkpt lat="${coord.latitude}" lon="${coord.longitude}"/>');
    }
    buffer.writeln('    </trkseg>');
    buffer.writeln('  </trk>');
  }

  buffer.writeln('</gpx>');
  return buffer.toString();
}
