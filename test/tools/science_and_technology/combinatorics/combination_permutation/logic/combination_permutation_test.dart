import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/combination_permutation/logic/combination_permutation.dart';

void main() {
  group("CombinationPermutation.generatePermutedCombinations:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'avoidDuplicates': true, 'expectedOutput' : <String>[]},
      {'input' : 'ABC', 'avoidDuplicates': true, 'expectedOutput' : ['A: A', 'B: B', 'C: C', 'AB: AB BA', 'AC: AC CA', 'BC: BC CB', 'ABC: ABC ACB BAC BCA CAB CBA']},
      {'input' : 'ABA', 'avoidDuplicates': true, 'expectedOutput' : ['A: A', 'B: B', 'AA: AA', 'AB: AB BA', 'ABA: AAB ABA BAA']},
      {'input' : 'ABA', 'avoidDuplicates': false, 'expectedOutput' : ['A: A', 'A: A', 'B: B', 'AA: AA AA', 'AB: AB BA', 'BA: AB BA', 'ABA: AAB AAB ABA ABA BAA BAA']},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, avoidDuplicates: ${elem['avoidDuplicates']}', () {
        var _actual = generatePermutedCombinations(elem['input'] as String, avoidDuplicates: elem['avoidDuplicates'] as bool);
        expect(_actual.map((e) => '${e.combination}: ${e.permutations.join(' ')}').toList(), elem['expectedOutput']);
      });
    }
  });
}
