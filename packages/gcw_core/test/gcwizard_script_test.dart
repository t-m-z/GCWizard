/// GCWizard Script: Sprache, Funktionen und Ergebnis des Tools.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/gcwizard_script/interpreter.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<ScriptResult> _script(
  String script, {
  String input = '',
  Uint8List? file,
  int seed = 1,
  int maxSteps = maxScriptSteps,
}) => runScript(
  script,
  RunContext(),
  input: input,
  file: file,
  start: const Coordinate(0, 0),
  seed: seed,
  now: DateTime.utc(2026, 12, 30, 12, 34, 56),
  maxSteps: maxSteps,
);

Future<String> _print(String script, {String input = '', Uint8List? file}) =>
    _script(script, input: input, file: file).then((result) {
      expect(result.error, isNull, reason: script);
      return result.text.trimRight();
    });

Future<String?> _error(String script) =>
    _script(script, maxSteps: 100000).then((result) => result.error);

Map<String, ToolOutput> _sections(ToolOutput output) => {
  for (final section in (output as SectionsOutput).sections)
    section.labelKey: section.output,
};

void main() {
  // Alle Testfälle der alten App. Ergebnisse, die sich unterscheiden, sind
  // Berichtigungen; die Gründe stehen in `packages/README.md`.
  test('Testfälle der alten App', () async {
    final cases = jsonDecode(
      File('test/fixtures/gcwizard_script/old_tests.json').readAsStringSync(),
    ) as List<Object?>;
    expect(cases, hasLength(greaterThan(600)));
    for (final entry in cases.cast<Map<String, Object?>>()) {
      final code = entry['code']! as String;
      final result = await _script(code, input: '${entry['input'] ?? ''}');
      expect(result.error, entry['error'], reason: code);
      expect(result.text.trimRight(), entry['text'] ?? '', reason: code);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  group('Ablauf', () {
    test('nach IF … THEN läuft der Rest der Zeile', () async {
      const script = 'A=0\nIF 1=1 THEN A=5\nENDIF\nPRINT A';
      expect(await _print(script), '5');
    });

    test('IF mit ELSEIF und ELSE', () async {
      const script =
          'FOR I=1 TO 3\nIF I=1 THEN\nPRINT "a"\nELSEIF I=2 THEN\n'
          'PRINT "b"\nELSE\nPRINT "c"\nENDIF\nNEXT';
      expect((await _print(script)).split('\n').map((l) => l.trim()), [
        'a',
        'b',
        'c',
      ]);
    });

    test('FOR zählt nur in Richtung des Ziels', () async {
      expect(await _print('FOR I=5 TO 1\nPRINT I\nNEXT\nPRINT "x"'), 'x');
      expect(
        (await _print('FOR I=3 TO 1 STEP -1\nPRINT I;\nNEXT'))
            .replaceAll(RegExp(r'\s'), ''),
        '321',
      );
      expect(await _error('FOR I=1 TO 2 STEP 0\nNEXT'), 'error_script_range');
    });

    test('CONTINUE in WHILE prüft die Bedingung neu', () async {
      const script =
          'I=0\nS=0\nWHILE I<5\nI=I+1\nIF I=2 THEN\nCONTINUE\nENDIF\n'
          'S=S+I\nWEND\nPRINT S';
      expect(await _print(script), '13');
    });

    test('Text lässt sich der Größe nach vergleichen', () async {
      const script = 'IF "a"<"b" THEN\nPRINT "kleiner"\nENDIF';
      expect(await _print(script), 'kleiner');
    });

    test('Eine Endlosschleife endet mit einem Fehler', () async {
      final result = await _script('10 GOTO 10', maxSteps: 5000);
      expect(result.error, 'error_program_steps');
      expect(result.steps, 5000);
    });

    test('Fehler im Aufbau', () async {
      expect(await _error('NEXT'), 'error_script_next');
      expect(await _error('FOR I=2 TO 1'), 'error_script_missing_next');
      expect(await _error('GOTO 7'), 'error_script_label');
      expect(await _error('10 A=1\n10 A=2'), 'error_script_duplicate_label');
      expect(await _error('PRINT "a'), 'error_script_quote');
      expect(await _error('PRINT 1/0'), 'error_script_division');
      expect(await _error('PRINT (1+2'), 'error_script_parentheses');
      expect(await _error('RETURN'), 'error_script_return');
      expect(await _error('BREAK'), 'error_script_outside_block');
      expect(await _error('SCREEN 3'), 'error_script_screen');
    });
  });

  group('Werte von außen', () {
    test('INPUT liest einen Wert nach dem anderen', () async {
      const script = 'INPUT "Zahl"; A\nINPUT B\nCLS\nPRINT A+B';
      expect(await _print(script, input: '2 3'), '5.0');
      final waiting = await _script(script, input: '2');
      expect(waiting.waitsFor, ScriptWait.input);
      expect(waiting.error, isNull);
      expect((await _script(script)).prompt, contains('Zahl'));
    });

    test('OPENFILE liest die Datei bis zum letzten Byte', () async {
      const script =
          'OPENFILE\nWHILE EOF()=0\nPRINT READFROMFILE(1, -1);\nWEND';
      final waiting = await _script(script);
      expect(waiting.waitsFor, ScriptWait.file);
      final text = await _print(script, file: Uint8List.fromList([65, 66, 67]));
      expect(text, contains('67'));
    });

    test('SAVEFILE liefert die Datei', () async {
      final result = await _script('NEWFILE\nWRITETOFILE("Hallo")\nSAVEFILE');
      expect(result.error, isNull);
      // Jeder Text endet mit einer 0, daran findet READFROMFILE sein Ende.
      expect(utf8.decode(result.files.single), 'Hallo\x00');
    });

    test('gleiche Startzahl, gleiche Zufallswerte', () async {
      const script = 'PRINT RND(1)';
      final first = (await _script(script, seed: 5)).text;
      expect((await _script(script, seed: 5)).text, first);
      expect((await _script(script, seed: 6)).text, isNot(first));
    });

    test('DATE und TIME nehmen den eingegebenen Zeitpunkt', () async {
      expect(await _print('PRINT DATE()'), contains('2026'));
      expect(await _print('PRINT TIME()'), contains('34'));
    });

    test('was ein Skript braucht', () {
      expect(scriptNeeds('PRINT "INPUT"\nREM RND'), isEmpty);
      expect(scriptNeeds('input a\nopenfile'), {
        ScriptNeed.input,
        ScriptNeed.file,
      });
      expect(scriptNeeds('PRINT GETLAT(), RND(1), DATE()'), {
        ScriptNeed.location,
        ScriptNeed.seed,
        ScriptNeed.date,
      });
    });
  });

  group('Tool', () {
    test('Text, Variablen und Wegpunkte', () async {
      final sections = _sections(
        await runOk('gcwizard_script', {
          'script': 'A=3\nPRINT GETLAT()\nWPTSADD(52, 13)\nWPTSADD(53, 14)\n',
          'location': 'N 52 30.000 E 013 24.000',
        }),
      );
      expect((sections['program.output']! as TextOutput).value, '52.5');
      expect((sections['gcwizard_script.variables']! as TableOutput).rows, [
        ['A', '3'],
      ]);
      final list =
          sections['gcwizard_script.waypoints']! as CoordinateListOutput;
      expect(list.coordinates, const [Coordinate(52, 13), Coordinate(53, 14)]);
      expect((sections['result.map']! as MapOutput).scene.points, hasLength(2));
    });

    test('ein Fehler zeigt die Ausgabe davor und die Zeile', () async {
      final sections = _sections(
        await runOk('gcwizard_script', {
          'script': 'PRINT "vorher"\n  PRINT 1/0\nPRINT "nachher"',
        }),
      );
      expect((sections['program.output']! as TextOutput).value, 'vorher');
      expect((sections['program.stopped']! as TableOutput).rows, [
        ['error_script_division', '2: PRINT 1/0'],
      ]);
    });

    test('Grafik, Ton und Datei', () async {
      final sections = _sections(
        await runOk('gcwizard_script', {
          'script':
              'SCREEN 1\nCOLOR(255,0,0)\nLINE(0,0,100,100)\nBEEP\nNEWFILE\n'
              'WRITETOFILE("Hallo")\nSAVEFILE',
        }),
      );
      final scene =
          (sections['gcwizard_script.drawing']! as SceneOutput).scenes.single;
      expect(scene.shapes, hasLength(2));
      final sound = sections['gcwizard_script.sound']! as BinaryOutput;
      expect(latin1.decode(sound.bytes.sublist(0, 4)), 'RIFF');
      final file = sections['gcwizard_script.saved_file']! as BinaryOutput;
      expect(file.name, 'gcwizard_script_1.txt');
    });

    test('ein wartendes Skript nennt die Frage', () async {
      final sections = _sections(
        await runOk('gcwizard_script', {'script': 'INPUT "Wie alt"; A'}),
      );
      expect(
        (sections['gcwizard_script.waiting_input']! as TextOutput).value,
        contains('Wie alt'),
      );
    });
  });
}
