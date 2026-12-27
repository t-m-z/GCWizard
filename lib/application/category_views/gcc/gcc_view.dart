import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/category_views/icon_tool_table.dart';
import 'package:gc_wizard/application/category_views/gcc/tables/gcc_symbols_selection.dart';
import 'package:gc_wizard/application/category_views/gcc/tables/gcc_tables_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/astronomy_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/base_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/bcd_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/colors_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/coords_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/crosssum_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/dna_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/e_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/hash_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/periodic_table_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/phi_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/pi_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/primes_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/resistor_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/roman_numbers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/rotation_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/scrabble_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/vanity_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/vigenere_selection.dart';
import 'package:gc_wizard/application/main_menu/about.dart';
import 'package:gc_wizard/application/settings/widget/settings_coordinates.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/adfgvx/widget/adfgvx.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/affine/widget/affine.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/alphabet_values/widget/alphabet_values.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/atbash/widget/atbash.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bacon/widget/bacon.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/caesar/widget/caesar.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/chao/widget/chao.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/charsets/ascii_values/widget/ascii_values.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/enigma/widget/enigma.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/brainfk/widget/brainfk.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/deadfish/widget/deadfish.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gade/widget/gade.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gc_code/widget/gc_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gray/widget/gray.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/homophone/widget/homophone.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kamasutra/widget/kamasutra.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kenny/widget/kenny.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/pig_latin/widget/pig_latin.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/morse/widget/morse.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/one_time_pad/widget/one_time_pad.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/playfair/widget/playfair.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/polybios/widget/polybios.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rail_fence/widget/rail_fence.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rc4/widget/rc4.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/reverse/widget/reverse.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot13/widget/rot13.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rotation_general/widget/rotation_general.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rsa/rsa/widget/rsa.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/skytale/widget/skytale.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/solitaire/widget/solitaire.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/substitution/widget/substitution.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/tap_code/widget/tap_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/tapir/widget/tapir.dart';
import 'package:gc_wizard/tools/formula_solver/widget/formula_solver_formulagroups.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/heat_index/widget/heat_index.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/windchill/widget/windchill.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/permutation/widget/permutation.dart';
import 'package:gc_wizard/tools/science_and_technology/numeral_bases/widget/numeral_bases.dart';
import 'package:gc_wizard/tools/science_and_technology/projectiles/widget/projectiles.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/z22/widget/z22.dart';

const _GCC_ENTRIES = [
  IconToolEntry('adfgvx', ADFGVX),
  IconToolEntry('affine', Affine),
  IconToolEntry('ascii', ASCIIValues),
  IconToolEntry('astronomy', AstronomySelection),
  IconToolEntry('atbash', Atbash),
  IconToolEntry('bacon', Bacon),
  IconToolEntry('base', BaseSelection),
  IconToolEntry('bcd', BCDSelection),
  IconToolEntry('brainfck', Brainfk),
  IconToolEntry('asciivalues', AlphabetValues),
  IconToolEntry('caesar', Caesar),
  IconToolEntry('chaocipher', Chao),
  IconToolEntry('deadfish', Deadfish),
  IconToolEntry('dna', DNASelection),
  IconToolEntry('euler', ESelection),
  IconToolEntry('enigma', Enigma),
  IconToolEntry('substitution', Substitution),
  IconToolEntry('color', ColorsSelection),
  IconToolEntry('formula', FormulaSolverFormulaGroups),
  IconToolEntry('gade', Gade),
  IconToolEntry('gccode', GCCode),
  IconToolEntry('projectiles', Projectiles),
  IconToolEntry('gray', Gray),
  IconToolEntry('hash', HashSelection),
  IconToolEntry('rot13', Rot13),
  IconToolEntry('heatindex', HeatIndex),
  IconToolEntry('homophone', Homophone),
  IconToolEntry('kamasutra', Kamasutra),
  IconToolEntry('kenny', Kenny),
  IconToolEntry('tapcode', TapCode),
  IconToolEntry('coordinates', CoordsSelection),
  IconToolEntry('railfence', RailFence),
  IconToolEntry('morse', Morse),
  IconToolEntry('symbols', GCCSymbolsSelection, title: 'MyGeoTools'),
  IconToolEntry('onetimepad', OneTimePad),
  IconToolEntry('periodictable', PeriodicTableSelection),
  IconToolEntry('permutation', Permutation),
  IconToolEntry('phi', PhiSelection),
  IconToolEntry('pi', PiSelection),
  IconToolEntry('piglatin', PigLatin),
  IconToolEntry('playfair', Playfair),
  IconToolEntry('polybios', Polybios),
  IconToolEntry('primes', PrimesSelection),
  IconToolEntry('sum', CrossSumSelection),
  IconToolEntry('rc4', RC4),
  IconToolEntry('rotx', RotationSelection),
  IconToolEntry('rotation', RotationGeneral),
  IconToolEntry('rsa', RSA, titleKey: 'rsa_selection_title'),
  IconToolEntry('roman', RomanNumbersSelection),
  IconToolEntry('scrabble', ScrabbleSelection),
  IconToolEntry('scytale', Skytale),
  IconToolEntry('solitaire', Solitaire),
  IconToolEntry('tables', GCCTableSelection),
  IconToolEntry('tapir', Tapir),
  IconToolEntry('telephone', VanitySelection),
  IconToolEntry('reverse', Reverse),
  IconToolEntry('vigenere', VigenereSelection),
  IconToolEntry('resistor', ResistorSelection),
  IconToolEntry('windchill', Windchill),
  IconToolEntry('numbersystem', NumeralBases),
  IconToolEntry('z22', Z22),
  IconToolEntry('settings', CoordinatesSettings),
  IconToolEntry('about', About, titleKey: 'about_version'),
];

class GCCView extends StatelessWidget {
  const GCCView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const IconToolTable(
      iconPath: 'lib/application/category_views/gcc/icons/',
      entries: _GCC_ENTRIES,
    );
  }
}
