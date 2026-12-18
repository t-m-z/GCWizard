import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:latlong2/latlong.dart';

Future<GCWizardScriptOutput> _run(String code) {
  return GCWizardScriptInterpretScript(code, '', const LatLng(0.0, 0.0), null);
}

void main() {
  group("gcwizard_script.mapdraw.errors:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'code': 'MAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(10)', 'error': 'gcwizard_script_invalidscreen'},
      {'code': 'SCREEN(1)\nMAPDRAW(10)', 'error': 'gcwizard_script_map_empty'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(20)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(-1)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(10.5)', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(95.0, 13.4, "", 0, 16)', 'error': 'gcwizard_script_invalid_lat'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52.5, 190.0, "", 0, 16)', 'error': 'gcwizard_script_invalid_lon'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT("52.5", 13.4, "", 0, 16)', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, "")', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
      {'code': 'SCREEN(1)\nMAPDRAWCIRCLE(52.5, 13.4, -10, "", 16)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "", 0, 16)\nMAPDRAW(10)', 'error': ''},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13)', 'error': 'gcwizard_script_unbalanced_parentheses'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", "ja", 16, 0)', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWPOLYLINE(52, "", 0, 16, 0)', 'error': 'gcwizard_script_invalid_list'},
      {'code': 'SCREEN(1)\nDIM P\nLISTADD(P, 52)\nLISTADD(P, 13)\nMAPDRAWPOLYLINE(P, "", 0, 16, 0)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nDIM P\nLISTADD(P, 52)\nLISTADD(P, 13)\nLISTADD(P, 52)\nMAPDRAWPOLYLINE(P, "", 0, 16, 0)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nDIM P\nLISTADD(P, 52)\nLISTADD(P, 13)\nLISTADD(P, 95)\nLISTADD(P, 13)\nMAPDRAWPOLYLINE(P, "", 0, 16, 0)', 'error': 'gcwizard_script_invalid_lat'},
      {'code': 'SCREEN(1)\nDIM P\nLISTADD(P, 52)\nLISTADD(P, 13)\nLISTADD(P, "x")\nLISTADD(P, 13)\nMAPDRAWPOLYLINE(P, "", 0, 16, 0)', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "U+110000", 1, 16)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "", 1, 16)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "x", "1", 16)', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, -1, 2, 16)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "Haus", 2, 16)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWTEXT(52, 13, "x", 0)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWTEXT(52, 13, "x", 501)', 'error': 'gcwizard_script_data_outofrange'},
      {'code': 'SCREEN(1)\nMAPDRAWTEXT(52, 13, "x", "16")', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", 0)', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", 0, 16, 1, 1)', 'error': 'gcwizard_script_unbalanced_parentheses'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", 0, 16)', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
      {'code': 'SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", 0, 16, "ja")', 'error': 'gcwizard_script_casting_error'},
      {'code': 'SCREEN(1)\nMAPDRAWTEXT(52, 13)', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
      {'code': 'SCREEN(1)\nMAPDRAWTEXT(52, 13, "Start", 16)\nMAPDRAW(10)', 'error': ''},
      {'code': 'SCREEN(1)\nMAPDRAWCIRCLE(52, 13, 100)', 'error': 'gcwizard_script_unbalanced_parentheses'},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, 4711, 0, 16)\nMAPDRAW(10)', 'error': ''},
      {'code': 'SCREEN(1)\nMAPDRAWPOINT(52, 13, "", 0, 16)\nMAPDRAWCLEAR()\nMAPDRAW(10)', 'error': 'gcwizard_script_map_empty'},
    ];

    for (var elem in _inputsToExpected) {
      test('code: ${elem['code']}', () async {
        var _actual = await _run(elem['code'] as String);
        expect(_actual.ErrorMessage, elem['error']);
      });
    }
  });

  group("gcwizard_script.mapdraw.commands:", () {
    test('point is centered, tiles cover the canvas', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      var tiles = graphics.where((command) => command.startsWith('MAPTILE ')).toList();
      expect(tiles.length, 48); // 8 x 6 tiles for 1920 x 1080
      expect(tiles.first, 'MAPTILE 10 546 333 -93.58 -207.41');
      expect(graphics.contains('CIRCLE 960.00 540.00 4.00'), true);
      expect(graphics.contains('MAPATTRIBUTION'), true);
      // tiles are drawn before the elements
      expect(graphics.lastIndexOf(tiles.last) < graphics.indexOf('CIRCLE 960.00 540.00 4.00'), true);
    });

    test('line with automatic zoom', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.6, 13.5, "", 0, 16, 0)\nMAPDRAW(0)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.firstWhere((command) => command.startsWith('MAPTILE ')).split(' ')[1], '13');
      expect(graphics.contains('LINE 668.73 1019.01 1251.27 60.99'), true);
    });

    test('circle is drawn as polygon with the current style', () async {
      var _actual = await _run('SCREEN(1)\nCOLOR(255, 0, 0)\nSTROKE(3)\nFILL(0)\nMAPDRAWCIRCLE(52.5, 13.4, 1000, "", 16)\nCOLOR(0, 0, 255)\nMAPDRAW(0)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.firstWhere((command) => command.startsWith('MAPTILE ')).split(' ')[1], '15');

      var polygonIndex = graphics.indexWhere((command) => command.startsWith('POLYGON '));
      expect(graphics[polygonIndex].split(' ').length, 1 + 2 * 72);
      expect(graphics.sublist(polygonIndex - 3, polygonIndex), ['COLOR 255 0 0', 'STROKE 3', 'FILL 0']);

      // current style is restored after the map
      expect(graphics.sublist(graphics.length - 3), ['COLOR 0 0 255', 'STROKE 3', 'FILL 0']);
    });

    test('labels are drawn after all elements in the color of the element', () async {
      var _actual = await _run('SCREEN(1)\nCOLOR(255, 0, 0)\nMAPDRAWPOINT(52.5, 13.4, "Final Cache", 0, 16)\n'
          'COLOR(0, 128, 0)\nMAPDRAWLINE(52.5, 13.4, 52.5, 13.4, "Weg", 0, 16, 0)\nMAPDRAWCIRCLE(52.5, 13.4, 0, "", 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      var texts = graphics.where((command) => command.startsWith('TEXT ')).toList();
      expect(texts, ['TEXT Final⟳Cache 967.00 532.00 16.00', 'TEXT Weg 963.00 517.80 16.00']);
      expect(graphics[graphics.indexOf(texts[0]) - 1], 'COLOR 255 0 0');
      expect(graphics[graphics.indexOf(texts[1]) - 1], 'COLOR 0 128 0');
      expect(graphics.indexOf(texts[0]) > graphics.indexWhere((command) => command.startsWith('POLYGON ')), true);
    });

    test('MAPDRAWLINE with measure shows the length as second line', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWLINE(52.5, 13.4, 52.5, 13.4, "Weg", 0, 16, 0)\n'
          'MAPDRAWLINE(52.0, 13.0, 52.0, 13.01, "Strecke 1", 1, 16, 0)\nMAPDRAWLINE(52.0, 13.0, 52.01, 13.0, "", 1, 16, 0)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var texts = _actual.Graphic.graphics.where((command) => command.startsWith('TEXT ')).map((command) => command.split(' ')[1]).toList();
      expect(texts, ['Weg', 'Strecke⟳1\n687⟳m', '1113⟳m']);
    });

    test('MAPDRAWPOLYLINE with flat list', () async {
      var _actual = await _run('SCREEN(1)\nDIM P\nLISTADD(P, 52.0)\nLISTADD(P, 13.0)\nLISTADD(P, 52.0)\nLISTADD(P, 13.01)\n'
          'LISTADD(P, 52.01)\nLISTADD(P, 13.01)\nMAPDRAWPOLYLINE(P, "Route", 1, 16, 0)\nMAPDRAW(15)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.where((command) => command.startsWith('LINE ')).length, 2);
      var texts = graphics.where((command) => command.startsWith('TEXT ')).map((command) => command.split(' ')[1]).toList();
      expect(texts, ['Route\n1799⟳m']);
      expect(_actual.Graphic.mapElements.first.coordinates.length, 3);
    });

    test('MAPDRAWPOLYLINE with list of [lat, lon] lists', () async {
      var _actual = await _run('SCREEN(1)\nDIM P, A, B\nLISTADD(A, 52)\nLISTADD(A, 13)\nLISTADD(B, 52.01)\nLISTADD(B, 13)\n'
          'LISTADD(P, A)\nLISTADD(P, B)\nMAPDRAWPOLYLINE(P, "", 0, 16, 0)\nMAPDRAW(15)');
      expect(_actual.ErrorMessage, '');
      expect(_actual.Graphic.graphics.where((command) => command.startsWith('LINE ')).length, 1);
      expect(_actual.Graphic.graphics.where((command) => command.startsWith('TEXT ')).isEmpty, true);
    });

    test('MAPDRAWPOINT with symbol draws the emoji instead of point and label', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, "U+1F600", 1, 16)\nMAPDRAWPOINT(52.5, 13.4, "🏁", 1, 16)\n'
          'MAPDRAWPOINT(52.5, 13.4, 128512, 1, 16)\nMAPDRAWPOINT(52.5, 13.4, "u+1f1e9 0x1F1EA", 1, 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.where((command) => command.startsWith('MAPSYMBOL ')).toList(), [
        'MAPSYMBOL 😀 960.00 540.00 16.00',
        'MAPSYMBOL 🏁 960.00 540.00 16.00',
        'MAPSYMBOL 😀 960.00 540.00 16.00',
        'MAPSYMBOL 🇩🇪 960.00 540.00 16.00',
      ]);
      expect(graphics.where((command) => command.startsWith('CIRCLE ') || command.startsWith('TEXT ')).isEmpty, true);
    });

    test('MAPDRAWPOINT with symbol 2 draws an image of the symbol list', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWPOINT(52.5, 13.4, 3, 2, 16)\nMAPDRAWPOINT(52.5, 13.4, " 12 ", 2, 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.where((command) => command.startsWith('MAPIMAGE ')).toList(),
          ['MAPIMAGE 3 960.00 540.00 16.00', 'MAPIMAGE 12 960.00 540.00 16.00']);
      expect(graphics.where((command) => command.startsWith('CIRCLE ') || command.startsWith('TEXT ')).isEmpty, true);
    });

    test('textsize scales labels, symbols and images', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWTEXT(52.5, 13.4, "Gross", 40)\nMAPDRAWPOINT(52.5, 13.4, "🏁", 1, 64)\n'
          'MAPDRAWPOINT(52.5, 13.4, 5, 2, 24.5)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');
      var graphics = _actual.Graphic.graphics;
      expect(graphics.contains('TEXT Gross 960.00 520.00 40.00'), true);
      expect(graphics.contains('MAPSYMBOL 🏁 960.00 540.00 64.00'), true);
      expect(graphics.contains('MAPIMAGE 5 960.00 540.00 24.50'), true);
    });

    test('MAPDRAWLINE orthodrome and loxodrome', () async {
      // Berlin - New York
      var _actual = await _run('SCREEN(1)\nMAPDRAWLINE(52.52, 13.40, 40.71, -74.01, "Orthodrome", 1, 16, 1)\n'
          'MAPDRAWLINE(52.52, 13.40, 40.71, -74.01, "Loxodrome", 1, 16, 0)\nMAPDRAW(0)');
      expect(_actual.ErrorMessage, '');

      var orthodrome = _actual.Graphic.mapElements[0];
      var loxodrome = _actual.Graphic.mapElements[1];
      expect(orthodrome.orthodrome, true);
      expect(loxodrome.orthodrome, false);
      expect(orthodrome.coordinates.length > 100, true);
      expect(loxodrome.coordinates.length > 100, true);
      // great circle is shorter and runs further north than the rhumb line
      expect((orthodrome.length / 1000).round(), 6403);
      expect(loxodrome.length > orthodrome.length, true);
      double maxLat(List<LatLng> coords) => coords.map((c) => c.latitude).reduce((a, b) => a > b ? a : b);
      expect(maxLat(orthodrome.coordinates) > 55, true);
      expect(maxLat(loxodrome.coordinates) <= 52.52 + 1e-9, true);
    });

    test('MAPDRAWPOLYLINE orthodrome', () async {
      var _actual = await _run('SCREEN(1)\nDIM P\nLISTADD(P, 52.52)\nLISTADD(P, 13.40)\nLISTADD(P, 48.86)\nLISTADD(P, 2.35)\n'
          'LISTADD(P, 40.71)\nLISTADD(P, -74.01)\nMAPDRAWPOLYLINE(P, "", 1, 16, 1)\nMAPDRAW(0)');
      expect(_actual.ErrorMessage, '');
      var polyline = _actual.Graphic.mapElements[0];
      expect(polyline.orthodrome, true);
      expect(polyline.coordinates.first, const LatLng(52.52, 13.40));
      expect(polyline.coordinates.last, const LatLng(40.71, -74.01));
      expect(polyline.coordinates.contains(const LatLng(48.86, 2.35)), true);
      expect(polyline.coordinates.length > 100, true);
    });

    test('MAPDRAWTEXT draws only the text', () async {
      var _actual = await _run('SCREEN(1)\nCOLOR(0, 0, 0)\nMAPDRAWTEXT(52.5, 13.4, "Hier ist es", 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');

      var graphics = _actual.Graphic.graphics;
      expect(graphics.where((command) => command.startsWith('TEXT ')).toList(), ['TEXT Hier⟳ist⟳es 960.00 532.00 16.00']);
      expect(graphics.where((command) => command.startsWith('CIRCLE ') || command.startsWith('LINE ')).isEmpty, true);
    });

    test('MAPDRAWCLEAR removes previous elements', () async {
      var _actual = await _run('SCREEN(1)\nMAPDRAWPOINT(10, 10, "", 0, 16)\nMAPDRAWCLEAR()\nMAPDRAWPOINT(52.5, 13.4, "", 0, 16)\nMAPDRAW(10)');
      expect(_actual.ErrorMessage, '');
      var circles = _actual.Graphic.graphics.where((command) => command.startsWith('CIRCLE ')).toList();
      expect(circles, ['CIRCLE 960.00 540.00 4.00']);
    });
  });
}
