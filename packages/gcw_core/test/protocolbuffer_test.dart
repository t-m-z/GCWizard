// Protocol Buffers. Die Beispiele stammen aus den Tests der alten App und aus
// der Beschreibung des Formats von Google.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<SectionsOutput> decode(String input) async =>
    await runOk('protocolbuffer', {'mode': 'decode', 'input': input})
        as SectionsOutput;

void main() {
  test('verschachtelte Nachricht', () async {
    final output = await decode(
      '0a180a0a0a014e10251815209703120a0a0157107a180320c704122248616e6765722c'
      '20757020686967682c206e6f7420696e2076656765746174696f6e',
    );
    expect((output.sections[0].output as TextOutput).value, '''
Message {
  1: Message {
    1: Message {
      1: "N"
      2: 37
      3: 21
      4: 407
    }
    2: Message {
      1: "W"
      2: 122
      3: 3
      4: 583
    }
  }
  2: "Hanger, up high, not in vegetation"
}''');
    final details = (output.sections[1].output as TableOutput).rows;
    expect(
      details,
      contains(equals(['1.1.2', 'protocolbuffer.type_varint', '37'])),
    );
    expect(
      details,
      contains(equals(['1.1.1', 'protocolbuffer.type_text', 'N'])),
    );
  });

  test('alle Arten', () async {
    // Feld 1 = −2, Feld 2 = 52,5 als double, Feld 3 = 1,5 als float,
    // Feld 4 als Gruppe mit Feld 5 = 150, Feld 6 mit einem einzelnen Byte.
    final output = await decode(
      '08feffffffffffffffff01 110000000000404a40 1d0000c03f 23289601 24 3201ff',
    );
    expect((output.sections[0].output as TextOutput).value, '''
Message {
  1: -2
  2: 4632585535448154112
  3: 1069547520
  4: Message {
    5: 150
  }
  6: 0xff
}''');
    expect((output.sections[1].output as TableOutput).rows, [
      ['1', 'protocolbuffer.type_varint', '-2'],
      ['2', 'protocolbuffer.type_fixed64', '4632585535448154112'],
      ['2', 'protocolbuffer.type_float', '52.5'],
      ['3', 'protocolbuffer.type_fixed32', '1069547520'],
      ['3', 'protocolbuffer.type_float', '1.5'],
      ['4', 'protocolbuffer.type_group', ''],
      ['4.5', 'protocolbuffer.type_varint', '150'],
      ['6', 'protocolbuffer.type_bytes', 'ff'],
    ]);
  });

  test('schreiben und Base64', () async {
    final output = await runOk('protocolbuffer', {
      'mode': 'encode',
      'texts': 'lat\nN\n52\n${'x' * 300}',
    }) as SectionsOutput;
    final hex = (output.sections[0].output as TextOutput).value;
    expect(hex, startsWith('0a036c61740a014e0a0235320aac0278'));
    final base64 = (output.sections[1].output as TextOutput).value;
    final texts = [
      for (final input in [hex, base64, base64.replaceAll('=', '')])
        ((await decode(input)).sections[0].output as TextOutput).value,
    ];
    expect(texts.toSet(), hasLength(1));
    expect(texts.first, contains('  1: "52"\n'));
  });

  test('Fehler', () async {
    for (final (input, error) in [
      ('hallo!', 'input'),
      ('0a05', 'message'),
      ('08ffffffffffffffffffff01', 'message'),
      ('0001', 'message'),
      ('24', 'message'),
      ('2324a0', 'message'),
    ]) {
      expect(
        (await runErr('protocolbuffer', {
          'mode': 'decode',
          'input': input,
        })).code,
        'error_protocolbuffer_$error',
        reason: input,
      );
    }
  });
}
