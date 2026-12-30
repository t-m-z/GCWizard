// Gitter (Beschriftung, Antippen) und Text als MIDI-Noten.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/grid/logic/grid_layout.dart';
import 'package:gcw_core/tools/games/grid/logic/grid_marks.dart';
import 'package:gcw_core/tools/games/grid/logic/grid_scene.dart';
import 'package:gcw_core/tools/games/grid/run.dart';
import 'package:gcw_core/tools/science/midi_coding/logic/grand_staff.dart';
import 'package:gcw_core/tools/science/midi_coding/logic/note_names.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  group('Beschriftung', () {
    test('Bereiche, Wörter, Zeichen', () {
      expect(readLabels('1-3, 7,10-6#2', 99), '1 2 3 7 10 8 6'.split(' '));
      expect(readLabels('1-999999999', 3), ['1', '2', '3']);
      expect(readLabels('A1 A2, A3', 9), ['A1', 'A2', 'A3']);
      expect(readLabels('ABÄ', 9), ['A', 'B', 'Ä']);
      expect(readLabels('  ', 9), isEmpty);
    });

    List<String?> labels(
      String corner,
      String path, {
      bool vertical = false,
      int rows = 3,
    }) => GridLayout(
      boxes: true,
      columns: 3,
      rows: rows,
      boxLabels: '123456789ABC',
      corner: corner,
      vertical: vertical,
      path: path,
    ).boxLabels;
    String joined(List<String?> labels) => labels.join();

    test('Ecke, Richtung und Verlauf', () {
      expect(joined(labels('top_left', 'aligned')), '123456789');
      expect(joined(labels('bottom_right', 'aligned')), '987654321');
      expect(joined(labels('top_right', 'aligned')), '321654987');
      expect(
        joined(labels('bottom_left', 'aligned', vertical: true)),
        '369258147',
      );
      expect(joined(labels('top_left', 'alternated')), '123654789');
      expect(
        joined(labels('top_right', 'alternated', vertical: true)),
        '761852943',
      );
      expect(joined(labels('top_left', 'spiral')), '123894765');
      expect(joined(labels('top_left', 'spiral', vertical: true)), '187296345');
      expect(joined(labels('top_left', 'spiral', rows: 4)), '123AB49C5876');
    });

    test('Schachbrett: Reihe 1 steht unten', () {
      final board = GridLayout.preset('chessboard')!;
      expect(board.columnLabels.join(), 'ABCDEFGH');
      expect(board.rowLabels.join(), '87654321');
    });
  });

  group('Antippen', () {
    String tap(
      String text,
      String zone, {
      bool lines = false,
      String? color = 'R',
    }) => gridInput(
      GridLayout.preset('boxes_5x5')!,
      text,
      lines: lines,
      color: color,
    ).toggled!(text, zone);

    test('Punkte', () {
      expect(tap('', 'c2r3'), 'R2.3');
      expect(tap('R2.3', 'c2r3'), '');
      expect(tap('B2.3', 'c2r3'), 'R2.3');
      expect(tap('R2.3 B1.1', 'c2r3', color: null), 'B1.1');
      expect(tap('', 'r5'), 'R1.5 R2.5 R3.5 R4.5 R5.5');
      expect(tap(tap('B1.5', 'r5'), 'r5'), '');
      expect(readMarks(tap('', 'all')).marks, hasLength(25));
      expect(tap(tap('', 'all'), 'c3', color: null).split(' '), hasLength(20));
    });

    test('Linien', () {
      expect(tap('R1.1', 'c2r2', lines: true), 'R1.1 R2.2');
      expect(tap('R1.1 R2.2', 'c2r2', lines: true), 'R1.1 R2.2/');
      expect(tap('R1.1 R2.2/', 'c1r1', lines: true), 'R1.1 R2.2/ R1.1');
      // Der Radierer nimmt den letzten Punkt an dieser Stelle weg.
      expect(
        tap('R1.1 R2.2 R3.3/ B4.4', 'c3r3', lines: true, color: null),
        'R1.1 R2.2/ B4.4',
      );
    });

    test('Zeichnung trifft die Kästchen', () {
      for (final id in ['boxes_5x5', 'intersections_5x5']) {
        final scene = gridScene(
          GridLayout.preset(id)!,
          readMarks('r1.1 b2.2/ k3.3 w99.1').marks,
          lines: true,
          tappable: true,
        );
        expect(scene.hitTest(2.5, 3.5), 'c2r3');
        expect(scene.hitTest(0.5, 3.5), 'r3');
        expect(scene.hitTest(2.5, 0.5), 'c2');
        expect(scene.hitTest(0.5, 0.5), 'all');
      }
    });
  });

  test('Gitter als Tool', () async {
    final output = await runOk('grid', {'marks': 'r3.4 / b1.1, K2.2'});
    expect((output as SceneOutput).display, 'R3.4/ B1.1 K2.2');
    expect((await runErr('grid', {'marks': 'X3.4'})).code, 'error_grid_mark');
    // Auch mit halb getippten Zahlen gibt es ein Brett.
    expect(
      const GridTool()
          .boardInput({'preset': 'custom', 'columns': null, 'rows': 0})
          .scene(const [])
          .height,
      2.05,
    );
  });

  group('MIDI-Verschlüsselung', () {
    Future<String> run(String mode, String input, String naming) async {
      final output = await runOk('midi_coding', {
        'mode': mode,
        'input': input,
        'naming': naming,
      });
      return (output as SectionsOutput).sections.first.output.copy!;
    }

    test('Beispiele', () async {
      expect(await run('encode', 'ABC', 'scientific'), 'F4 F♯4/G♭4 G4');
      expect(await run('encode', 'E<', 'scientific'), 'A4 C4');
      expect(await run('encode', 'ABC', 'german'), 'f1 fis1/ges1 g1');
      expect(await run('encode', 'E', 'frequency'), '440.0000');
      expect(await run('decode', 'F4 Gb4 f#4 g4', 'scientific'), 'ABBC');
      expect(await run('decode', "f' ges1 G2", 'german'), 'AB\u0013');
      expect(await run('decode', 'Fa3 Fa3# Solb3', 'italian'), 'ABB');
      expect(await run('decode', '349,2 370 392', 'frequency'), 'ABC');
    });

    test('jedes Zeichen hin und zurück', () {
      for (final naming in NoteNaming.values) {
        for (var note = 0; note < 128; note++) {
          expect(noteNumber(noteName(note, naming), naming), note);
        }
      }
    });

    test('Fehler', () async {
      Future<String> error(String mode, String input) async =>
          (await runErr('midi_coding', {'mode': mode, 'input': input})).code;
      expect(await error('encode', 'ä'), 'error_midi_coding_sign');
      expect(await error('decode', 'X9'), 'error_midi_coding_note');
    });

    test('Notenlinien', () {
      expect(staffPosition(60), (step: 35, sharp: false));
      // e′ auf der untersten, f″ auf der obersten Linie des Violinschlüssels.
      expect(staffPosition(64).step, 37);
      expect(staffPosition(77).step, 45);
      // G und a auf den Linien des Bassschlüssels.
      expect(staffPosition(43).step, 25);
      expect(staffPosition(57).step, 33);
      expect(staffPosition(61), (step: 35, sharp: true));
      expect(staffLines([for (var i = 0; i < 20; i++) 60 + i]), hasLength(3));
    });
  });
}
