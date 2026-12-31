/// An welcher Position steht eine Zahl in der Folge: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequenceCheckDefinition = ToolDefinition(
  id: 'numbersequence_check',
  aliases: [
    ToolAlias('factorial_numbersequence_check', {'member': 'factorial'}),
    ToolAlias('NumberSequenceFactorialCheckNumber_numbersequence_check', {
      'member': 'factorial',
    }),
    ToolAlias('fibonacci_numbersequence_check', {'member': 'fibonacci'}),
    ToolAlias('NumberSequenceFibonacciCheckNumber_numbersequence_check', {
      'member': 'fibonacci',
    }),
    ToolAlias('primes_numbersequence_check', {'member': 'primes'}),
    ToolAlias('NumberSequencePrimesCheckNumber_numbersequence_check', {
      'member': 'primes',
    }),
    ToolAlias('mersenne_numbersequence_check', {'member': 'mersenne'}),
    ToolAlias('NumberSequenceMersenneCheckNumber_numbersequence_check', {
      'member': 'mersenne',
    }),
    ToolAlias('mersenne_primes_numbersequence_check', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('NumberSequenceMersennePrimesCheckNumber_numbersequence_check', {
      'member': 'mersenne_primes',
    }),
    ToolAlias('mersenne_exponents_numbersequence_check', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias(
      'NumberSequenceMersenneExponentsCheckNumber_numbersequence_check',
      {'member': 'mersenne_exponents'},
    ),
    ToolAlias('mersenne_fermat_numbersequence_check', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('mersenne-fermat_numbersequence_check', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('NumberSequenceMersenneFermatCheckNumber_numbersequence_check', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('fermat_numbersequence_check', {'member': 'fermat'}),
    ToolAlias('NumberSequenceFermatCheckNumber_numbersequence_check', {
      'member': 'fermat',
    }),
    ToolAlias('perfect_numbers_numbersequence_check', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('NumberSequencePerfectNumbersCheckNumber_numbersequence_check', {
      'member': 'perfect_numbers',
    }),
    ToolAlias('superperfect_numbers_numbersequence_check', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias(
      'NumberSequenceSuperPerfectNumbersCheckNumber_numbersequence_check',
      {'member': 'superperfect_numbers'},
    ),
    ToolAlias('pseudoperfect_numbers_numbersequence_check', {
      'member': 'pseudoperfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePrimaryPseudoPerfectNumbersCheckNumber_numbersequence_check',
      {'member': 'pseudoperfect_numbers'},
    ),
    ToolAlias('weird_numbers_numbersequence_check', {
      'member': 'weird_numbers',
    }),
    ToolAlias('NumberSequenceWeirdNumbersCheckNumber_numbersequence_check', {
      'member': 'weird_numbers',
    }),
    ToolAlias('sublime_numbers_numbersequence_check', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('NumberSequenceSublimeNumbersCheckNumber_numbersequence_check', {
      'member': 'sublime_numbers',
    }),
    ToolAlias('permutable_primes_numbersequence_check', {
      'member': 'permutable_primes',
    }),
    ToolAlias(
      'NumberSequencePermutablePrimesCheckNumber_numbersequence_check',
      {'member': 'permutable_primes'},
    ),
    ToolAlias('memorable_primes_numbersequence_check', {
      'member': 'memorable_primes',
    }),
    ToolAlias('NumberSequenceMemorablePrimesCheckNumber_numbersequence_check', {
      'member': 'memorable_primes',
    }),
    ToolAlias('memorable_primes_indexes_numbersequence_check', {
      'member': 'memorable_primes_indexes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesIndexesCheckNumber_numbersequence_check',
      {'member': 'memorable_primes_indexes'},
    ),
    ToolAlias('lucky_numbers_numbersequence_check', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('NumberSequenceLuckyNumbersCheckNumber_numbersequence_check', {
      'member': 'lucky_numbers',
    }),
    ToolAlias('happy_numbers_numbersequence_check', {
      'member': 'happy_numbers',
    }),
    ToolAlias('NumberSequenceHappyNumbersCheckNumber_numbersequence_check', {
      'member': 'happy_numbers',
    }),
    ToolAlias('bell_numbersequence_check', {'member': 'bell'}),
    ToolAlias('NumberSequenceBellCheckNumber_numbersequence_check', {
      'member': 'bell',
    }),
    ToolAlias('catalan_numbersequence_check', {'member': 'catalan'}),
    ToolAlias('NumberSequenceCatalanCheckNumber_numbersequence_check', {
      'member': 'catalan',
    }),
    ToolAlias('jacobsthal_numbersequence_check', {'member': 'jacobsthal'}),
    ToolAlias('NumberSequenceJacobsthalCheckNumber_numbersequence_check', {
      'member': 'jacobsthal',
    }),
    ToolAlias('jacobsthal_lucas_numbersequence_check', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('NumberSequenceJacobsthalLucasCheckNumber_numbersequence_check', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias('jacobsthal_oblong_numbersequence_check', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias(
      'NumberSequenceJacobsthalOblongCheckNumber_numbersequence_check',
      {'member': 'jacobsthal_oblong'},
    ),
    ToolAlias('lucas_numbersequence_check', {'member': 'lucas'}),
    ToolAlias('NumberSequenceLucasCheckNumber_numbersequence_check', {
      'member': 'lucas',
    }),
    ToolAlias('pell_numbersequence_check', {'member': 'pell'}),
    ToolAlias('NumberSequencePellCheckNumber_numbersequence_check', {
      'member': 'pell',
    }),
    ToolAlias('pell_lucas_numbersequence_check', {'member': 'pell_lucas'}),
    ToolAlias('NumberSequencePellLucasCheckNumber_numbersequence_check', {
      'member': 'pell_lucas',
    }),
    ToolAlias('recaman_numbersequence_check', {'member': 'recaman'}),
    ToolAlias('NumberSequenceRecamanCheckNumber_numbersequence_check', {
      'member': 'recaman',
    }),
    ToolAlias('lychrel_numbers_numbersequence_check', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('NumberSequenceLychrelCheckNumber_numbersequence_check', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias('sphenicnumbers_numbersequence_check', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('NumberSequenceSphenicNumbersCheckNumber_numbersequence_check', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias('carmichaelnumbers_numbersequence_check', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias(
      'NumberSequenceCarmichaelNumbersCheckNumber_numbersequence_check',
      {'member': 'carmichaelnumbers'},
    ),
    ToolAlias('taxicabnumbers_numbersequence_check', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('NumberSequenceTaxicabNumbersCheckNumber_numbersequence_check', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias('harshadnumbers_numbersequence_check', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('NumberSequenceHarshadNumbersCheckNumber_numbersequence_check', {
      'member': 'harshadnumbers',
    }),
    ToolAlias('lonelynumbers_numbersequence_check', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('NumberSequenceLonelyNumbersCheckNumber_numbersequence_check', {
      'member': 'lonelynumbers',
    }),
    ToolAlias('palindromeprimes_numbersequence_check', {
      'member': 'palindromeprimes',
    }),
    ToolAlias(
      'NumberSequencePalindromePrimesCheckNumber_numbersequence_check',
      {'member': 'palindromeprimes'},
    ),
    ToolAlias('suitablenumbers_numbersequence_check', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('NumberSequenceSuitableNumbersCheckNumber_numbersequence_check', {
      'member': 'suitablenumbers',
    }),
    ToolAlias('busy_beaver_numbersequence_check', {'member': 'busy_beaver'}),
    ToolAlias('NumberSequenceBusyBeaverCheckNumber_numbersequence_check', {
      'member': 'busy_beaver',
    }),
    ToolAlias('lookandsay_numbersequence_check', {'member': 'lookandsay'}),
    ToolAlias('NumberSequenceLookAndSayCheckNumber_numbersequence_check', {
      'member': 'lookandsay',
    }),
  ],
  titleKey: 'tool.numbersequence_check',
  descriptionKey: 'numbersequence_check.description',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'number',
      'numbersequence_check.number',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['numbersequence_check.keywords'],
  groups: ['group.numbers'],
  order: 30,
  licenses: numberSequenceLicenses,
);
