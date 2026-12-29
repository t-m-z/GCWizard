import 'package:gc_wizard/tools/science_and_technology/combinatorics/combination/logic/combination.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/permutation/logic/permutation.dart';

/// All combinations with their permutations.
///
/// Combinations of the same characters (AB and BA from ABA) have the same permutations, so without
/// duplicates only the first of them is listed.
List<({String combination, List<String> permutations})> generatePermutedCombinations(String input,
    {bool avoidDuplicates = false}) {
  var seen = <String>{};
  return [
    for (var combination in generateCombinations(input, avoidDuplicates: avoidDuplicates))
      if (!avoidDuplicates || seen.add((combination.split('')..sort()).join()))
        (combination: combination, permutations: generatePermutations(combination, avoidDuplicates: avoidDuplicates))
  ];
}
