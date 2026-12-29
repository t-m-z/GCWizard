import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/iau_constellation/logic/iau_constellation.dart';

void main() {
  group("IauConstellation.visibility:", () {
    // computed from the boundaries of the IAU
    const _inputsToExpected = {
      'Cam': '90° N - 4° S',
      'Sct': '74° N - 90° S',
      'Oph': '60° N - 76° S',
      'Lyr': '90° N - 42° S',
      'UMi': '90° N - 0° S',
    };

    _inputsToExpected.forEach((iau, expected) {
      test('constellation: $iau', () {
        expect(allConstellations.firstWhere((c) => c.IAU == iau).visibility, expected);
      });
    });
  });
}
