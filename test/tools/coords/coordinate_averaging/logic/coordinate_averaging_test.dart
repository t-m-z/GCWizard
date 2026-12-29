import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/coordinate_averaging/logic/coordinate_averaging.dart';
import 'package:latlong2/latlong.dart';
import 'package:prefs/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
  });

  group('CoordinateAveraging.addMeasurement:', () {
    var _inputsToExpected = [
      {'lons': [13.0, 14.0], 'expectedOutput': 13.5},
      {'lons': [179.9, -179.9, -179.7], 'expectedOutput': -179.9},
      {'lons': [-179.9, 179.9, 179.7], 'expectedOutput': 179.9},
    ];

    for (var elem in _inputsToExpected) {
      test('lons: ${elem['lons']}', () {
        var logic = CoordinateAveragingLogic();
        for (var lon in elem['lons'] as List<double>) {
          expect(logic.addMeasurement(LatLng(50, lon), 5), true);
        }
        expect(logic.averagedLocations.last.coord.longitude, closeTo(elem['expectedOutput'] as double, 1e-9));
      });
    }
  });
}
