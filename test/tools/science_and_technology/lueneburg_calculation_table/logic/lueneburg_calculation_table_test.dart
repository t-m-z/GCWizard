import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/lueneburg_calculation_table/logic/lueneburg_calculation_table.dart';

void main() {
  group("LuenebuergCalculationTable.calculateLueneburgTableNextStep", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : <String, bool>{}, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{}},
      {'input' : <String, bool>{'IR1': true}, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{'IL1': true}},
      {'input' : <String, bool>{
        'IR1': true,'IL1': true, 'IL2': true, 'IL3': true, 'IL4': true,
      }, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{
        'IL3': true,'IL1': true, 'IL2': true, 'IL4': true, 'IL5': true,
      }},
      {'input' : <String, bool>{
        'IR1': true,'IL3': true,'IL1': true, 'IL2': true, 'IL4': true, 'IL5': true,
      }, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{
        'IR1': true,'VL1': true,
      }},
      {'input' : <String, bool>{
        'IR1': true,'VL2': true,
      }, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{
        'IL1': true,'VL1': true,
      }},
      {'input' : <String, bool>{
        'IL3': true,'IL1': true, 'IL2': true, 'IL4': true, 'IL5': true,
      }, 'mode': LueneburgCalculationTableMode.ADD, 'expectedOutput' : <String, bool>{
        'VL1': true,
      }},

      {'input' : <String, bool>{}, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{}},
      {'input' : <String, bool>{'IL1': true, 'IR1': true}, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{}},
      {'input' : <String, bool>{'IL1': true}, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{'IL1': true}},
      {'input' : <String, bool>{
        'IR1': true,'IL1': true, 'IL2': true, 'IL3': true, 'IL4': true,
      }, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{
        'IL1': true, 'IL2': true, 'IL3': true,
      }},
      {'input' : <String, bool>{
        'IR1': true,'VL1': true,
      }, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{
        'IR1': true, 'IL1': true, 'IL2': true, 'IL3': true, 'IL4': true, 'IL5': true,
      }},
      {'input' : <String, bool>{
        'IR1': true, 'IL1': true, 'IL2': true, 'IL3': true, 'IL4': true, 'IL5': true,
      }, 'mode': LueneburgCalculationTableMode.SUBTRACT, 'expectedOutput' : <String, bool>{
        'IL1': true, 'IL2': true, 'IL3': true, 'IL4': true,
      }},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, mode: ${elem['mode']}', () {
        var _actual = calculateLueneburgTableNextStep(elem['input'] as Map<String, bool>, elem['mode'] as LueneburgCalculationTableMode);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("LuenebuergCalculationTable.calculateLueneburgTableNextStepSubtractError", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : <String, bool>{'IR1': true}, 'mode': LueneburgCalculationTableMode.SUBTRACT},
      {'input' : <String, bool>{'IL1': true, 'IR1': true, 'IR4': true}, 'mode': LueneburgCalculationTableMode.SUBTRACT},
      {'input' : <String, bool>{'XL1': true, 'VR1': true}, 'mode': LueneburgCalculationTableMode.SUBTRACT},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        try {
          calculateLueneburgTableNextStep(elem['input'] as Map<String, bool>, elem['mode'] as LueneburgCalculationTableMode);
          expect(true, false);
        } catch (e) {
          expect(true, true);
        }

      });
    }
  });

  group("LuenebuergCalculationTable.switchLueneburgTableSides", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : <String, bool>{}, 'expectedOutput' : <String, bool>{}},
      {'input' : <String, bool>{'IR1': true}, 'expectedOutput' : <String, bool>{'IL1': true}},
      {'input' : <String, bool>{'IL1': true}, 'expectedOutput' : <String, bool>{'IR1': true}},
      {'input' : <String, bool>{'XL1': true, 'VR1': true}, 'expectedOutput' : <String, bool>{'XR1': true, 'VL1': true}},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = switchLueneburgTableSides(elem['input'] as Map<String, bool>);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("LuenebuergCalculationTable.calculateLueneburgTableValues", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : <String, bool>{}, 'expectedOutput' : (0, 0)},
      {'input' : <String, bool>{'IR1': true}, 'expectedOutput' : (0, 1)},
      {'input' : <String, bool>{'IL1': true}, 'expectedOutput' : (1, 0)},
      {'input' : <String, bool>{'XL1': true, 'VR1': true}, 'expectedOutput' : (10, 5)},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = calculateLueneburgTableValues(elem['input'] as Map<String, bool>);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

}