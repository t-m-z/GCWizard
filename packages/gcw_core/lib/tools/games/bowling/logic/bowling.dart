/// Würfe lesen und zählen.
library;

import '../../../../src/result.dart';

/// Die Würfe je Frame, höchstens zehn. Ein Strike ist `[10]`, nur der zehnte
/// Frame hat bis zu drei Würfe. Der letzte Frame darf unvollständig sein.
typedef BowlingFrames = List<List<int>>;

/// Liest Würfe in der üblichen Schreibweise: Ziffern, `X` (Strike), `/`
/// (Spare) und `-` (kein Pin). Eine alleinstehende `10` ist ein Strike.
Result<BowlingFrames> parseBowling(String text) {
  final rolls = <String>[
    for (final part in text.toUpperCase().split(RegExp(r'[\s,;|]+')))
      if (part == '10') 'X' else ...part.split(''),
  ];
  final frames = <List<int>>[];
  Err<BowlingFrames> error(
    String code, [
    Map<String, Object?> more = const {},
  ]) => Err(AppException(code, fields: {'field': 'rolls', ...more}));

  for (final roll in rolls) {
    if (frames.isEmpty || _isComplete(frames.last, frames.length)) {
      if (frames.length == 10) return error('error_bowling_length');
      frames.add([]);
    }
    final frame = frames.last;
    final standing = _standingPins(frame);
    final int pins;
    switch (roll) {
      case 'X':
        pins = 10;
      case '-' || '–' || '−':
        pins = 0;
      case '/':
        if (standing == 10 && (frame.isEmpty || frame.last != 0)) {
          return error('error_bowling_spare', {'frame': '${frames.length}'});
        }
        pins = standing;
      default:
        final digit = RegExp(r'^[0-9]$').hasMatch(roll);
        if (!digit) return error('error_bowling_char', {'char': roll});
        pins = int.parse(roll);
    }
    if (pins > standing) {
      return error('error_bowling_pins', {'frame': '${frames.length}'});
    }
    frame.add(pins);
  }
  return Ok(frames);
}

bool _isComplete(List<int> frame, int number) => switch (frame) {
  [10] => number < 10,
  [_, _] => number < 10 || frame[0] + frame[1] < 10,
  [_, _, _] => true,
  _ => false,
};

/// Pins, die vor dem nächsten Wurf eines Frames stehen.
int _standingPins(List<int> frame) => switch (frame) {
  [10, < 10] => 10 - frame[1],
  [< 10] => 10 - frame[0],
  _ => 10,
};

/// Punkte je Frame. Würfe, die noch fehlen, zählen als 0.
List<int> framePoints(BowlingFrames frames) => [
  for (final (i, frame) in frames.indexed)
    if (i < 9 && frame.fold(0, (a, b) => a + b) == 10)
      // Strike oder Spare: Es zählen drei Würfe.
      frames.skip(i).expand((f) => f).take(3).fold(0, (a, b) => a + b)
    else
      frame.fold(0, (a, b) => a + b),
];

/// Die Würfe eines Frames, zum Beispiel `X`, `7 /` oder `9 -`.
String frameNotation(List<int> frame) => [
  for (final (i, pins) in frame.indexed)
    if (i > 0 &&
        _standingPins(frame.sublist(0, i)) == pins &&
        !_fresh(frame, i))
      '/'
    else if (pins == 10)
      'X'
    else
      pins == 0 ? '-' : '$pins',
].join(' ');

/// Stehen vor Wurf [i] alle zehn Pins neu?
bool _fresh(List<int> frame, int i) => switch (i) {
  1 => frame[0] == 10,
  _ => frame[1] == 10 && frame[0] == 10 || frame[0] < 10,
};
