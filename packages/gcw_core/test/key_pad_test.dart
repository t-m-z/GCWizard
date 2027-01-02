// Tasten unter Textfeldern: Was ein Tool verschlüsselt, lässt sich damit tippen.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<KeyPad?> _pad(String id, Map<String, Object?> values) async {
  final tool = (await loadTool(id)).tool as HasKeyPad;
  return tool.keyPad('input', {'mode': 'decode', ...values});
}

List<String> _texts(KeyPad? pad) => [
  for (final row in pad!.rows)
    for (final key in row) ?key?.text,
];

String _text(ToolOutput output) => output is SectionsOutput
    ? output.sections.first.output.copy!
    : output.copy!;

/// Zerlegt [text] in Tasten, die längste zuerst; `null`, wenn eine fehlt.
String? _missing(String text, List<String> keys) {
  final longest = [...keys]..sort((a, b) => b.length - a.length);
  for (var rest = text; rest.isNotEmpty;) {
    final key = longest.where(rest.startsWith).firstOrNull;
    if (key == null) return rest;
    rest = rest.substring(key.length);
  }
  return null;
}

void main() {
  const letters = 'ABCDEFGHIKLMNOPQRSTUVWXYZ';
  for (final (id, input, values) in [
    ('abaddon', letters, {'yen': 'x', 'my': 'y', 'thorn': 'z'}),
    ('decabit', 'GC', {'plus': 'o', 'minus': 'u'}),
    ('tomtom', letters, {'slash': '1', 'backslash': '2'}),
    ('slash_and_pipe', letters, {'slash': 'a', 'pipe': 'b', 'backslash': 'c'}),
    for (final code in ['itu', 'patent1838', 'vail1844', 'gerke', 'steinheil'])
      ('morse', 'GCW IST TOLL', {'code': code}),
  ]) {
    test('$id ${values.values.join(' ')}', () async {
      final defaults = {
        for (final f in (await loadTool(id)).definition.body.fields)
          f.id: ?f.defaultValue,
        ...values,
      };
      final code = _text(
        await runOk(id, {'mode': 'encode', 'input': input, ...values}),
      ).replaceAll('\u2060', '').replaceAll(RegExp('\u2003+| {2,}'), ' ');
      final keys = _texts(await _pad(id, defaults));
      expect(_missing(code, keys), isNull, reason: '$code mit $keys');
      expect(await _pad(id, {...defaults, 'mode': 'encode'}), isNull);
      final tool = (await loadTool(id)).tool as HasKeyPad;
      expect(tool.keyPad('other', defaults), isNull);
    });
  }

  test(
    'Beghilos: jede Taste ergibt ein Zeichen, in beide Richtungen',
    () async {
      for (final type in ['lower_g_to_six', 'nine_to_six']) {
        for (final mode in ['encode', 'decode']) {
          final pad = await _pad('beghilos', {'mode': mode, 'type': type});
          for (final key in _texts(pad).where((key) => key != ' ')) {
            final values = {'mode': mode, 'type': type, 'input': key};
            final result = _text(await runOk('beghilos', values));
            expect(result, hasLength(1), reason: '$values');
          }
        }
      }
    },
  );

  test('Morse: Die Tasten tippen lesbare Zeichen', () async {
    for (final (code, text, expected) in [
      ('itu', '.- -... | -.-.', 'AB C'),
      ('patent1838', '.. –', null),
      ('steinheil', '. ·', null),
    ]) {
      final output = _text(
        await runOk('morse', {'mode': 'decode', 'input': text, 'code': code}),
      );
      expect(output, expected ?? isNot(anyOf(isEmpty, contains('?'))));
    }
  });

  test('leere und doppelte Ersatzzeichen bekommen keine Taste', () async {
    for (final slash in ['', 'x']) {
      final keys = _texts(
        await _pad('tomtom', {'slash': slash, 'backslash': 'x'}),
      );
      expect(keys, ['x', if (slash != '') 'xx', ' ']);
    }
    expect(_texts(await _pad('decabit', {'plus': '', 'minus': '-'})), [
      '-',
      ' ',
    ]);
  });

  test('DTMF: zwei Frequenzen ergeben eine Taste', () async {
    final keys = _texts(await _pad('dtmf', {}));
    expect(keys, hasLength(8));
    final output = await runOk('dtmf', {
      'mode': 'decode',
      'input': '${keys[1]}${keys[5]}${keys[7]}${keys[0]}',
    });
    expect(_text(output), '5A');
  });

  test('WASD: Lage der Tasten, eigene Tasten', () async {
    final arrows = await _pad('wasd', {'keys': 'cursors'});
    expect(
      [
        for (final row in arrows!.rows)
          [for (final key in row) key!.text].join(),
      ],
      ['↖↑↗', '← →', '↙↓↘'],
    );
    final four = await _pad('wasd', {'keys': 'nwse'});
    expect(four!.rows.first.map((key) => key?.text), [null, 'N', null]);
    expect(await _pad('wasd', {'keys': 'custom', 'own_keys': 'abc'}), isNull);
    expect(_texts(await _pad('wasd', {'keys': 'custom', 'own_keys': 'abcd'})), [
      'a',
      'b',
      ' ',
      'd',
      'c',
    ]);
  });
}
