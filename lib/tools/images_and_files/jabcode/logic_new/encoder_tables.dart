part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

/// `jab_default_palette[]` – Standardfarbpalette in RGB.
const List<int> _jabDefaultPalette = [
  0, 0, 0, // 0: black
  0, 0, 255, // 1: blue
  0, 255, 0, // 2: green
  0, 255, 255, // 3: cyan
  255, 0, 0, // 4: red
  255, 0, 255, // 5: magenta
  255, 255, 0, // 6: yellow
  255, 255, 255, // 7: white
];

/// `master_palette_placement_index[4][8]`
const List<List<int>> _masterPalettePlacementIndex = [
  [0, 3, 5, 6, 1, 2, 4, 7],
  [0, 6, 5, 3, 1, 2, 4, 7],
  [6, 0, 5, 3, 1, 2, 4, 7],
  [3, 0, 5, 6, 1, 2, 4, 7],
];

/// `slave_palette_placement_index[8]`
const List<int> _slavePalettePlacementIndex = [3, 6, 5, 0, 1, 2, 4, 7];

/// Finder pattern core color index (Standardpalette)
const int _fp0CoreColor = 0;
const int _fp1CoreColor = 0;
const int _fp2CoreColor = 6;
const int _fp3CoreColor = 3;

/// Alignment pattern core color index (Standardpalette)
const int _ap0CoreColor = 3;
const int _ap1CoreColor = 3;
const int _ap2CoreColor = 3;
const int _ap3CoreColor = 3;
const int _apxCoreColor = 6;

/// `fp0_core_color_index[]` .. `fp3_core_color_index[]`
const List<int> _fp0CoreColorIndex = [0, 0, _fp0CoreColor, 0, 0, 0, 0, 0];
const List<int> _fp1CoreColorIndex = [0, 0, _fp1CoreColor, 0, 0, 0, 0, 0];
const List<int> _fp2CoreColorIndex = [0, 2, _fp2CoreColor, 14, 30, 60, 124, 252];
const List<int> _fp3CoreColorIndex = [0, 3, _fp3CoreColor, 3, 7, 15, 15, 31];

/// `apn_core_color_index[]` / `apx_core_color_index[]`
const List<int> _apnCoreColorIndex = [0, 3, _ap0CoreColor, 3, 7, 15, 15, 31];
const List<int> _apxCoreColorIndex = [0, 2, _apxCoreColor, 14, 30, 60, 124, 252];

/// Finder-pattern-Typen
const int _fp0 = 0, _fp1 = 1, _fp2 = 2, _fp3 = 3;

/// Alignment-pattern-Typen
const int _ap0 = 0, _ap1 = 1, _ap2 = 2, _ap3 = 3, _apx = 4;

/// `jab_code` – Code-Parameter (Layout des Gesamtcodes über alle Symbole).
class _JabCode {
  int dimension = 0;
  _JabVector2d codeSize = _JabVector2d(0, 0);
  int minX = 0;
  int minY = 0;
  int rows = 0;
  int cols = 0;
  List<int> rowHeight = const [];
  List<int> colWidth = const [];
}

/// `jab_symbol_pos[MAX_SYMBOL_NUMBER]` – Dekodierreihenfolge kaskadierter Symbole.
const List<List<int>> _jabSymbolPosRaw = [
  [0, 0],
  [0, -1], [0, 1], [-1, 0], [1, 0], [0, -2], [-1, -1], [1, -1], [0, 2], [-1, 1], [1, 1],
  [-2, 0], [2, 0], [0, -3], [-1, -2], [1, -2], [-2, -1], [2, -1], [0, 3], [-1, 2], [1, 2],
  [-2, 1], [2, 1], [-3, 0], [3, 0], [0, -4], [-1, -3], [1, -3], [-2, -2], [2, -2], [-3, -1],
  [3, -1], [0, 4], [-1, 3], [1, 3], [-2, 2], [2, 2], [-3, 1], [3, 1], [-4, 0], [4, 0],
  [0, -5], [-1, -4], [1, -4], [-2, -3], [2, -3], [-3, -2], [3, -2], [-4, -1], [4, -1], [0, 5],
  [-1, 4], [1, 4], [-2, 3], [2, 3], [-3, 2], [3, 2], [-4, 1], [4, 1], [-5, 0], [5, 0],
];
final List<_JabVector2d> _jabSymbolPos =
    _jabSymbolPosRaw.map((p) => _JabVector2d(p[0], p[1])).toList();

/// `nc_color_encode_table[8][2]`
const List<List<int>> _ncColorEncodeTable = [
  [0, 0], [0, 3], [0, 6], [3, 0], [3, 3], [3, 6], [6, 0], [6, 3],
];

/// `jab_enconing_table[MAX_SIZE_ENCODING_MODE][JAB_ENCODING_MODES]`
const List<List<int>> _jabEncodingTable = [
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 16, -1],
  [-1, -1, -1, -1, 17, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -19, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [0, 0, 0, -1, -1, 0], [-1, -1, -1, 0, -1, -1], [-1, -1, -1, 1, -1, -1],
  [-1, -1, -1, -1, 0, -1], [-1, -1, -1, 2, -1, -1], [-1, -1, -1, 3, -1, -1], [-1, -1, -1, 4, -1, -1], [-1, -1, -1, 5, -1, -1],
  [-1, -1, -1, 6, -1, -1], [-1, -1, -1, 7, -1, -1], [-1, -1, -1, -1, 1, -1], [-1, -1, -1, -1, 2, -1], [-1, -1, 11, 8, -20, -1],
  [-1, -1, -1, 9, -1, -1], [-1, -1, 12, 10, -21, -1], [-1, -1, -1, 11, -1, -1], [-1, -1, 1, -1, -1, 1], [-1, -1, 2, -1, -1, 2],
  [-1, -1, 3, -1, -1, 3], [-1, -1, 4, -1, -1, 4], [-1, -1, 5, -1, -1, 5], [-1, -1, 6, -1, -1, 6], [-1, -1, 7, -1, -1, 7],
  [-1, -1, 8, -1, -1, 8], [-1, -1, 9, -1, -1, 9], [-1, -1, 10, -1, -1, 10], [-1, -1, -1, 12, -22, -1], [-1, -1, -1, 13, -1, -1],
  [-1, -1, -1, -1, 3, -1], [-1, -1, -1, -1, 4, -1], [-1, -1, -1, -1, 5, -1], [-1, -1, -1, 14, -1, -1], [-1, -1, -1, 15, -1, -1],
  [1, -1, -1, -1, -1, 11], [2, -1, -1, -1, -1, 12], [3, -1, -1, -1, -1, 13], [4, -1, -1, -1, -1, 14], [5, -1, -1, -1, -1, 15],
  [6, -1, -1, -1, -1, 16], [7, -1, -1, -1, -1, 17], [8, -1, -1, -1, -1, 18], [9, -1, -1, -1, -1, 19], [10, -1, -1, -1, -1, 20],
  [11, -1, -1, -1, -1, 21], [12, -1, -1, -1, -1, 22], [13, -1, -1, -1, -1, 23], [14, -1, -1, -1, -1, 24], [15, -1, -1, -1, -1, 25],
  [16, -1, -1, -1, -1, 26], [17, -1, -1, -1, -1, 27], [18, -1, -1, -1, -1, 28], [19, -1, -1, -1, -1, 29], [20, -1, -1, -1, -1, 30],
  [21, -1, -1, -1, -1, 31], [22, -1, -1, -1, -1, 32], [23, -1, -1, -1, -1, 33], [24, -1, -1, -1, -1, 34], [25, -1, -1, -1, -1, 35],
  [26, -1, -1, -1, -1, 36], [-1, -1, -1, -1, 6, -1], [-1, -1, -1, -1, 7, -1], [-1, -1, -1, -1, 8, -1], [-1, -1, -1, -1, 9, -1],
  [-1, -1, -1, -1, 10, -1], [-1, -1, -1, -1, 11, -1], [-1, 1, -1, -1, -1, 37], [-1, 2, -1, -1, -1, 38], [-1, 3, -1, -1, -1, 39],
  [-1, 4, -1, -1, -1, 40], [-1, 5, -1, -1, -1, 41], [-1, 6, -1, -1, -1, 42], [-1, 7, -1, -1, -1, 43], [-1, 8, -1, -1, -1, 44],
  [-1, 9, -1, -1, -1, 45], [-1, 10, -1, -1, -1, 46], [-1, 11, -1, -1, -1, 47], [-1, 12, -1, -1, -1, 48], [-1, 13, -1, -1, -1, 49],
  [-1, 14, -1, -1, -1, 50], [-1, 15, -1, -1, -1, 51], [-1, 16, -1, -1, -1, 52], [-1, 17, -1, -1, -1, 53], [-1, 18, -1, -1, -1, 54],
  [-1, 19, -1, -1, -1, 55], [-1, 20, -1, -1, -1, 56], [-1, 21, -1, -1, -1, 57], [-1, 22, -1, -1, -1, 58], [-1, 23, -1, -1, -1, 59],
  [-1, 24, -1, -1, -1, 60], [-1, 25, -1, -1, -1, 61], [-1, 26, -1, -1, -1, 62], [-1, -1, -1, -1, 12, -1], [-1, -1, -1, -1, 13, -1],
  [-1, -1, -1, -1, 14, -1], [-1, -1, -1, -1, 15, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 23, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 24, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 25, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 26, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, 27, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 28, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 29, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 30, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, 31, -1], [-1, -1, -1, -1, -1, -1], [-1, -1, -1, -1, -1, -1],
  [-1, -1, -1, -1, -1, -1],
];

const int _encMaxSwitch = _encMax; // ENC_MAX aus jab_types.dart

/// `latch_shift_to[14][14]` – „First latch then shift“.
const List<List<int>> _latchShiftTo = [
  [0,5,5,_encMaxSwitch,_encMaxSwitch,5,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,5,7,_encMaxSwitch,11],
  [7,0,5,_encMaxSwitch,_encMaxSwitch,5,_encMaxSwitch,5,_encMaxSwitch,_encMaxSwitch,5,7,_encMaxSwitch,11],
  [4,6,0,_encMaxSwitch,_encMaxSwitch,9,_encMaxSwitch,6,_encMaxSwitch,_encMaxSwitch,4,6,_encMaxSwitch,10],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch],
  [8,13,13,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,8,8,_encMaxSwitch,12],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,0,_encMaxSwitch,_encMaxSwitch,0,0],
  [0,5,5,_encMaxSwitch,_encMaxSwitch,5,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,5,7,_encMaxSwitch,11],
  [7,0,5,_encMaxSwitch,_encMaxSwitch,5,_encMaxSwitch,5,_encMaxSwitch,_encMaxSwitch,5,7,_encMaxSwitch,11],
  [4,6,0,_encMaxSwitch,_encMaxSwitch,9,_encMaxSwitch,6,_encMaxSwitch,_encMaxSwitch,4,6,_encMaxSwitch,10],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch],
  [8,13,13,_encMaxSwitch,_encMaxSwitch,0,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,8,8,_encMaxSwitch,12],
  [_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,_encMaxSwitch,0,0,0,0,_encMaxSwitch,_encMaxSwitch,0,0],
];

/// Encoding-Reihenfolge: 1.upper 2.lower 3.numeric 4.punct 5.mixed 6.alphanumeric 7.byte
/// `character_size[7]`
const List<int> _characterSize = [5, 5, 4, 4, 5, 6, 8];

/// `mode_switch[7][16]` – erst latch, dann shift-to; letzte zwei: ECI und FNC1.
const List<List<int>> _modeSwitch = [
  [-1,28,29,-1,-1,30,-1,-1,-1,-1,27,125,-1,124,126,-1],
  [126,-1,29,-1,-1,30,-1,28,-1,127,27,125,-1,124,-1,127],
  [14,63,-1,-1,-1,478,-1,62,-1,-1,13,61,-1,60,-1,-1],
  [-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
  [-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
  [255,8188,8189,-1,-1,-1,-1,-1,-1,-1,254,253,-1,252,-1,-1],
  [-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
];

/// `ecclevel2coderate[11]`
const List<double> _ecclevel2coderate = [
  0.55, 0.63, 0.57, 0.55, 0.50, 0.43, 0.34, 0.25, 0.20, 0.17, 0.14,
];

/// `ecclevel2wcwr[11][2]`
const List<List<int>> _ecclevel2wcwr = [
  [4, 9], [3, 8], [3, 7], [4, 9], [3, 6], [4, 7], [4, 6], [3, 4], [4, 5], [5, 6], [6, 7],
];

/// `jab_ap_pos[32][9]` – Positionen der Finder-/Alignment-Muster (Seitenversion 1–32)
const List<List<int>> _jabApPos = [
  [4, 18, 0, 0, 0, 0, 0, 0, 0],
  [4, 22, 0, 0, 0, 0, 0, 0, 0],
  [4, 26, 0, 0, 0, 0, 0, 0, 0],
  [4, 30, 0, 0, 0, 0, 0, 0, 0],
  [4, 34, 0, 0, 0, 0, 0, 0, 0],
  [4, 17, 38, 0, 0, 0, 0, 0, 0],
  [4, 20, 42, 0, 0, 0, 0, 0, 0],
  [4, 23, 46, 0, 0, 0, 0, 0, 0],
  [4, 26, 50, 0, 0, 0, 0, 0, 0],
  [4, 14, 32, 54, 0, 0, 0, 0, 0],
  [4, 17, 39, 58, 0, 0, 0, 0, 0],
  [4, 20, 46, 62, 0, 0, 0, 0, 0],
  [4, 23, 44, 66, 0, 0, 0, 0, 0],
  [4, 26, 37, 51, 70, 0, 0, 0, 0],
  [4, 14, 36, 58, 74, 0, 0, 0, 0],
  [4, 17, 39, 56, 78, 0, 0, 0, 0],
  [4, 20, 42, 63, 82, 0, 0, 0, 0],
  [4, 23, 38, 54, 70, 86, 0, 0, 0],
  [4, 26, 38, 56, 77, 90, 0, 0, 0],
  [4, 14, 33, 53, 72, 94, 0, 0, 0],
  [4, 17, 38, 59, 79, 98, 0, 0, 0],
  [4, 20, 36, 53, 70, 86, 102, 0, 0],
  [4, 23, 36, 55, 74, 93, 106, 0, 0],
  [4, 26, 36, 58, 79, 100, 110, 0, 0],
  [4, 14, 36, 58, 80, 92, 114, 0, 0],
  [4, 17, 34, 52, 70, 88, 99, 118, 0],
  [4, 20, 37, 54, 72, 89, 106, 122, 0],
  [4, 23, 38, 56, 74, 92, 113, 126, 0],
  [4, 26, 36, 58, 78, 98, 120, 130, 0],
  [4, 14, 32, 49, 67, 84, 102, 112, 134],
  [4, 17, 35, 53, 71, 89, 107, 119, 138],
  [4, 20, 38, 55, 73, 91, 108, 126, 142],
];

/// `jab_ap_num[32]`
const List<int> _jabApNum = [
  2, 2, 2, 2, 2,
  3, 3, 3, 3,
  4, 4, 4, 4,
  5, 5, 5, 5,
  6, 6, 6, 6,
  7, 7, 7, 7,
  8, 8, 8, 8,
  9, 9, 9,
];

/// `MASTER_METADATA_X` / `MASTER_METADATA_Y` (aus decoder.h, gemeinsam
/// von Encoder und Decoder genutzt)
const int _masterMetadataX = 6;
const int _masterMetadataY = 1;

/// `slave_palette_position[32]` (aus decoder.h)
final List<_JabVector2d> _slavePalettePosition = [
  _JabVector2d(4, 5), _JabVector2d(4, 6), _JabVector2d(4, 7), _JabVector2d(4, 8),
  _JabVector2d(4, 9), _JabVector2d(4, 10), _JabVector2d(4, 11), _JabVector2d(4, 12),
  _JabVector2d(5, 12), _JabVector2d(5, 11), _JabVector2d(5, 10), _JabVector2d(5, 9),
  _JabVector2d(5, 8), _JabVector2d(5, 7), _JabVector2d(5, 6), _JabVector2d(5, 5),
  _JabVector2d(6, 5), _JabVector2d(6, 6), _JabVector2d(6, 7), _JabVector2d(6, 8),
  _JabVector2d(6, 9), _JabVector2d(6, 10), _JabVector2d(6, 11), _JabVector2d(6, 12),
  _JabVector2d(7, 12), _JabVector2d(7, 11), _JabVector2d(7, 10), _JabVector2d(7, 9),
  _JabVector2d(7, 8), _JabVector2d(7, 7), _JabVector2d(7, 6), _JabVector2d(7, 5),
];
