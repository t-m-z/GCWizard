import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group("gcwizard_script.convertfrom:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // DMM: N, deg, min, E, deg, min
      {'code': 'DIM C\nLISTADD(C, "N")\nLISTADD(C, 52)\nLISTADD(C, 29.73)\nLISTADD(C, "E")\nLISTADD(C, 13)\nLISTADD(C, 24.957)\nCONVERTFROM(1, C)\nPRINT ROUND(GETLAT(), 5), ROUND(GETLON(), 5)',
        'expectedOutput': '52.4955 13.41595\n', 'error': ''},
      {'code': 'DIM C\nLISTADD(C, "S")\nLISTADD(C, 52)\nLISTADD(C, 30)\nLISTADD(C, "W")\nLISTADD(C, 13)\nLISTADD(C, 15)\nCONVERTFROM(1, C)\nPRINT GETLAT(), GETLON()',
        'expectedOutput': '-52.5 -13.25\n', 'error': ''},
      {'code': 'DIM C\nLISTADD(C, "N")\nLISTADD(C, 52)\nLISTADD(C, 30)\nLISTADD(C, "E")\nLISTADD(C, 13)\nCONVERTFROM(1, C)',
        'expectedOutput': '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
      {'code': 'DIM C\nLISTADD(C, 1)\nLISTADD(C, 52)\nLISTADD(C, 30)\nLISTADD(C, "E")\nLISTADD(C, 13)\nLISTADD(C, 15)\nCONVERTFROM(1, C)',
        'expectedOutput': '', 'error': 'gcwizard_script_casting_error'},
      // DMS: N, deg, min, sec, E, deg, min, sec
      {'code': 'DIM C\nLISTADD(C, "N")\nLISTADD(C, 52)\nLISTADD(C, 30)\nLISTADD(C, 36)\nLISTADD(C, "E")\nLISTADD(C, 13)\nLISTADD(C, 15)\nLISTADD(C, 18.0)\nCONVERTFROM(2, C)\nPRINT ROUND(GETLAT(), 5), ROUND(GETLON(), 5)',
        'expectedOutput': '52.51 13.255\n', 'error': ''},
    ];

    for (var elem in _inputsToExpected) {
      test('code: ${elem['code']}', () async {
        var _actual =
            await GCWizardScriptInterpretScript(elem['code'] as String, '', const LatLng(0.0, 0.0), null);
        expect(_actual.ErrorMessage, elem['error']);
        if ((elem['error'] as String).isEmpty) expect(_actual.STDOUT.replaceAll(RegExp(r'\s+'), ' ').trim(), (elem['expectedOutput'] as String).trim());
      });
    }
  });
}
