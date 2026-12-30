// Wherigo-Cartridge auswerten: Datei, Lua-Code, Antworten, Medien, Karte.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/lua/lua_parser.dart';
import 'package:gcw_core/domain/lua/lua_syntax.dart';
import 'package:gcw_core/domain/wherigo/cartridge_code.dart';
import 'package:gcw_core/domain/wherigo/urwigo.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/cartridge.dart';
import 'support/run_tool.dart';

final _lua = File('test/fixtures/wherigo/cartridge.luac').readAsBytesSync();

final _file = cartridge(_lua, media: [(3, pngDot), (18, wavStart), null]);

Future<CartridgeContent> _read(Uint8List bytes) async {
  final output = await runOk('wherigo', {'file': FileValue('a.gwc', bytes)});
  // Auch über JSON, wie vom Server.
  final json = jsonDecode(jsonEncode((output as CustomOutput).data));
  return CartridgeContent.fromJson(json as Map<String, Object?>);
}

Map<String, String> _rows(List<CartridgeRow> rows) => {
  for (final (:name, :value) in rows) name: value,
};

CartridgeEntry _entry(CartridgeContent content, CartridgeSection s, String n) =>
    content.sections[s]!.firstWhere((entry) => entry.lua == n);

List<String> _texts(List<CartridgeStep> steps) => [
  for (final step in steps) '${step.kind.name}: ${step.text}',
];

void main() {
  group('Lua lesen', () {
    LuaExpression value(String source) =>
        (parseLua('x = $source').single as LuaAssignment).values.single;

    test('Vorrang und Klammern', () {
      expect(
        value('a == 1 or b == 2 and not c'),
        isA<LuaBinary>()
            .having((e) => e.operator, 'operator', 'or')
            .having((e) => (e.right as LuaBinary).operator, 'rechts', 'and'),
      );
      // `..` und `^` binden nach rechts.
      final joined = value('"a" .. "b" .. "c"') as LuaBinary;
      expect(joined.right, isA<LuaBinary>());
    });

    test('Texte in allen Schreibweisen', () {
      expect((value(r'"a\"b"') as LuaString).source, r'a\"b');
      expect((value("'it'") as LuaString).source, 'it');
      expect(value('[==[\nx ]] y]==]'), isA<LuaString>());
    });

    test('Kommentare, Schleifen und Funktionen', () {
      expect(
        parseLua('''
-- Kommentar
--[[ über
Zeilen ]]
for i = 1, 3 do print(i) end
for k, v in pairs(t) do break end
while true do return 1 end
repeat local a = 1 until a
function a.b:c(x, ...) end
'''),
        isNotEmpty,
      );
    });

    test('Fehler sind eine FormatException', () {
      for (final source in [
        'x = ',
        'if a then',
        'x = "offen',
        'x = [[offen',
        '--[[ offen',
        'end',
        'x = ${'(' * 5000}',
      ]) {
        expect(() => parseLua(source), throwsFormatException, reason: source);
      }
    });
  });

  group('Datei', () {
    test('Kopfdaten', () async {
      final content = await _read(_file);
      expect(content.problem, isNull);
      expect(_rows(content.rows), {
        'name': 'Testspiel',
        'description': 'Erste Zeile\nZweite Zeile',
        'start': 'Am Tor',
        'cartridge_type': 'Geocache',
        'author': 'Autorin',
        'version': '1.2',
        'created': '2004-02-10 01:16:40',
        'player': 'Spielerin',
        'completion_code': 'ABCDEFGHIJKLMNO',
      });
      final details = _rows(content.details);
      expect(details['completion_code_full'], 'ABCDEFGHIJKLMNOP');
      expect(details['splash_screen'], '1');
      expect(details['splash_icon'], isNull);
      expect(details['builder'], 'Urwigo');
      expect(details['lua_created'], '2010-06-21 00:31:24');
      expect(content.start, (latitude: 50.5, longitude: 8.25));
    });

    test('ohne Startpunkt: überall spielbar', () async {
      final content = await _read(
        cartridge(_lua, latitude: 360, longitude: 360, playerId: -1),
      );
      expect(content.start, isNull);
      expect(_rows(content.details)['player_id'], '-1');
      expect(_rows(content.details)['splash_screen'], isNull);
    });

    test('keine Cartridge', () async {
      for (final bytes in [<int>[], ascii.encode('CART'), pngDot]) {
        final error = await runErr('wherigo', {
          'file': FileValue('a.gwc', Uint8List.fromList(bytes)),
        });
        expect(error.code, 'error_wherigo_type');
      }
    });

    test('jede Kürzung endet mit Ergebnis oder Meldung', () async {
      for (var length = 10; length < _file.length; length += 13) {
        final event = await runTool('wherigo', {
          'file': FileValue('a.gwc', Uint8List.sublistView(_file, 0, length)),
        });
        if (event case RunError(:final error)) {
          expect(error.code, 'error_wherigo_damaged', reason: '$length');
        } else {
          expect(event, isA<RunDone>(), reason: '$length');
        }
      }
    });

    test('beschädigter Lua-Code: Kopf und Medien bleiben', () async {
      final content = await _read(
        cartridge(Uint8List.sublistView(_lua, 0, 400), media: [(3, pngDot)]),
      );
      expect(content.problem, 'wherigo.problem_lua');
      expect(_rows(content.rows)['name'], 'Testspiel');
      expect(content.sections[CartridgeSection.media], hasLength(1));
      expect(content.lua, isEmpty);
    });
  });

  group('Inhalt', () {
    late CartridgeContent content;
    setUpAll(() async => content = await _read(_file));

    test('Zone mit verschleiertem Namen', () {
      final zone = _entry(content, CartridgeSection.zones, 'zoneBruecke');
      expect(zone.name, 'Die Brücke');
      expect(_rows(zone.rows)['description'], contains('\nNicht springen!'));
      expect(zone.points, hasLength(3));
      expect(zone.media, ['objBild']);
      expect(_rows(zone.details)['visible'], 'true');
    });

    test('Gegenstand liegt in der Zone', () {
      final item = _entry(content, CartridgeSection.items, 'itemStein');
      expect(_rows(item.rows)['container'], 'zoneBruecke');
    });

    test('Variablen', () {
      expect(
        {
          for (final entry in content.sections[CartridgeSection.variables]!)
            entry.lua: entry.rows.single.value,
        },
        {'Punkte': '0', 'Loesung': 'blau'},
      );
    });

    test('Meldungen mit Bild und Knöpfen, auch in Rückrufen', () {
      final start = [
        for (final entry in content.sections[CartridgeSection.messages]!)
          if (entry.lua == 'objSpiel.OnStart') _texts(entry.steps),
      ];
      expect(start, [
        [
          'text: Los geht es',
          'image: objBild',
          'button: Weiter',
          'button: Ende',
        ],
        ['text: Viel Erfolg'],
      ]);
    });

    test('Hashwerte werden gelöst', () {
      final input = _entry(content, CartridgeSection.inputs, 'inpRichtung');
      final [found, near, other] = input.answers;
      expect(found.hashes.map((h) => h.hash), [49001, 44793]);
      for (final (:hash, :matches) in found.hashes) {
        expect(matches, isNotEmpty);
        for (final match in matches) {
          expect(urwigoHash(match), hash);
        }
      }
      expect(found.hashes.last.matches, contains('42'));
      expect(_texts(found.steps), ['sound: objTon', 'text: Richtig']);
      expect(near.texts, ['Süden']);
      expect(other.kind, CartridgeAnswerKind.otherwise);
      expect(_texts(other.steps), ['text: Falsch']);
    });

    test('bei einer Auswahl zählen nur ihre Antworten', () {
      final input = _entry(content, CartridgeSection.inputs, 'inpFarbe');
      expect(input.answers.single.hashes.single.matches, ['blau']);
      expect(_texts(input.answers.single.steps), ['text: Blau stimmt']);
    });

    test('Zahlen, Vergleiche und Variablen als Antwort', () {
      final input = _entry(content, CartridgeSection.inputs, 'inpZahl');
      expect(
        [for (final answer in input.answers) answer.texts],
        [
          ['nil'],
          ['≥ 10'],
          ['Punkte = 0'],
        ],
      );
      expect(_texts(input.answers.first.steps), ['text: Bitte eine Zahl']);
    });

    test('lesbarer Lua-Code', () {
      expect(content.lua, isNot(contains('Die Brücke')));
      expect(content.readableLua, contains('zoneBruecke.Name = "Die Brücke"'));
    });

    test('Medien als Dateien und als ZIP', () {
      final media = content.sections[CartridgeSection.media]!;
      expect(media.map((entry) => entry.name), [
        'Wegweiser',
        'Glocke',
        'Fehlt',
      ]);
      final file = cartridgeMedia(_file, media.first)!;
      expect((file.name, file.mime), ('schild.png', 'image/png'));
      expect(file.bytes, pngDot);
      expect(cartridgeMedia(_file, media[1])!.mime, 'audio/wav');
      expect(cartridgeMedia(_file, media.last), isNull);

      final zip = cartridgeMediaZip(_file, content);
      final text = latin1.decode(zip.bytes);
      expect(text, contains('schild.png'));
      expect(text, contains('schild (2).png'), reason: 'gleicher Name');
      expect(cartridgeBytecode(_file, content)!.bytes, _lua);
    });

    test('Karte', () {
      final all = readDrawingText(cartridgeMap(content)!)!;
      expect(
        [
          for (final point in all.points)
            if (point.visible) point.name,
        ],
        ['Testspiel', 'Die Brücke'],
      );
      expect(all.lines.single.points, hasLength(4));
      final zones = cartridgeMap(content, only: CartridgeSection.zones);
      expect(readDrawingText(zones!)!.points, hasLength(4));
      expect(cartridgeMap(content, only: CartridgeSection.tasks), isNull);
    });
  });

  group('Cartridges aus den Tests der alten App', () {
    CartridgeCode code(String name) => CartridgeCode.read(
      File('test/fixtures/lua_decompiler/$name.lua').readAsStringSync(),
    );
    List<CartridgeEntry> of(CartridgeCode code, CartridgeSection section) =>
        code.sections[section]!;

    test('Wherigo Kit', () {
      final kit = code('055');
      expect(kit.builder, 'Wherigo Kit');
      expect(of(kit, CartridgeSection.zones), isNotEmpty);
      expect(kit.isComplete, isTrue);
    });

    test('Groundspeak: jede Antwort steht bei ihrer Frage', () {
      final inputs = of(code('058'), CartridgeSection.inputs);
      String answer(String lua) => inputs
          .firstWhere((entry) => entry.lua == lua)
          .answers
          .first
          .texts
          .single;
      expect(answer('zinputToiToi'), '21');
      expect(answer('zinputKugeln'), '8');
    });

    test('Earwigo: Meldungen, eingebauter Timer zählt nicht mit', () {
      final earwigo = code('064');
      expect(earwigo.builder, 'Earwigo Webbuilder');
      expect(of(earwigo, CartridgeSection.timers), isEmpty);
      expect(of(earwigo, CartridgeSection.messages), hasLength(3));
      expect(
        of(
          earwigo,
          CartridgeSection.variables,
        ).where((entry) => entry.lua == 'var_entfernung'),
        hasLength(1),
      );
    });
  });
}
