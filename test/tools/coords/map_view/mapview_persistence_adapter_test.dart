import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/map_view/persistence/mapview_persistence_adapter.dart';
import 'package:gc_wizard/tools/coords/map_view/persistence/model.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/gcw_mapview.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_geometries.dart';
import 'package:latlong2/latlong.dart';
import 'package:prefs/prefs.dart';

void main() async {
  SharedPreferences.setMockInitialValues({});
  await Prefs.init();

  group('MapViewPersistenceAdapter:', () {
    late GCWMapView map;
    late MapViewPersistenceAdapter adapter;

    setUp(() async {
      mapViews = [];
      await Prefs.clear();
      map = GCWMapView(points: [], polylines: [], isEditable: true);
      adapter = MapViewPersistenceAdapter(map);
    });

    GCWMapPolyline line(List<GCWMapPoint> points) {
      var polyline = adapter.createMapPolyline();
      for (var point in points) {
        adapter.addMapPointIntoPolyline(point, polyline);
      }
      return polyline;
    }

    test('removing a line with points keeps points of other lines', () {
      var a = adapter.addMapPoint(const LatLng(1, 1));
      var b = adapter.addMapPoint(const LatLng(2, 2));
      var c = adapter.addMapPoint(const LatLng(3, 3));
      var first = line([a, b, a]);
      var second = line([b, c]);

      adapter.removeMapPolyline(first, removePoints: true);
      expect(map.points, [b, c]);
      expect(map.polylines, [second]);
      expect(second.points, [b, c]);
    });

    test('cleaning removes repeated points and too short lines', () {
      var a = adapter.addMapPoint(const LatLng(1, 1));
      var b = adapter.addMapPoint(const LatLng(2, 2));
      line([a]);
      var kept = line([a, a, b]);
      line([b, b]);

      adapter.cleanPolylines();
      expect(map.polylines, [kept]);
      expect(kept.points, [a, b]);
    });

    test('merged points keep their name', () {
      adapter.addMapPoint(const LatLng(1, 1));
      var named = adapter.addMapPoint(const LatLng(1.000001, 1));
      named.markerText = 'Name';

      adapter.mergePoints();
      expect(map.points.single.markerText, 'Name');
      expect(mapViews.last.points.single.name, 'Name');
    });
  });
}
