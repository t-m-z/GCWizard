import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:latlong2/latlong.dart';

void main() {
  // Im Test gibt es keinen SendPort, daher landen die BEEPs in output.Beeps
  group("GCWizardScript.BEEP", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'code': 'BEEP\nPRINT "ok"', 'beeps': [1], 'expectedOutput': 'ok'},
      {'code': 'BEEP(3)\nPRINT "ok"', 'beeps': [3], 'expectedOutput': 'ok'},
      {'code': 'BEEP 2\nPRINT "ok"', 'beeps': [2], 'expectedOutput': 'ok'},
      {'code': 'N = 2\nBEEP(N * 2)\nPRINT "ok"', 'beeps': [4], 'expectedOutput': 'ok'},
      {'code': 'BEEP(100)\nPRINT "ok"', 'beeps': [MAX_BEEPS], 'expectedOutput': 'ok'},
      {'code': 'BEEP(1)\nBEEP(2)\nPRINT "ok"', 'beeps': [1, 2], 'expectedOutput': 'ok'},
      {'code': 'BEEP(0)', 'beeps': <int>[], 'expectedOutput': '', 'error': 'gcwizard_script_syntax_error'},
      {'code': 'BEEP(1.5)', 'beeps': <int>[], 'expectedOutput': '', 'error': 'gcwizard_script_casting_error'},
      {'code': 'BEEP("A")', 'beeps': <int>[], 'expectedOutput': '', 'error': 'gcwizard_script_casting_error'},
    ];

    for (var elem in _inputsToExpected) {
      test('code: ${elem['code']}', () async {
        var _actual = await GCWizardScriptInterpretScript(elem['code'] as String, '', const LatLng(0.0, 0.0), null);
        expect(_actual.Beeps.map((b) => b.count).toList(), elem['beeps']);
        expect(_actual.STDOUT, elem['expectedOutput']);
        expect(_actual.ErrorMessage, elem['error'] ?? '');
      });
    }
  });

  group("GCWizardScript.SLEEP", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'code': 'SLEEP\nPRINT "ok"', 'minMs': 1000, 'expectedOutput': 'ok'},
      {'code': 'SLEEP(300)\nPRINT "ok"', 'minMs': 300, 'expectedOutput': 'ok'},
      {'code': 'SLEEP 200\nPRINT "ok"', 'minMs': 200, 'expectedOutput': 'ok'},
      {'code': 'T = 100\nSLEEP(T + 50)\nPRINT "ok"', 'minMs': 150, 'expectedOutput': 'ok'},
      {'code': 'SLEEP(0)\nPRINT "ok"', 'minMs': 0, 'expectedOutput': 'ok'},
      {'code': 'SLEEP(-1)', 'minMs': 0, 'expectedOutput': '', 'error': 'gcwizard_script_syntax_error'},
      {'code': 'SLEEP(0.5)', 'minMs': 0, 'expectedOutput': '', 'error': 'gcwizard_script_casting_error'},
    ];

    for (var elem in _inputsToExpected) {
      test('code: ${elem['code']}', () async {
        var stopwatch = Stopwatch()..start();
        var _actual = await GCWizardScriptInterpretScript(elem['code'] as String, '', const LatLng(0.0, 0.0), null);
        stopwatch.stop();
        expect(stopwatch.elapsedMilliseconds >= (elem['minMs'] as int), true);
        expect(_actual.STDOUT, elem['expectedOutput']);
        expect(_actual.ErrorMessage, elem['error'] ?? '');
      });
    }
  });
}
