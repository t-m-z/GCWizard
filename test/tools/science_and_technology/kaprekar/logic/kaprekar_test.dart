import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/kaprekar/logic/kaprekar.dart';

void main() {
  group("Kaprekar.kaprekarsRoutine:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : 1459, 'expectedOutput' : ['8082', '8532', '6174']},
      {'input' : 1000, 'expectedOutput' : ['0999', '8991', '8082', '8532', '6174']},
      {'input' : 6174, 'expectedOutput' : <String>[]},
      {'input' : 1111, 'expectedOutput' : ['0000']}, // four equal digits never reach 6174
      {'input' : 9999, 'expectedOutput' : ['0000']},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = kaprekarsRoutine(elem['input'] as int);
        expect(_actual.numbers.map((e) => e.first).toList(), elem['expectedOutput']);
        expect(_actual.count, (elem['expectedOutput'] as List<String>).length);
      });
    }
  });
}
