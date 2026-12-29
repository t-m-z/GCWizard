import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/music_notes/logic/notes.dart';
import 'package:gcw_core/tools/science/music_notes/logic/staff.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Map<String, String> _texts(ToolOutput output) => {
  for (final section in (output as SectionsOutput).sections)
    if (section.output case TextOutput(:final value))
      section.labelKey.split('.').last: value,
};

void main() {
  test('Linien der drei Schlüssel', () {
    // Unterste Linie (n10) und oberste Linie (n18).
    for (final (clef, low, high) in [
      (Clef.treble, 'E4', 'F5'),
      (Clef.alto, 'F3', 'G4'),
      (Clef.bass, 'G2', 'A3'),
    ]) {
      expect(scientificName(noteOfSegments(clef, {'n10'})!), low);
      expect(scientificName(noteOfSegments(clef, {'n18'})!), high);
    }
  });

  test('Lesen in mehreren Schreibweisen', () async {
    final output = await runOk('music_notes', {
      'mode': 'decode',
      'segments': 'C4 F#4 b4 Bb4 Eb5 n12b k',
    });
    expect(_texts(output), {
      'german': 'C Fis H B Es Ges □',
      'english': 'C F# B Bb Eb Gb □',
      'italian': 'Do Fa# Si Sib Mib Solb □',
      'octaves': 'C4 F#4 B4 Bb4 Eb5 Gb4 □',
    });
  });

  test('Schreiben', () async {
    for (final (naming, input, octaves) in const [
      ('german', 'c, Fis H B As es5', 'C4 F#4 B4 Bb4 Ab4 Eb5'),
      ('english', 'C F sharp B Bb a flat h', 'C4 F#4 B4 Bb4 Ab4 B4'),
      ('german', 'Do Ré♯ sol sib la bémol', 'C4 D#4 G4 Bb4 Ab4'),
    ]) {
      final output = await runOk('music_notes', {
        'naming': naming,
        'input': input,
      });
      expect(_texts(output)['octaves'], octaves);
    }
    final bass = await runOk('music_notes', {'clef': 'bass', 'input': 'C A'});
    expect(_texts(bass)['octaves'], 'C3 A3');
  });

  test('Fehler', () async {
    final unknown = await runErr('music_notes', {'input': 'C 5 E'});
    expect(unknown.code, 'error_music_notes_unknown');
    expect(unknown.fields['note'], '5');
    final range = await runErr('music_notes', {'input': 'C9'});
    expect(range.code, 'error_music_notes_range');
    for (final wrong in ['ds', 'i', 'hb12']) {
      expect(readNote(wrong, german: true, octave: 4), isNull);
    }
  });

  test('Jede Position kommt unverändert zurück', () {
    for (final clef in Clef.values) {
      final input = staffInput(clef);
      for (var n = 1; n <= notePositions; n++) {
        for (final sign in ['', 'k', 'b']) {
          final lit = {'n$n', if (sign.isNotEmpty) sign};
          expect(input.readDisplay(input.writeDisplay(lit)), lit);
          final note = noteOfSegments(clef, lit)!;
          expect(
            readNote(germanName(note), german: true, octave: note.step ~/ 7),
            note,
          );
        }
      }
    }
  });

  test('Antippen: eine Note, ein Vorzeichen', () {
    final input = staffInput(Clef.treble);
    expect(input.tapped('', 'n8'), 'C4');
    expect(input.tapped('C4', 'n10'), 'E4');
    expect(input.tapped('C4', 'k'), 'C#4');
    expect(input.tapped('C#4', 'b'), 'Cb4');
    expect(input.tapped('Cb4', 'n11'), 'Fb4');
    expect(input.tapped('C#4', 'k'), 'C4');
    expect(input.tapped('', 'k'), 'k');
  });

  test('Der Ausschnitt reicht für hohe und tiefe Noten', () {
    final scenes = staffScenes(Clef.treble, [
      {'n1'},
      {'n28', 'b'},
    ]);
    expect(scenes, hasLength(3));
    expect(scenes.map((s) => s.height).toSet(), hasLength(1));
    for (final scene in scenes) {
      for (final shape in scene.shapes.whereType<PainterPolygon>()) {
        for (final (_, y) in shape.points) {
          expect(y, inInclusiveRange(-1, scene.height + 1));
        }
      }
    }
  });
}
