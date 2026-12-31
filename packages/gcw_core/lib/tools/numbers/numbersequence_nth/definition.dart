/// Die n-te Zahl einer Folge: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequenceNthDefinition = ToolDefinition(
  id: 'numbersequence_nth',
  aliases: [
    ToolAlias('factorial_numbersequence_nth', {'member': 'factorial'}),
    ToolAlias('NumberSequenceFactorialNthNumber_numbersequence_nth', {
      'member': 'factorial',
    }),
    ToolAlias('fibonacci_numbersequence_nth', {'member': 'fibonacci'}),
    ToolAlias('NumberSequenceFibonacciNthNumber_numbersequence_nth', {
      'member': 'fibonacci',
    }),
    ToolAlias('primes_numbersequence_nth', {'member': 'primes'}),
    ToolAlias('NumberSequencePrimesNthNumber_numbersequence_nth', {
      'member': 'primes',
    }),
    ToolAlias('mersenne_numbersequence_nth', {'member': 'mersenne'}),
    ToolAlias('NumberSequenceMersenneNthNumber_numbersequence_nth', {
      'member': 'mersenne',
    }),
    ToolAlias('mersenne_primes_numbersequence_nth', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('NumberSequenceMersennePrimesNthNumber_numbersequence_nth', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('mersenne_exponents_numbersequence_nth', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('NumberSequenceMersenneExponentsNthNumber_numbersequence_nth', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('mersenne_fermat_numbersequence_nth', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('mersenne-fermat_numbersequence_nth', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('NumberSequenceMersenneFermatNthNumber_numbersequence_nth', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('fermat_numbersequence_nth', {'member': 'fermat'}),
    ToolAlias('NumberSequenceFermatNthNumber_numbersequence_nth', {
      'member': 'fermat',
    }),
    ToolAlias('perfect_numbers_numbersequence_nth', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('NumberSequencePerfectNumbersNthNumber_numbersequence_nth', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('superperfect_numbers_numbersequence_nth', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('NumberSequenceSuperPerfectNumbersNthNumber_numbersequence_nth', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('pseudoperfect_numbers_numbersequence_nth', {
      'member': 'pseudoperfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePrimaryPseudoPerfectNumbersNthNumber_numbersequence_nth',
      {'member': 'pseudoperfect_numbers'},
    ),
    ToolAlias('weird_numbers_numbersequence_nth', {'member': 'weird_numbers'}),
    ToolAlias('NumberSequenceWeirdNumbersNthNumber_numbersequence_nth', {
      'member': 'weird_numbers',
    }),
    ToolAlias('sublime_numbers_numbersequence_nth', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('NumberSequenceSublimeNumbersNthNumber_numbersequence_nth', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('permutable_primes_numbersequence_nth', {
      'member': 'permutable_primes',
    }),
    ToolAlias('NumberSequencePermutablePrimesNthNumber_numbersequence_nth', {
      'member': 'permutable_primes',
    }),
    ToolAlias('memorable_primes_numbersequence_nth', {
      'member': 'memorable_primes',
    }),
    ToolAlias('NumberSequenceMemorablePrimesNthNumber_numbersequence_nth', {
      'member': 'memorable_primes',
    }),
    ToolAlias('memorable_primes_indexes_numbersequence_nth', {
      'member': 'memorable_primes_indexes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesIndexesNthNumber_numbersequence_nth',
      {'member': 'memorable_primes_indexes'},
    ),
    ToolAlias('lucky_numbers_numbersequence_nth', {'member': 'lucky_numbers'}),
    ToolAlias('NumberSequenceLuckyNumbersNthNumber_numbersequence_nth', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('happy_numbers_numbersequence_nth', {'member': 'happy_numbers'}),
    ToolAlias('NumberSequenceHappyNumbersNthNumber_numbersequence_nth', {
      'member': 'happy_numbers',
    }),
    ToolAlias('bell_numbersequence_nth', {'member': 'bell'}),
    ToolAlias('NumberSequenceBellNthNumber_numbersequence_nth', {
      'member': 'bell',
    }),
    ToolAlias('catalan_numbersequence_nth', {'member': 'catalan'}),
    ToolAlias('NumberSequenceCatalanNthNumber_numbersequence_nth', {
      'member': 'catalan',
    }),
    ToolAlias('jacobsthal_numbersequence_nth', {'member': 'jacobsthal'}),
    ToolAlias('NumberSequenceJacobsthalNthNumber_numbersequence_nth', {
      'member': 'jacobsthal',
    }),
    ToolAlias('jacobsthal_lucas_numbersequence_nth', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('NumberSequenceJacobsthalLucasNthNumber_numbersequence_nth', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('jacobsthal_oblong_numbersequence_nth', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('NumberSequenceJacobsthalOblongNthNumber_numbersequence_nth', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('lucas_numbersequence_nth', {'member': 'lucas'}),
    ToolAlias('NumberSequenceLucasNthNumber_numbersequence_nth', {
      'member': 'lucas',
    }),
    ToolAlias('pell_numbersequence_nth', {'member': 'pell'}),
    ToolAlias('NumberSequencePellNthNumber_numbersequence_nth', {
      'member': 'pell',
    }),
    ToolAlias('pell_lucas_numbersequence_nth', {'member': 'pell_lucas'}),
    ToolAlias('NumberSequencePellLucasNthNumber_numbersequence_nth', {
      'member': 'pell_lucas',
    }),
    ToolAlias('recaman_numbersequence_nth', {'member': 'recaman'}),
    ToolAlias('NumberSequenceRecamanNthNumber_numbersequence_nth', {
      'member': 'recaman',
    }),
    ToolAlias('lychrel_numbers_numbersequence_nth', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('NumberSequenceLychrelNthNumber_numbersequence_nth', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('sphenicnumbers_numbersequence_nth', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('NumberSequenceSphenicNumbersNthNumber_numbersequence_nth', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('carmichaelnumbers_numbersequence_nth', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('NumberSequenceCarmichaelNumbersNthNumber_numbersequence_nth', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('taxicabnumbers_numbersequence_nth', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('NumberSequenceTaxicabNumbersNthNumber_numbersequence_nth', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('harshadnumbers_numbersequence_nth', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('NumberSequenceHarshadNumbersNthNumber_numbersequence_nth', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('lonelynumbers_numbersequence_nth', {'member': 'lonelynumbers'}),
    ToolAlias('NumberSequenceLonelyNumbersNthNumber_numbersequence_nth', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('palindromeprimes_numbersequence_nth', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('NumberSequencePalindromePrimesNthNumber_numbersequence_nth', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('suitablenumbers_numbersequence_nth', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('NumberSequenceSuitableNumbersNthNumber_numbersequence_nth', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('busy_beaver_numbersequence_nth', {'member': 'busy_beaver'}),
    ToolAlias('NumberSequenceBusyBeaverNthNumber_numbersequence_nth', {
      'member': 'busy_beaver',
    }),
    ToolAlias('lookandsay_numbersequence_nth', {'member': 'lookandsay'}),
    ToolAlias('NumberSequenceLookAndSayNthNumber_numbersequence_nth', {
      'member': 'lookandsay',
    }),
  ],
  titleKey: 'tool.numbersequence_nth',
  descriptionKey: 'numbersequence_nth.description',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'position',
      'numbersequence_nth.position',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
  ]),
  keywords: ['numbersequence_nth.keywords'],
  groups: ['group.numbers'],
  order: 10,
  licenses: numberSequenceLicenses,
);
