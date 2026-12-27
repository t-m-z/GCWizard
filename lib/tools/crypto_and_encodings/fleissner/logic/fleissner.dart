import 'dart:math';

// Fleissner grille (turning grille)
//
// A square grille with an even edge length n has n * n / 4 holes. The text is written row by row into the holes,
// the grille is turned by 90 degrees (clockwise or counterclockwise), and so on. After four positions every
// cell has been used exactly once.
// The cipher text is read row by row. Longer texts use several squares.

const _HOLES = {'o', 'O', '0'};
const _GRILLE_HOLE = 'O';
const _GRILLE_CLOSED = 'X';
const _FILL_CHARACTERS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

const FLEISSNER_MIN_RANDOM_SIZE = 4;
const FLEISSNER_MAX_RANDOM_SIZE = 20;

enum FleissnerErrorCode {
  OK,
  GRILLE_EMPTY,
  GRILLE_NOT_SQUARE,
  GRILLE_ODD_SIZE,
  GRILLE_OVERLAPPING_HOLES,
  GRILLE_MISSING_HOLES,
  CIPHERTEXT_LENGTH
}

class FleissnerOutput {
  final String output;
  final String grille;
  final String grid;
  final FleissnerErrorCode errorCode;

  const FleissnerOutput(this.output, this.grille, this.grid, this.errorCode);
}

/// Every non-empty line is a row of the grille. o, O and 0 are holes, all other characters (even spaces) are closed.
List<List<bool>> _parseGrille(String grille) {
  return grille
      .split(RegExp(r'\r\n|\r|\n'))
      .where((line) => line.isNotEmpty)
      .map((line) => line.split('').map((char) => _HOLES.contains(char)).toList())
      .toList();
}

String _grilleToString(List<List<bool>> grille) {
  return grille.map((row) => row.map((hole) => hole ? _GRILLE_HOLE : _GRILLE_CLOSED).join()).join('\n');
}

List<List<bool>> _turnClockwise(List<List<bool>> grille) {
  var size = grille.length;
  return List.generate(size, (row) => List.generate(size, (column) => grille[size - 1 - column][row]));
}

List<List<bool>> _turnCounterclockwise(List<List<bool>> grille) {
  var size = grille.length;
  return List.generate(size, (row) => List.generate(size, (column) => grille[column][size - 1 - row]));
}

/// The turning direction does not matter for the validity of a grille.
FleissnerErrorCode validateFleissnerGrille(String grille) {
  return _validateGrille(_parseGrille(grille));
}

FleissnerErrorCode _validateGrille(List<List<bool>> grille) {
  if (grille.isEmpty) return FleissnerErrorCode.GRILLE_EMPTY;

  var size = grille.length;
  if (grille.any((row) => row.length != size)) return FleissnerErrorCode.GRILLE_NOT_SQUARE;
  if (size.isOdd) return FleissnerErrorCode.GRILLE_ODD_SIZE;

  var positions = _readingOrder(grille, true);
  if (positions.toSet().length != positions.length) return FleissnerErrorCode.GRILLE_OVERLAPPING_HOLES;
  if (positions.length != size * size) return FleissnerErrorCode.GRILLE_MISSING_HOLES;

  return FleissnerErrorCode.OK;
}

/// Cell indexes (row * size + column) in the order in which the four grille positions uncover them
List<int> _readingOrder(List<List<bool>> grille, bool clockwise) {
  var size = grille.length;
  var positions = <int>[];

  for (var turn = 0; turn < 4; turn++) {
    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        if (grille[row][column]) positions.add(row * size + column);
      }
    }
    grille = clockwise ? _turnClockwise(grille) : _turnCounterclockwise(grille);
  }

  return positions;
}

/// Creates a valid random grille. size has to be even and positive.
String createRandomFleissnerGrille(int size, {Random? random}) {
  if (size <= 0 || size.isOdd) throw ArgumentError.value(size, 'size', 'must be even and positive');

  random ??= Random();
  var grille = List.generate(size, (_) => List.filled(size, false));

  // Each cell of the upper left quarter represents four cells, which are mapped onto each other by turning the grille.
  // Exactly one of them becomes a hole.
  for (var i = 0; i < size ~/ 2; i++) {
    for (var j = 0; j < size ~/ 2; j++) {
      var row = i;
      var column = j;
      for (var turns = random.nextInt(4); turns > 0; turns--) {
        var newRow = column;
        column = size - 1 - row;
        row = newRow;
      }
      grille[row][column] = true;
    }
  }

  return _grilleToString(grille);
}

/// Smallest even grille size (within the limits for random grilles) that takes the entire text in one square
int fleissnerGrilleSizeForText(String input, {bool ignoreSpaces = true}) {
  var length = _cleanText(input, ignoreSpaces).length;
  var size = FLEISSNER_MIN_RANDOM_SIZE;
  while (size * size < length && size < FLEISSNER_MAX_RANDOM_SIZE) {
    size += 2;
  }
  return size;
}

/// Line breaks and tabs are always removed, spaces inside the text only if ignoreSpaces is set.
/// Leading and trailing spaces are removed unless trim is false.
List<String> _cleanText(String input, bool ignoreSpaces, {bool trim = true}) {
  var text = input.replaceAll(ignoreSpaces ? RegExp(r'\s') : RegExp(r'[^\S ]'), '');
  if (trim) text = text.trim();

  return text
      .toUpperCase()
      .runes
      .map((rune) => String.fromCharCode(rune))
      .toList();
}

String _gridToString(List<String> text, int size) {
  var lines = <String>[];
  for (var i = 0; i < text.length; i += size) {
    if (i > 0 && i % (size * size) == 0) lines.add('');
    lines.add(text.sublist(i, i + size).join(' '));
  }
  return lines.join('\n');
}

FleissnerOutput encryptFleissner(String input, String grille,
    {bool clockwise = true, bool ignoreSpaces = true, Random? random}) {
  var _grille = _parseGrille(grille);
  var errorCode = _validateGrille(_grille);
  if (errorCode != FleissnerErrorCode.OK) return FleissnerOutput('', '', '', errorCode);

  var text = _cleanText(input, ignoreSpaces);
  if (text.isEmpty) return const FleissnerOutput('', '', '', FleissnerErrorCode.OK);

  var size = _grille.length;
  var blockLength = size * size;

  random ??= Random();
  while (text.length % blockLength != 0) {
    text.add(_FILL_CHARACTERS[random.nextInt(_FILL_CHARACTERS.length)]);
  }

  var order = _readingOrder(_grille, clockwise);
  var output = List.filled(text.length, '');
  for (var i = 0; i < text.length; i++) {
    var blockStart = i - i % blockLength;
    output[blockStart + order[i % blockLength]] = text[i];
  }

  return FleissnerOutput(output.join(), _grilleToString(_grille), _gridToString(output, size), FleissnerErrorCode.OK);
}

FleissnerOutput decryptFleissner(String input, String grille, {bool clockwise = true, bool ignoreSpaces = true}) {
  var _grille = _parseGrille(grille);
  var errorCode = _validateGrille(_grille);
  if (errorCode != FleissnerErrorCode.OK) return FleissnerOutput('', '', '', errorCode);

  var text = _cleanText(input, ignoreSpaces);
  if (text.isEmpty) return const FleissnerOutput('', '', '', FleissnerErrorCode.OK);

  var size = _grille.length;
  var blockLength = size * size;

  // Leading and trailing spaces are ignored, unless the cipher text only fits the grille with them. In this case they
  // are part of the cipher text, because the encryption can put spaces of the plain text into the outer cells.
  if (text.length % blockLength != 0) {
    text = _cleanText(input, ignoreSpaces, trim: false);
    if (text.length % blockLength != 0) {
      return const FleissnerOutput('', '', '', FleissnerErrorCode.CIPHERTEXT_LENGTH);
    }
  }

  var order = _readingOrder(_grille, clockwise);
  var output = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    var blockStart = i - i % blockLength;
    output.write(text[blockStart + order[i % blockLength]]);
  }

  return FleissnerOutput(
      output.toString(), _grilleToString(_grille), _gridToString(text, size), FleissnerErrorCode.OK);
}
