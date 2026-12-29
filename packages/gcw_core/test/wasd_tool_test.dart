import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/wasd/logic/wasd.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

String _result(ToolOutput output) =>
    ((output as SectionsOutput).sections.first.output as TextOutput).value;

void main() {
  Future<String> decode(
    String input, {
    String keys = 'cursors',
    String own = '',
  }) async => _result(
    (await runOk('wasd', {
      'mode': 'decode',
      'input': input,
      'keys': keys,
      'own_keys': own,
    })),
  );
  Future<ToolOutput> encode(
    String input, {
    String keys = 'cursors',
    int seed = 1,
  }) async => (await runOk('wasd', {
    'mode': 'encode',
    'input': input,
    'keys': keys,
    'seed': seed,
  }));

  test('jeder Weg der Liste ergibt seine Ziffer', () async {
    for (final (digit, paths) in wasdPaths.indexed) {
      for (final path in paths) {
        expect(wasdDigit(path), digit, reason: path);
      }
    }
  });

  test('keine Form steht für zwei Ziffern', () async {
    // Rückwärts gezeichnet ist es dieselbe Form.
    const back = {'↑': '↓', '↓': '↑', '←': '→', '→': '←'};
    for (final (digit, paths) in wasdPaths.indexed) {
      for (final path in paths) {
        final reversed = path.split('').reversed.map((a) => back[a]!).join();
        expect(wasdDigit(reversed), digit, reason: path);
      }
    }
  });

  test('Beispiele aus GC8PJEQ', () async {
    expect(
      (await decode('SDWSS.AWDSSA.SAWDWAS.ASSDWA.DWWASS', keys: 'wasd')),
      '49860',
    );
    expect(
      (await decode('ASSDWW DSAWSSDW WWDSSA WWA WDSASDW', keys: 'wasd')),
      '08078',
    );
  });

  test('Verschlüsseln hängt nur von der Startzahl ab', () async {
    expect(_result((await encode('0123'))), _result((await encode('0123'))));
    final all = {
      for (var i = 0; i < 20; i++) _result((await encode('0', seed: i))),
    };
    expect(all.length, greaterThan(5));
    for (final keys in ['nwse', 'arrows', 'numeric', 'vlzr']) {
      expect(
        (await decode(
          _result((await encode('0123456789', keys: keys))),
          keys: keys,
        )),
        '0123456789',
      );
    }
  });

  test('eigene Tasten, unbekannte Wege', () async {
    expect((await decode('oolluur', keys: 'custom', own: 'olur')), '□');
    expect((await decode('OORUUL', keys: 'custom', own: 'OLUR')), '0');
    expect((await decode('^^>vv<', keys: 'arrows')), '0');
    for (final own in ['', 'OLU', 'OOLU', 'OLURX']) {
      final error = (await runErr('wasd', {
        'mode': 'decode',
        'input': 'OO',
        'keys': 'custom',
        'own_keys': own,
      }));
      expect(error.code, 'error_wasd_keys');
    }
    expect(
      (await runErr('wasd', {'mode': 'encode', 'input': '1a', 'seed': 1})).code,
      'error_wasd_digit',
    );
  });

  test('das Bild: ein Weg je Zeichen, ein langer Weg groß', () async {
    Future<SceneOutput> scenes(String input) async =>
        (((await runOk('wasd', {
              'mode': 'decode',
              'input': input,
            })) as SectionsOutput).sections[1].output)
            as SceneOutput;
    final digits = (await scenes('↑↑→↓↓← ↑↑'));
    expect(digits.scenes, hasLength(2));
    expect(digits.large, isFalse);
    expect(digits.scenes.first.width, closeTo(1.6, 1e-9));
    expect(digits.scenes.first.height, closeTo(2.6, 1e-9));
    final drawing = (await scenes('↗' * 20));
    expect(drawing.large, isTrue);
    expect(drawing.scenes.single.width, closeTo(20.6, 1e-9));
  });
}
