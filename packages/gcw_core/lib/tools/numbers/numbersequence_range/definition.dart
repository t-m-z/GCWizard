/// Alle Zahlen zwischen zwei Positionen einer Folge: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequenceRangeDefinition = ToolDefinition(
  id: 'numbersequence_range',
  aliases: [
    ToolAlias('factorial_numbersequence_range', {'member': 'factorial'}),
    ToolAlias('NumberSequenceFactorialRange_numbersequence_range', {
      'member': 'factorial',
    }),
    ToolAlias('fibonacci_numbersequence_range', {'member': 'fibonacci'}),
    ToolAlias('NumberSequenceFibonacciRange_numbersequence_range', {
      'member': 'fibonacci',
    }),
    ToolAlias('primes_numbersequence_range', {'member': 'primes'}),
    ToolAlias('NumberSequencePrimesRange_numbersequence_range', {
      'member': 'primes',
    }),
    ToolAlias('mersenne_numbersequence_range', {'member': 'mersenne'}),
    ToolAlias('NumberSequenceMersenneRange_numbersequence_range', {
      'member': 'mersenne',
    }),
    ToolAlias('mersenne_primes_numbersequence_range', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('NumberSequenceMersennePrimesRange_numbersequence_range', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('mersenne_exponents_numbersequence_range', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('NumberSequenceMersenneExponentsRange_numbersequence_range', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('mersenne_fermat_numbersequence_range', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('mersenne-fermat_numbersequence_range', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('NumberSequenceMersenneFermatRange_numbersequence_range', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('fermat_numbersequence_range', {'member': 'fermat'}),
    ToolAlias('NumberSequenceFermatRange_numbersequence_range', {
      'member': 'fermat',
    }),
    ToolAlias('perfect_numbers_numbersequence_range', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('NumberSequencePerfectNumbersRange_numbersequence_range', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('superperfect_numbers_numbersequence_range', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('NumberSequenceSuperPerfectNumbersRange_numbersequence_range', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('pseudoperfect_numbers_numbersequence_range', {
      'member': 'pseudoperfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePrimaryPseudoPerfectNumbersRange_numbersequence_range',
      {'member': 'pseudoperfect_numbers'},
    ),
    ToolAlias('weird_numbers_numbersequence_range', {
      'member': 'weird_numbers',
    }),
    ToolAlias('NumberSequenceWeirdNumbersRange_numbersequence_range', {
      'member': 'weird_numbers',
    }),
    ToolAlias('sublime_numbers_numbersequence_range', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('NumberSequenceSublimeNumbersRange_numbersequence_range', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('permutable_primes_numbersequence_range', {
      'member': 'permutable_primes',
    }),
    ToolAlias('NumberSequencePermutablePrimesRange_numbersequence_range', {
      'member': 'permutable_primes',
    }),
    ToolAlias('memorable_primes_numbersequence_range', {
      'member': 'memorable_primes',
    }),
    ToolAlias('NumberSequenceMemorablePrimesRange_numbersequence_range', {
      'member': 'memorable_primes',
    }),
    ToolAlias('memorable_primes_indexes_numbersequence_range', {
      'member': 'memorable_primes_indexes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesIndexesRange_numbersequence_range',
      {'member': 'memorable_primes_indexes'},
    ),
    ToolAlias('lucky_numbers_numbersequence_range', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('NumberSequenceLuckyNumbersRange_numbersequence_range', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('happy_numbers_numbersequence_range', {
      'member': 'happy_numbers',
    }),
    ToolAlias('NumberSequenceHappyNumbersRange_numbersequence_range', {
      'member': 'happy_numbers',
    }),
    ToolAlias('bell_numbersequence_range', {'member': 'bell'}),
    ToolAlias('NumberSequenceBellRange_numbersequence_range', {
      'member': 'bell',
    }),
    ToolAlias('catalan_numbersequence_range', {'member': 'catalan'}),
    ToolAlias('NumberSequenceCatalanRange_numbersequence_range', {
      'member': 'catalan',
    }),
    ToolAlias('jacobsthal_numbersequence_range', {'member': 'jacobsthal'}),
    ToolAlias('NumberSequenceJacobsthalRange_numbersequence_range', {
      'member': 'jacobsthal',
    }),
    ToolAlias('jacobsthal_lucas_numbersequence_range', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('NumberSequenceJacobsthalLucasRange_numbersequence_range', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('jacobsthal_oblong_numbersequence_range', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('NumberSequenceJacobsthalOblongRange_numbersequence_range', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('lucas_numbersequence_range', {'member': 'lucas'}),
    ToolAlias('NumberSequenceLucasRange_numbersequence_range', {
      'member': 'lucas',
    }),
    ToolAlias('pell_numbersequence_range', {'member': 'pell'}),
    ToolAlias('NumberSequencePellRange_numbersequence_range', {
      'member': 'pell',
    }),
    ToolAlias('pell_lucas_numbersequence_range', {'member': 'pell_lucas'}),
    ToolAlias('NumberSequencePellLucasRange_numbersequence_range', {
      'member': 'pell_lucas',
    }),
    ToolAlias('recaman_numbersequence_range', {'member': 'recaman'}),
    ToolAlias('NumberSequenceRecamanRange_numbersequence_range', {
      'member': 'recaman',
    }),
    ToolAlias('lychrel_numbers_numbersequence_range', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('NumberSequenceLychrelRange_numbersequence_range', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('sphenicnumbers_numbersequence_range', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('NumberSequenceSphenicNumbersRange_numbersequence_range', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('carmichaelnumbers_numbersequence_range', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('NumberSequenceCarmichaelNumbersRange_numbersequence_range', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('taxicabnumbers_numbersequence_range', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('NumberSequenceTaxicabNumbersRange_numbersequence_range', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('harshadnumbers_numbersequence_range', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('NumberSequenceHarshadNumbersRange_numbersequence_range', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('lonelynumbers_numbersequence_range', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('NumberSequenceLonelyNumbersRange_numbersequence_range', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('palindromeprimes_numbersequence_range', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('NumberSequencePalindromePrimesRange_numbersequence_range', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('suitablenumbers_numbersequence_range', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('NumberSequenceSuitableNumbersRange_numbersequence_range', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('busy_beaver_numbersequence_range', {'member': 'busy_beaver'}),
    ToolAlias('NumberSequenceBusyBeaverRange_numbersequence_range', {
      'member': 'busy_beaver',
    }),
    ToolAlias('lookandsay_numbersequence_range', {'member': 'lookandsay'}),
    ToolAlias('NumberSequenceLookAndSayRange_numbersequence_range', {
      'member': 'lookandsay',
    }),
  ],
  titleKey: 'tool.numbersequence_range',
  descriptionKey: 'numbersequence_range.description',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'from',
      'numbersequence_range.from',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
    FieldSpec(
      'to',
      'numbersequence_range.to',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
  ]),
  runMode: RunMode.manual, // ein großer Bereich rechnet lange
  keywords: ['numbersequence_range.keywords'],
  groups: ['group.numbers'],
  order: 20,
  licenses: numberSequenceLicenses,
);
