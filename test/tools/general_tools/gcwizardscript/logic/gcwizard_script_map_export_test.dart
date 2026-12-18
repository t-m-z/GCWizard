import 'dart:convert';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script_map_export.dart';
import 'package:latlong2/latlong.dart';
import 'package:xml/xml.dart';

Future<List<GCWizardScriptMapElement>> _elements() async {
  var output = await GCWizardScriptInterpretScript(
      'SCREEN(1)\nCOLOR(255, 0, 16)\nSTROKE(3)\nMAPDRAWPOINT(52.5, 13.4, "Final & <Cache>", 0, 16)\n'
      'MAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "Weg", 1, 16, 0)\nFILL(0)\nMAPDRAWCIRCLE(52.5, 13.4, 100, "Kreis", 16)\n'
      'MAPDRAWPOINT(52.4, 13.3, "U+1F3C1", 1, 16)\nMAPDRAWTEXT(52.55, 13.45, "Hier", 16)\nDIM P\nLISTADD(P, 52.0)\nLISTADD(P, 13.0)\nLISTADD(P, 52.0)\nLISTADD(P, 13.01)\n'
      'LISTADD(P, 52.01)\nLISTADD(P, 13.01)\nMAPDRAWPOLYLINE(P, "Route", 1, 16, 0)',
      '',
      const LatLng(0.0, 0.0),
      null);
  expect(output.ErrorMessage, '');
  return output.Graphic.mapElements;
}

void main() {
  group("gcwizard_script.map_export:", () {
    test('JSON', () async {
      var json = jsonDecode(exportGCWizardScriptMap(await _elements(), GCWizardScriptMapExportFormat.JSON));
      var elements = json['mapElements'] as List;
      expect(elements.map((e) => e['type']).toList(), ['POINT', 'LINE', 'CIRCLE', 'POINT', 'TEXT', 'POLYLINE']);
      expect(elements[0]['text'], 'Final & <Cache>');
      expect(elements[0]['color'], '#ff0010');
      expect(elements[0]['stroke'], 3.0);
      expect(elements[1]['coordinates'], [
        {'lat': 52.5, 'lon': 13.4},
        {'lat': 52.6, 'lon': 13.5}
      ]);
      expect(elements[1]['measure'], true);
      expect((elements[1]['length'] as num).round(), 13032);
      expect((elements[5]['coordinates'] as List).length, 3);
      expect((elements[5]['length'] as num).round(), 1799);
      expect(elements[0]['symbol'], 0);
      expect(elements[3]['symbol'], 1);
      expect(elements[3]['text'], '🏁');
      expect(elements[2]['center'], {'lat': 52.5, 'lon': 13.4});
      expect(elements[2]['radius'], 100.0);
      expect(elements[2]['fill'], false);
    });

    test('GeoJSON', () async {
      var json = jsonDecode(exportGCWizardScriptMap(await _elements(), GCWizardScriptMapExportFormat.GEOJSON));
      expect(json['type'], 'FeatureCollection');
      var features = json['features'] as List;
      expect(features.map((f) => f['geometry']['type']).toList(), ['Point', 'LineString', 'Polygon', 'Point', 'Point', 'LineString']);
      expect(features[0]['geometry']['coordinates'], [13.4, 52.5]);
      expect(features[0]['properties']['name'], 'Final & <Cache>');
      var ring = features[2]['geometry']['coordinates'][0] as List;
      expect(ring.length, 73);
      expect(ring.first, ring.last);
      expect(features[3]['properties']['symbol'], 1);
      expect(features[4]['properties']['type'], 'TEXT');
    });

    test('KML', () async {
      var kml = exportGCWizardScriptMap(await _elements(), GCWizardScriptMapExportFormat.KML);
      var document = XmlDocument.parse(kml);
      var placemarks = document.findAllElements('Placemark').toList();
      expect(placemarks.length, 6);
      expect(placemarks[0].getElement('name')!.innerText, 'Final & <Cache>');
      expect(placemarks[0].findAllElements('coordinates').first.innerText, '13.4,52.5,0');
      expect(document.findAllElements('LineStyle').first.getElement('color')!.innerText, 'ff1000ff');
      expect(placemarks[2].findAllElements('LinearRing').length, 1);
    });

    test('GPX', () async {
      var gpx = exportGCWizardScriptMap(await _elements(), GCWizardScriptMapExportFormat.GPX);
      var document = XmlDocument.parse(gpx);
      var waypoints = document.findAllElements('wpt').toList();
      expect(waypoints.map((w) => w.getElement('name')!.innerText).toList(), ['Final & <Cache>', '🏁', 'Hier']);
      expect(waypoints[0].getAttribute('lat'), '52.5');
      var tracks = document.findAllElements('trk').toList();
      expect(tracks.map((t) => t.getElement('name')!.innerText).toList(), ['Weg', 'Kreis', 'Route']);
      expect(tracks[0].findAllElements('trkpt').length, 2);
      expect(tracks[0].getElement('desc')!.innerText, '13032 m');
      expect(tracks[1].findAllElements('trkpt').length, 73);
    });
  });
}
