import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:gc_wizard/tools/science_and_technology/midi/_common/logic/midi_data.dart';
import 'package:gc_wizard/utils/collection_utils.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:material_ui/material_ui.dart';

const Map<int, String> MIDI_CODING = {
  0: 'midi_frequency',
  1: 'midi_helmholtz',
  2: 'midi_scientific',
  3: 'midi_german',
  4: 'midi_latin',
};

Map<int, String> mapIntMIDIKEYSToMapIntString(
  Map<int, MIDIKey> source,
  String Function(MIDIKey m) selector,
) {
  // Some names have an addition, e.g. "A4 A440". It would make the decoding impossible.
  return source.map(
    (key, value) => MapEntry(key, selector(value).trim().split(' ').first),
  );
}

Map<int, String> getCodeBook(int type) {
  Map<int, String> result = {};
  switch (type) {
    case 0:
      result = mapIntMIDIKEYSToMapIntString(
        MIDI_KEYS,
        (m) => m.frequency,
      );
    case 1:
      result = mapIntMIDIKEYSToMapIntString(
        MIDI_KEYS,
        (m) => m.helmholtz,
      );
    case 2:
      result = mapIntMIDIKEYSToMapIntString(
        MIDI_KEYS,
        (m) => m.scientific,
      );
    case 3:
      result = mapIntMIDIKEYSToMapIntString(
        MIDI_KEYS,
        (m) => m.german,
      );
    case 4:
      result = mapIntMIDIKEYSToMapIntString(
        MIDI_KEYS,
        (m) => m.latin,
      );
  }
  return result;
}

String encodeMIDI(String _currentEncodeInput, int _currentType) {
  Map<int, String> CODEBOOK = getCodeBook(_currentType);

  return _currentEncodeInput.split('').map((character) {
    var code = CODEBOOK[character.codeUnitAt(0)];
    return code ?? UNKNOWN_ELEMENT;
  }).join(' ');
}

String decodeMIDI(String _currentEncodeInput, int _currentType) {
  if (_currentEncodeInput.isEmpty) return '';

  Map<String, int> CODEBOOK = switchMapKeyValue(getCodeBook(_currentType));

  return _currentEncodeInput.split(' ').map((code) {
    var ascii = CODEBOOK[code];
    return ascii != null ? String.fromCharCode(ascii) : UNKNOWN_ELEMENT;
  }).join('');
}

class MIDINoteGraphicData {
  final int offset;

  /// Number of ledger lines
  final int lines;

  /// True, if the note is on a line, not between two lines
  final bool line;
  final bool sharp;

  MIDINoteGraphicData(this.offset, this.lines, this.line, this.sharp);
}

/// Steps of the white keys within an octave; a black key uses the step of the key below.
const _MIDI_NOTE_STEPS = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];

/// The offset counts the steps below the middle line of the treble clef (B4). So middle C (60) is on
/// the ledger line between both staves.
MIDINoteGraphicData midiNoteGraphic(int note) {
  final step = note ~/ 12 * 7 + _MIDI_NOTE_STEPS[note % 12];
  final offset = 41 - step;
  final lines = offset <= -6
      ? -offset ~/ 2 - 2 // above the treble staff
      : offset == 6
          ? 1 // middle C
          : offset >= 18
              ? offset ~/ 2 - 8 // below the bass staff
              : 0;
  final sharp = [1, 3, 6, 8, 10].contains(note % 12);
  return MIDINoteGraphicData(offset, lines, offset.isEven, sharp);
}

const _BREAK =
    '############' + '############' + '############' + '############';

const _CROSS = '      #    #' +
    '     #    # ' +
    '  ##########' +
    '    #    #  ' +
    '   #    #   ' +
    '##########  ' +
    ' #    #     ' +
    '#    #      ';

const _VIOLIN_KEY = '       ##            ' +
    '      ###            ' +
    '     ##  #           ' +
    '    ###   #          ' +
    '    ##     #         ' +
    '    ##      #        ' +
    '    ##      ##       ' +
    '    ##      ##       ' +
    '    ##      ##       ' +
    '     #     ##        ' +
    '      #   ##         ' +
    '      #  ##          ' +
    '       ###           ' +
    '     ####            ' +
    '   #### #            ' +
    '  ####  #            ' +
    ' ####   #            ' +
    ' ###    #            ' +
    '###     ########     ' +
    '##    #############  ' +
    '##   ##    #      ###' +
    '##   ##    #      ###' +
    '##    ##   #       ##' +
    '##    ##   #       ##' +
    ' ##    #   #       ##' +
    ' ##    #   #       ##' +
    '  ##        #      ##' +
    '  ##        #      ##' +
    '   ##       #     ## ' +
    '    ###     #    ##  ' +
    '       ##########    ' +
    '             #       ' +
    '             #       ' +
    '             #       ' +
    '              #      ' +
    '              #      ' +
    '              #      ' +
    '               #     ' +
    '   ###         #     ' +
    '  #####        #     ' +
    '   ###        ##     ' +
    '    ###      ##      ' +
    '       ######        ';

const _BASS_KEY =
    '    #####            ' +
    '  ##     ##          ' +
    ' #        ###        ' +
    '#          ###    ## ' +
    '#           ###  ####' +
    '#           ###  ####' +
    '#           ###   ## ' +
    '####        ###      ' +
    ' ####       ###      ' +
    ' ####       ###      ' +
    '  ##        ###      ' +
    '            ###      ' +
    '            ###      ' +
    '            ###   ## ' +
    '            ###  ####' +
    '            ###  ####' +
    '            ###   ## ' +
    '            ###      ' +
    '            ###      ' +
    '            ###      ' +
    '           ###       ' +
    '           ###       ' +
    '           ###       ' +
    '           ###       ' +
    '           ###       ' +
    '          ###        ' +
    '          ###        ' +
    '          ###        ' +
    '          ###        ' +
    '         ###         ' +
    '         ###         ' +
    '         ###         ' +
    '        ###          ' +
    '       ###           ' +
    '      ###            ' +
    '     ##              ' +
    '   ##                ' +
    '##                   ';

Future<Uint8List> MIDINotes2Image(
  String input,
) async {
  const BOUNDS = 10.0;
  const CROSS_WIDTH = 12;
  const CROSS_HEIGHT = 8;
  const NOTE_WIDTH = 15;
  const NOTE_HEIGHT = 10;
  const VIOLIN_KEY_WIDTH = 21;
  const VIOLIN_KEY_HEIGHT = 43;
  const BASS_KEY_WIDTH = 21;
  const BASS_KEY_HEIGHT = 38;
  const BREAK_WIDTH = 12;
  const BREAK_HEIGHT = 4;
  const NOTE_SHEET_HEIGHT = 650.0;
  const BASELINE = NOTE_SHEET_HEIGHT / 2;
  const SPACE = NOTE_WIDTH;
  const LINE_SPACE = 10.0;

  double calcWidth(String input) {
    double result = BOUNDS + VIOLIN_KEY_WIDTH + SPACE + BOUNDS;

    input.split('').forEach((character) {
      int note = character.codeUnitAt(0);
      result = result + NOTE_WIDTH + SPACE;
      if (note > 127) {
        result = result + BREAK_WIDTH + SPACE;
      } else if (midiNoteGraphic(note).sharp) {
        result = result + CROSS_WIDTH + SPACE;
      }
    });
    return result;
  }

  var width = calcWidth(input);
  var height = BOUNDS + NOTE_SHEET_HEIGHT + BOUNDS;

  final canvasRecorder = ui.PictureRecorder();
  final canvas =
      ui.Canvas(canvasRecorder, ui.Rect.fromLTWH(0, 0, width, height));

  final paint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);

  paint.color = Colors.black;
  paint.strokeWidth = 1.0;
  paint.style = PaintingStyle.stroke;

  // draw lines
  double yOffset = BOUNDS + BASELINE;
  double xOffset = BOUNDS;
  canvas.drawLine(Offset(BOUNDS, yOffset + 2 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 2 * LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset + LINE_SPACE),
      Offset(width - BOUNDS, yOffset + LINE_SPACE), paint);
  canvas.drawLine(
      Offset(BOUNDS, yOffset), Offset(width - BOUNDS, yOffset), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset - LINE_SPACE),
      Offset(width - BOUNDS, yOffset - LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset - 2 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset - 2 * LINE_SPACE), paint);

  canvas.drawLine(Offset(BOUNDS, yOffset - 2 * LINE_SPACE),
      Offset(BOUNDS, yOffset + 2 * LINE_SPACE), paint);
  canvas.drawLine(Offset(width - BOUNDS, yOffset - 2 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 2 * LINE_SPACE), paint);

  // draw lines bass
  canvas.drawLine(Offset(BOUNDS, yOffset + 4 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 4 * LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset + 5 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 5 * LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset + 6 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 6 * LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset + 7 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 7 * LINE_SPACE), paint);
  canvas.drawLine(Offset(BOUNDS, yOffset + 8 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 8 * LINE_SPACE), paint);

  canvas.drawLine(Offset(BOUNDS, yOffset + 8 * LINE_SPACE),
      Offset(BOUNDS, yOffset + 4 * LINE_SPACE), paint);
  canvas.drawLine(Offset(width - BOUNDS, yOffset + 8 * LINE_SPACE),
      Offset(width - BOUNDS, yOffset + 4 * LINE_SPACE), paint);

  xOffset = BOUNDS + SPACE;

  // draw VIOLIN KEY
  yOffset = BOUNDS + (NOTE_SHEET_HEIGHT ~/ 2) - 17;
  for (int y = 0; y < VIOLIN_KEY_HEIGHT; y++) {
    for (int x = 0; x < VIOLIN_KEY_WIDTH; x++) {
      if (_VIOLIN_KEY[y * VIOLIN_KEY_WIDTH + x] == '#') {
        canvas.drawCircle(Offset(xOffset + x, yOffset + y), 0.5, paint);
      }
    }
  }

  // draw BASS KEY
  yOffset = BOUNDS + BASELINE + 4 * LINE_SPACE;
  for (int y = 0; y < BASS_KEY_HEIGHT; y++) {
    for (int x = 0; x < BASS_KEY_WIDTH; x++) {
      if (_BASS_KEY[y * BASS_KEY_WIDTH + x] == '#') {
        canvas.drawCircle(Offset(xOffset + x, yOffset + y), 0.5, paint);
      }
    }
  }

  // draw NOTES
  xOffset = BOUNDS + VIOLIN_KEY_WIDTH + 2 * SPACE;
  yOffset = 0.0;

  input.split('').forEach((character) {
    int note = character.codeUnitAt(0);
    if (note > 127) {
      // draw break
      paint.style = PaintingStyle.stroke;
      xOffset = xOffset + NOTE_WIDTH + SPACE / 4;
      for (int y = 0; y < BREAK_HEIGHT; y++) {
        for (int x = 0; x < BREAK_WIDTH; x++) {
          if (_BREAK[y * BREAK_WIDTH + x] == '#') {
            canvas.drawCircle(Offset(xOffset + x, BOUNDS + BASELINE + y), 0.5, paint);
          }
        }
      }
      xOffset = xOffset + BREAK_WIDTH + SPACE;
    } else {
      // draw Note
      final graphic = midiNoteGraphic(note);
      paint.style = PaintingStyle.fill;
      yOffset = BOUNDS +
          NOTE_SHEET_HEIGHT / 2 +
          graphic.offset * LINE_SPACE / 2 -
          LINE_SPACE / 2;

      canvas.drawOval(
          Rect.fromLTWH(xOffset, yOffset, NOTE_WIDTH * 1.0, NOTE_HEIGHT * 1.0),
          paint);

      // draw cross
      paint.style = PaintingStyle.stroke;
      if (graphic.sharp) {
        xOffset = xOffset + NOTE_WIDTH + SPACE / 4;
        for (int y = 0; y < CROSS_HEIGHT; y++) {
          for (int x = 0; x < CROSS_WIDTH; x++) {
            if (_CROSS[y * CROSS_WIDTH + x] == '#') {
              canvas.drawCircle(Offset(xOffset + x, yOffset + y), 0.5, paint);
            }
          }
        }
      }

      // draw lines
      paint.style = PaintingStyle.stroke;
      final left = xOffset - SPACE / 3 - (graphic.sharp ? NOTE_WIDTH : 0);
      for (int i = 1; i <= graphic.lines; i++) {
        if (graphic.offset < 0) {
          yOffset = BOUNDS + BASELINE - (2 + i) * LINE_SPACE;
        } else if (graphic.lines == 1 && graphic.offset == 6) {
          yOffset = BOUNDS + BASELINE + 3 * LINE_SPACE;
        } else {
          yOffset = BOUNDS + BASELINE + (8 + i) * LINE_SPACE;
        }
        canvas.drawLine(Offset(left, yOffset),
            Offset(xOffset + NOTE_WIDTH + SPACE / 3, yOffset), paint);
      }
      xOffset = xOffset + NOTE_WIDTH + SPACE;
    }
  });

  final img = await canvasRecorder
      .endRecording()
      .toImage(width.floor(), height.floor());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);

  return trimNullBytes(data!.buffer.asUint8List());
  }
