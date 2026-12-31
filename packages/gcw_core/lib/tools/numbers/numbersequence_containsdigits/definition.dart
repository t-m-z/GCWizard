/// Die erste Zahl einer Folge, die eine Ziffernfolge enthält: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequenceContainsDigitsDefinition = ToolDefinition(
  id: 'numbersequence_containsdigits',
  aliases: [
    ToolAlias('factorial_numbersequence_containsdigits', {
      'member': 'factorial',
    }),
    ToolAlias(
      'NumberSequenceFactorialContainsDigits_numbersequence_containsdigits',
      {'member': 'factorial'},
    ),
    ToolAlias('fibonacci_numbersequence_containsdigits', {
      'member': 'fibonacci',
    }),
    ToolAlias(
      'NumberSequenceFibonacciContainsDigits_numbersequence_containsdigits',
      {'member': 'fibonacci'},
    ),
    ToolAlias('primes_numbersequence_containsdigits', {'member': 'primes'}),
    ToolAlias(
      'NumberSequencePrimesContainsDigits_numbersequence_containsdigits',
      {'member': 'primes'},
    ),
    ToolAlias('mersenne_numbersequence_containsdigits', {'member': 'mersenne'}),
    ToolAlias(
      'NumberSequenceMersenneContainsDigits_numbersequence_containsdigits',
      {'member': 'mersenne'},
    ),
    ToolAlias('mersenne_primes_numbersequence_containsdigits', {
      'member': 'mersenne_primes',
    }),
    ToolAlias(
      'NumberSequenceMersennePrimesContainsDigits_numbersequence_containsdigits',
      {'member': 'mersenne_primes'},
    ),
    ToolAlias('mersenne_exponents_numbersequence_containsdigits', {
      'member': 'mersenne_exponents',
    }),
    ToolAlias(
      'NumberSequenceMersenneExponentsContainsDigits_numbersequence_containsdigits',
      {'member': 'mersenne_exponents'},
    ),
    ToolAlias('mersenne_fermat_numbersequence_containsdigits', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias('mersenne-fermat_numbersequence_containsdigits', {
      'member': 'mersenne_fermat',
    }),
    ToolAlias(
      'NumberSequenceMersenneFermatContainsDigits_numbersequence_containsdigits',
      {'member': 'mersenne_fermat'},
    ),
    ToolAlias('fermat_numbersequence_containsdigits', {'member': 'fermat'}),
    ToolAlias(
      'NumberSequenceFermatContainsDigits_numbersequence_containsdigits',
      {'member': 'fermat'},
    ),
    ToolAlias('perfect_numbers_numbersequence_containsdigits', {
      'member': 'perfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePerfectNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'perfect_numbers'},
    ),
    ToolAlias('superperfect_numbers_numbersequence_containsdigits', {
      'member': 'superperfect_numbers',
    }),
    ToolAlias(
      'NumberSequenceSuperPerfectNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'superperfect_numbers'},
    ),
    ToolAlias('pseudoperfect_numbers_numbersequence_containsdigits', {
      'member': 'pseudoperfect_numbers',
    }),
    ToolAlias(
      'NumberSequencePrimaryPseudoPerfectNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'pseudoperfect_numbers'},
    ),
    ToolAlias('weird_numbers_numbersequence_containsdigits', {
      'member': 'weird_numbers',
    }),
    ToolAlias(
      'NumberSequenceWeirdNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'weird_numbers'},
    ),
    ToolAlias('sublime_numbers_numbersequence_containsdigits', {
      'member': 'sublime_numbers',
    }),
    ToolAlias(
      'NumberSequenceSublimeNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'sublime_numbers'},
    ),
    ToolAlias('permutable_primes_numbersequence_containsdigits', {
      'member': 'permutable_primes',
    }),
    ToolAlias(
      'NumberSequencePermutablePrimesContainsDigits_numbersequence_containsdigits',
      {'member': 'permutable_primes'},
    ),
    ToolAlias('memorable_primes_numbersequence_containsdigits', {
      'member': 'memorable_primes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesContainsDigits_numbersequence_containsdigits',
      {'member': 'memorable_primes'},
    ),
    ToolAlias('memorable_primes_indexes_numbersequence_containsdigits', {
      'member': 'memorable_primes_indexes',
    }),
    ToolAlias(
      'NumberSequenceMemorablePrimesIndexesContainsDigits_numbersequence_containsdigits',
      {'member': 'memorable_primes_indexes'},
    ),
    ToolAlias('lucky_numbers_numbersequence_containsdigits', {
      'member': 'lucky_numbers',
    }),
    ToolAlias(
      'NumberSequenceLuckyNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'lucky_numbers'},
    ),
    ToolAlias('happy_numbers_numbersequence_containsdigits', {
      'member': 'happy_numbers',
    }),
    ToolAlias(
      'NumberSequenceHappyNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'happy_numbers'},
    ),
    ToolAlias('bell_numbersequence_containsdigits', {'member': 'bell'}),
    ToolAlias(
      'NumberSequenceBellContainsDigits_numbersequence_containsdigits',
      {'member': 'bell'},
    ),
    ToolAlias('catalan_numbersequence_containsdigits', {'member': 'catalan'}),
    ToolAlias(
      'NumberSequenceCatalanContainsDigits_numbersequence_containsdigits',
      {'member': 'catalan'},
    ),
    ToolAlias('jacobsthal_numbersequence_containsdigits', {
      'member': 'jacobsthal',
    }),
    ToolAlias(
      'NumberSequenceJacobsthalContainsDigits_numbersequence_containsdigits',
      {'member': 'jacobsthal'},
    ),
    ToolAlias('jacobsthal_lucas_numbersequence_containsdigits', {
      'member': 'jacobsthal_lucas',
    }),
    ToolAlias(
      'NumberSequenceJacobsthalLucasContainsDigits_numbersequence_containsdigits',
      {'member': 'jacobsthal_lucas'},
    ),
    ToolAlias('jacobsthal_oblong_numbersequence_containsdigits', {
      'member': 'jacobsthal_oblong',
    }),
    ToolAlias(
      'NumberSequenceJacobsthalOblongContainsDigits_numbersequence_containsdigits',
      {'member': 'jacobsthal_oblong'},
    ),
    ToolAlias('lucas_numbersequence_containsdigits', {'member': 'lucas'}),
    ToolAlias(
      'NumberSequenceLucasContainsDigits_numbersequence_containsdigits',
      {'member': 'lucas'},
    ),
    ToolAlias('pell_numbersequence_containsdigits', {'member': 'pell'}),
    ToolAlias(
      'NumberSequencePellContainsDigits_numbersequence_containsdigits',
      {'member': 'pell'},
    ),
    ToolAlias('pell_lucas_numbersequence_containsdigits', {
      'member': 'pell_lucas',
    }),
    ToolAlias(
      'NumberSequencePellLucasContainsDigits_numbersequence_containsdigits',
      {'member': 'pell_lucas'},
    ),
    ToolAlias('recaman_numbersequence_containsdigits', {'member': 'recaman'}),
    ToolAlias(
      'NumberSequenceRecamanContainsDigits_numbersequence_containsdigits',
      {'member': 'recaman'},
    ),
    ToolAlias('lychrel_numbers_numbersequence_containsdigits', {
      'member': 'lychrel_numbers',
    }),
    ToolAlias(
      'NumberSequenceLychrelContainsDigits_numbersequence_containsdigits',
      {'member': 'lychrel_numbers'},
    ),
    ToolAlias('sphenicnumbers_numbersequence_containsdigits', {
      'member': 'sphenicnumbers',
    }),
    ToolAlias(
      'NumberSequenceSphenicNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'sphenicnumbers'},
    ),
    ToolAlias('carmichaelnumbers_numbersequence_containsdigits', {
      'member': 'carmichaelnumbers',
    }),
    ToolAlias(
      'NumberSequenceCarmichaelNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'carmichaelnumbers'},
    ),
    ToolAlias('taxicabnumbers_numbersequence_containsdigits', {
      'member': 'taxicabnumbers',
    }),
    ToolAlias(
      'NumberSequenceTaxicabNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'taxicabnumbers'},
    ),
    ToolAlias('harshadnumbers_numbersequence_containsdigits', {
      'member': 'harshadnumbers',
    }),
    ToolAlias(
      'NumberSequenceHarshadNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'harshadnumbers'},
    ),
    ToolAlias('lonelynumbers_numbersequence_containsdigits', {
      'member': 'lonelynumbers',
    }),
    ToolAlias(
      'NumberSequenceLonelyNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'lonelynumbers'},
    ),
    ToolAlias('palindromeprimes_numbersequence_containsdigits', {
      'member': 'palindromeprimes',
    }),
    ToolAlias(
      'NumberSequencePalindromePrimesContainsDigits_numbersequence_containsdigits',
      {'member': 'palindromeprimes'},
    ),
    ToolAlias('suitablenumbers_numbersequence_containsdigits', {
      'member': 'suitablenumbers',
    }),
    ToolAlias(
      'NumberSequenceSuitableNumbersContainsDigits_numbersequence_containsdigits',
      {'member': 'suitablenumbers'},
    ),
    ToolAlias('busy_beaver_numbersequence_containsdigits', {
      'member': 'busy_beaver',
    }),
    ToolAlias(
      'NumberSequenceBusyBeaverContainsDigits_numbersequence_containsdigits',
      {'member': 'busy_beaver'},
    ),
    ToolAlias('lookandsay_numbersequence_containsdigits', {
      'member': 'lookandsay',
    }),
    ToolAlias(
      'NumberSequenceLookAndSayContainsDigits_numbersequence_containsdigits',
      {'member': 'lookandsay'},
    ),
  ],
  titleKey: 'tool.numbersequence_containsdigits',
  descriptionKey: 'numbersequence_containsdigits.description',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'digits',
      'numbersequence_containsdigits.digits',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['numbersequence_containsdigits.keywords'],
  groups: ['group.numbers'],
  order: 50,
  licenses: numberSequenceLicenses,
);
