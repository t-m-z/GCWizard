import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/_common/logic/gpx_kml_gpx_import.dart';
import 'package:gc_wizard/utils/file_utils/file_utils.dart';
import 'package:prefs/prefs.dart';

void main() async {
  SharedPreferences.setMockInitialValues({});
  await Prefs.init();

  group('Coordinates.gpxKmlImport:', () {
    // The points of the line are the same places as the waypoints.
    test('kml: points keep their names', () {
      var actual = parseCoordinatesFile('''
<kml><Document>
<Placemark><name>A</name><Point><coordinates>9.5,47.25</coordinates></Point></Placemark>
<Placemark><name>B</name><Point><coordinates>9.6,47.5</coordinates></Point></Placemark>
<Placemark><LineString><coordinates>9.5,47.25 9.6,47.5</coordinates></LineString></Placemark>
</Document></kml>''', FileType.KML)!;
      expect(actual.points.map((point) => point.name).toSet(), {'A', 'B'});
      expect(actual.polylines.length, 1);
    });

    test('gpx: points keep their names and colors', () {
      var actual = parseCoordinatesFile('''
<gpx>
<wpt lat="47.25" lon="9.5"><name>P1ABCDE</name></wpt>
<wpt lat="47.5" lon="9.6"><name>B</name></wpt>
<trk><trkseg><trkpt lat="47.25" lon="9.5"/><trkpt lat="47.5" lon="9.6"/><trkpt lat="47.25" lon="9.5"/></trkseg></trk>
</gpx>''', FileType.GPX)!;
      expect(actual.points.map((point) => point.name).toList(), ['P1ABCDE', 'B']);
      expect(actual.points.first.color, '#448AFF');
      expect(actual.polylines.length, 1);
    });
  });
}
