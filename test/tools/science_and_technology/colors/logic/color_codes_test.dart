import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/logic/colors_rgb.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/pantone_color_codes/logic/pantone_color_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/ral_color_codes/logic/ral_color_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/xkcd_color_codes/logic/xkcd_color_codes.dart';

void main() {
  final pantone = <PantoneColor>[
    ...PANTONE_COLOR_CODES_WITH_NAMES.values,
    ...PANTONE_COLOR_CODES_ONLY_NUMBERS.values,
  ];
  final hexCode = RegExp(r'^#[0-9a-fA-F]{6}$');

  group('ColorCodes.data:', () {
    test('all color codes are valid', () {
      for (var code in [
        ...pantone.map((color) => color.colorcode),
        ...RAL_COLOR_CODES.values.map((color) => color.colorcode),
        ...XKCD_COLOR_CODES.values.map((color) => color.colorcode),
      ]) {
        expect(hexCode.hasMatch(code), true, reason: code);
      }
    });

    test('Pantone colors are complete', () {
      expect(pantone.length, 1342);
      for (var number in ['100', '143', '1205', '1405', '877']) {
        expect(PANTONE_COLOR_CODES_ONLY_NUMBERS[number]?.name, number);
      }
    });

    test('xkcd colors do not claim to be RAL colors', () {
      expect(XKCD_COLOR_CODES.values.where((color) => color.name.contains('ral')), isEmpty);
    });
  });

  group('ColorCodes.findSimilar:', () {
    test('Pantone', () {
      expect(findSimilarPantoneColors(RGB(138, 141, 143), pantone).map((color) => color.name), ['877']);
      var similar = findSimilarPantoneColors(RGB(138, 141, 144), pantone);
      expect(similar.length, greaterThanOrEqualTo(5));
      expect(similar.map((color) => color.name), contains('877'));
    });

    test('xkcd', () {
      expect(findSimilarXKCDColors(RGB(229, 0, 0)).keys, ['red']);
      expect(findSimilarXKCDColors(RGB(229, 0, 1)).keys, contains('red'));
    });

    test('RAL', () {
      expect(findSimilarRALColors(RGB(205, 186, 136)).keys, ['RAL 1000']);
      expect(findSimilarRALColors(RGB(205, 186, 137)).keys, contains('RAL 1000'));
    });
  });
}
