/// Alle Zahlen einer Folge mit einer bestimmten Länge: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequenceDigitsDefinition = ToolDefinition(
  id: 'numbersequence_digits',
  aliases: [
    ToolAlias('factorial_numbersequence_digits', {'member': 'factorial'}),
    ToolAlias('NumberSequenceFactorialDigits_numbersequence_digits', {
      'member': 'factorial',
    }),
    ToolAlias('fibonacci_numbersequence_digits', {'member': 'fibonacci'}),
    ToolAlias('NumberSequenceFibonacciDigits_numbersequence_digits', {
      'member': 'fibonacci',
    }),
    ToolAlias('primes_numbersequence_digits', {'member': 'primes'}),
    ToolAlias('NumberSequencePrimesDigits_numbersequence_digits', {
      'member': 'primes',
    }),
    ToolAlias('mersenne_numbersequence_digits', {'member': 'mersenne'}),
    ToolAlias('NumberSequenceMersenneDigits_numbersequence_digits', {
      'member': 'mersenne',
    }),
    ToolAlias('mersenne_primes_numbersequence_digits', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('NumberSequenceMersennePrimesDigits_numbersequence_digits', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('mersenne_exponents_numbersequence_digits', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('NumberSequenceMersenneExponentsDigits_numbersequence_digits', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias('mersenne_fermat_numbersequence_digits', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('mersenne-fermat_numbersequence_digits', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('NumberSequenceMersenneFermatDigits_numbersequence_digits', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('fermat_numbersequence_digits', {'member': 'fermat'}),
    ToolAlias('NumberSequenceFermatDigits_numbersequence_digits', {
      'member': 'fermat',
    }),
    ToolAlias('perfect_numbers_numbersequence_digits', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('NumberSequencePerfectNumbersDigits_numbersequence_digits', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('superperfect_numbers_numbersequence_digits', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('NumberSequenceSuperPerfectNumbersDigits_numbersequence_digits', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias('pseudoperfect_numbers_numbersequence_digits', {
      'member': 'pseudoperfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePrimaryPseudoPerfectNumbersDigits_numbersequence_digits',
      {'member': 'pseudoperfect_numbers'},
    ),
    ToolAlias('weird_numbers_numbersequence_digits', {
      'member': 'weird_numbers',
    }),
    ToolAlias('NumberSequenceWeirdNumbersDigits_numbersequence_digits', {
      'member': 'weird_numbers',
    }),
    ToolAlias('sublime_numbers_numbersequence_digits', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('NumberSequenceSublimeNumbersDigits_numbersequence_digits', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('permutable_primes_numbersequence_digits', {
      'member': 'permutable_primes',
    }),
    ToolAlias('NumberSequencePermutablePrimesDigits_numbersequence_digits', {
      'member': 'permutable_primes',
    }),
    ToolAlias('memorable_primes_numbersequence_digits', {
      'member': 'memorable_primes',
    }),
    ToolAlias('NumberSequenceMemorablePrimesDigits_numbersequence_digits', {
      'member': 'memorable_primes',
    }),
    ToolAlias('memorable_primes_indexes_numbersequence_digits', {
      'member': 'memorable_primes_indexes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesIndexesDigits_numbersequence_digits',
      {'member': 'memorable_primes_indexes'},
    ),
    ToolAlias('lucky_numbers_numbersequence_digits', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('NumberSequenceLuckyNumbersDigits_numbersequence_digits', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('happy_numbers_numbersequence_digits', {
      'member': 'happy_numbers',
    }),
    ToolAlias('NumberSequenceHappyNumbersDigits_numbersequence_digits', {
      'member': 'happy_numbers',
    }),
    ToolAlias('bell_numbersequence_digits', {'member': 'bell'}),
    ToolAlias('NumberSequenceBellDigits_numbersequence_digits', {
      'member': 'bell',
    }),
    ToolAlias('catalan_numbersequence_digits', {'member': 'catalan'}),
    ToolAlias('NumberSequenceCatalanDigits_numbersequence_digits', {
      'member': 'catalan',
    }),
    ToolAlias('jacobsthal_numbersequence_digits', {'member': 'jacobsthal'}),
    ToolAlias('NumberSequenceJacobsthalDigits_numbersequence_digits', {
      'member': 'jacobsthal',
    }),
    ToolAlias('jacobsthal_lucas_numbersequence_digits', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('NumberSequenceJacobsthalLucasDigits_numbersequence_digits', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('jacobsthal_oblong_numbersequence_digits', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('NumberSequenceJacobsthalOblongDigits_numbersequence_digits', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias('lucas_numbersequence_digits', {'member': 'lucas'}),
    ToolAlias('NumberSequenceLucasDigits_numbersequence_digits', {
      'member': 'lucas',
    }),
    ToolAlias('pell_numbersequence_digits', {'member': 'pell'}),
    ToolAlias('NumberSequencePellDigits_numbersequence_digits', {
      'member': 'pell',
    }),
    ToolAlias('pell_lucas_numbersequence_digits', {'member': 'pell_lucas'}),
    ToolAlias('NumberSequencePellLucasDigits_numbersequence_digits', {
      'member': 'pell_lucas',
    }),
    ToolAlias('recaman_numbersequence_digits', {'member': 'recaman'}),
    ToolAlias('NumberSequenceRecamanDigits_numbersequence_digits', {
      'member': 'recaman',
    }),
    ToolAlias('lychrel_numbers_numbersequence_digits', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('NumberSequenceLychrelDigits_numbersequence_digits', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('sphenicnumbers_numbersequence_digits', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('NumberSequenceSphenicNumbersDigits_numbersequence_digits', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('carmichaelnumbers_numbersequence_digits', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('NumberSequenceCarmichaelNumbersDigits_numbersequence_digits', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias('taxicabnumbers_numbersequence_digits', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('NumberSequenceTaxicabNumbersDigits_numbersequence_digits', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('harshadnumbers_numbersequence_digits', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('NumberSequenceHarshadNumbersDigits_numbersequence_digits', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('lonelynumbers_numbersequence_digits', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('NumberSequenceLonelyNumbersDigits_numbersequence_digits', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('palindromeprimes_numbersequence_digits', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('NumberSequencePalindromePrimesDigits_numbersequence_digits', {
      'member': 'palindromeprimes',
    }),
    ToolAlias('suitablenumbers_numbersequence_digits', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('NumberSequenceSuitableNumbersDigits_numbersequence_digits', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('busy_beaver_numbersequence_digits', {'member': 'busy_beaver'}),
    ToolAlias('NumberSequenceBusyBeaverDigits_numbersequence_digits', {
      'member': 'busy_beaver',
    }),
    ToolAlias('lookandsay_numbersequence_digits', {'member': 'lookandsay'}),
    ToolAlias('NumberSequenceLookAndSayDigits_numbersequence_digits', {
      'member': 'lookandsay',
    }),
  ],
  titleKey: 'tool.numbersequence_digits',
  descriptionKey: 'numbersequence_digits.description',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'digits',
      'numbersequence_digits.digits',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
  ]),
  keywords: ['numbersequence_digits.keywords'],
  groups: ['group.numbers'],
  order: 40,
  licenses: numberSequenceLicenses,
);
