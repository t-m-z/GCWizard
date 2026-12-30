import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/midi/midi_coding/logic/midi_coding.dart';

void main() {
  test('midi_coding.encodeMIDI', () {
    expect(encodeMIDI('ABC', 2), 'F4 F♯4/G♭4 G4');
    expect(encodeMIDI('E<', 2), 'A4 C4');
    expect(encodeMIDI('<H', 1), 'c′ c′′');
  });

  test('midi_coding: encode and decode all printable characters', () {
    final text = String.fromCharCodes([for (var i = 32; i < 127; i++) i]);
    for (var type in MIDI_CODING.keys) {
      expect(decodeMIDI(encodeMIDI(text, type), type), text);
    }
  });

  test('midi_coding.midiNoteGraphic', () {
    void check(int note, int offset, int lines, bool sharp) {
      final actual = midiNoteGraphic(note);
      expect((actual.offset, actual.lines, actual.sharp), (offset, lines, sharp), reason: '$note');
    }

    check(60, 6, 1, false); // C4, ledger line between the staves
    check(59, 7, 0, false); // B3
    check(61, 6, 1, true);
    check(64, 4, 0, false); // E4, lowest line of the treble staff
    check(71, 0, 0, false); // B4, middle line
    check(77, -4, 0, false); // F5, highest line
    check(79, -5, 0, false);
    check(81, -6, 1, false); // A5, first ledger line
    check(43, 16, 0, false); // G2, lowest line of the bass staff
    check(40, 18, 1, false); // E2, first ledger line below
  });
}
