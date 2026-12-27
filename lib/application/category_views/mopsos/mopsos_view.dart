import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/category_views/icon_tool_table.dart';
import 'package:gc_wizard/application/category_views/selector_lists/apparent_temperature_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/base_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/easter_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/hash_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/morse_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/pi_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/primes_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/roman_numbers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/symbol_table_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/vanity_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/vigenere_selection.dart';
import 'package:gc_wizard/tools/coords/coordinate_averaging/widget/coordinate_averaging.dart';
import 'package:gc_wizard/tools/coords/distance_and_bearing/widget/distancebearing_geodetic.dart';
import 'package:gc_wizard/tools/coords/format_converter/widget/format_converter.dart';
import 'package:gc_wizard/tools/coords/intersect_lines/intersect_bearings/widget/intersect_bearings.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_view.dart';
import 'package:gc_wizard/tools/coords/waypoint_projection/widget/waypoint_projection_geodetic.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/adfgvx/widget/adfgvx.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/affine/widget/affine.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/alphabet_values/widget/alphabet_values.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/battleship/widget/battleship.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/caesar/widget/caesar.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/chao/widget/chao.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/enigma/widget/enigma.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/brainfk/widget/brainfk.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kenny/widget/kenny.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/one_time_pad/widget/one_time_pad.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/playfair/widget/playfair.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rail_fence/widget/rail_fence.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rc4/widget/rc4.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/roman_numbers/chronogram/widget/chronogram.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/solitaire/widget/solitaire.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/text_analysis/widget/text_analysis.dart';
import 'package:gc_wizard/tools/formula_solver/widget/formula_solver_formulagroups.dart';
import 'package:gc_wizard/tools/games/sudoku/widget/sudoku_solver.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/widget/gcwizard_script.dart';
import 'package:gc_wizard/tools/images_and_files/qr_code/widget/qr_code.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/sun_rise_set/widget/sun_rise_set.dart';
import 'package:gc_wizard/tools/science_and_technology/ballistics/widget/ballistics.dart';
import 'package:gc_wizard/tools/science_and_technology/celestial_navigation/widget/celestial_navigation.dart';
import 'package:gc_wizard/tools/science_and_technology/numeral_bases/widget/numeral_bases.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/widget/unit_converter.dart';

/// The tools of Mopsos (https://mopsos.net/index-alt.html) and their GC Wizard counterparts
const _MOPSOS_ENTRIES = [
  // Koordinaten
  IconToolEntry('logger', null, title: 'Loggen'),
  IconToolEntry('script', GCWizardScript), // Script
  IconToolEntry('calculator', FormulaSolverFormulaGroups), // Rechner
  IconToolEntry('distance', DistanceBearingGeodetic), // Entfernung
  IconToolEntry('projection', WaypointProjectionGeodetic), // Projektion
  IconToolEntry('crossbearing', IntersectBearings), // Kreuzpeilung
  IconToolEntry('coordinates', FormatConverter), // Umformung
  IconToolEntry('locator', CoordinateAveraging), // Locator
  IconToolEntry('numeralbases', NumeralBases), // Basis
  IconToolEntry('units', UnitConverter), // Einheiten
  IconToolEntry('throw', Ballistics), // Weitwurf
  IconToolEntry('celestialnavigation', CelestialNavigation), // Höhendifferenzverfahren

  // Chiffre
  IconToolEntry('caesar', Caesar), // Caesar
  IconToolEntry('alpha', AlphabetValues), // Alpha
  IconToolEntry('affine', Affine), // Affine
  IconToolEntry('railfence', RailFence), // Latten
  // digits are encoded as number of letters, so counting the letters decodes the text
  IconToolEntry('num2asc', TextAnalysis), // Ziffern zu Buchstaben
  IconToolEntry('battleship', Battleship), // Schiffe versenken
  IconToolEntry('vigenere', VigenereSelection), // Vigenere
  IconToolEntry('chaocipher', Chao), // Chaocipher
  IconToolEntry('solitaire', Solitaire), // Solitaire
  IconToolEntry('adfgvx', ADFGVX), // ADFG(V)X
  IconToolEntry('playfair', Playfair), // Playfair
  IconToolEntry('onetimepad', OneTimePad), // OneTimePad
  IconToolEntry('ronscode', RC4), // Ron's Code
  IconToolEntry('brainfuck', Brainfk), // Brain Fuck
  IconToolEntry('correlation', null, title: 'Korrelation'),
  IconToolEntry('enigma', Enigma), // Enigma
  IconToolEntry('turing', null, title: 'Alan Turing'),
  IconToolEntry('kenny', Kenny), // Kenny's Code
  IconToolEntry('hash', HashSelection), // Hash
  IconToolEntry('basexx', BaseSelection), // BaseXX
  IconToolEntry('morse', MorseSelection), // Morsen
  IconToolEntry('phonekeys', VanitySelection), // Tasten
  IconToolEntry('roman', RomanNumbersSelection), // Römisch
  IconToolEntry('chronogram', Chronogram), // Chronogramm
  IconToolEntry('datamatrix', QrCode), // Datamatrix

  // Sammelsurium
  IconToolEntry('table', SymbolTableSelection), // Tabelle
  IconToolEntry('pi', PiSelection), // Pi
  IconToolEntry('primes', PrimesSelection), // Primzahl
  IconToolEntry('easter', EasterSelection), // Ostern
  IconToolEntry('sunset', SunRiseSet), // Sunset
  IconToolEntry('sudoku', SudokuSolver), // Sudoku
  IconToolEntry('windchill', ApparentTemperatureSelection), // Windchill
  IconToolEntry('maps', MapView), // Karten
  IconToolEntry('telephone', null, title: 'Telefon'),
  IconToolEntry('sms', null, title: 'SMS'),
];

class MopsosView extends StatelessWidget {
  const MopsosView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const IconToolTable(
      iconPath: 'lib/application/category_views/mopsos/icons/',
      entries: _MOPSOS_ENTRIES,
    );
  }
}
