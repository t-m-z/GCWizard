// QR-Codes und Strichcodes in gezeichneten Feldern: Binärcode zu Bild, Tupper.
import 'dart:math';

import 'package:gcw_core/domain/barcodes/barcode_reader.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// EAN-13 4006381333931 aus der Beschreibung des Codes, Feld für Feld.
const _ean =
    '101000110101001110101111011110100010010110011010'
    '10100001010000101000010111010010000101100110101';

String _bits(List<List<bool>> rows) => [
  for (final row in rows) [for (final dark in row) dark ? '1' : '0'].join(),
].join('\n');

Future<List<Barcode>> _read(String rows) {
  final lines = rows.split('\n');
  return readBarcodeCells(
    [
      for (final line in lines)
        for (final sign in line.split('')) sign == '1',
    ],
    lines.first.length,
    RunContext(),
  );
}

List<String?> _codes(ToolOutput output, String key) => [
  for (final section in (output as SectionsOutput).sections)
    if (section.labelKey == key) section.output.copy,
];

void main() {
  test('QR-Codes, auch umgekehrt', () async {
    for (final text in ['A', 'https://example.org/äöü', 'x' * 1500]) {
      final bits = _bits(qrModules(text));
      final swapped = bits
          .replaceAll('1', 'x')
          .replaceAll('0', '1')
          .replaceAll('x', '0');
      expect(await _read(bits), [(type: 'QR-Code', text: text)]);
      expect(await _read(swapped), [(type: 'QR-Code', text: text)]);
    }
  });

  test('Strichcode als Zeile, als Fläche und gedreht', () async {
    const code = [(type: 'EAN-13', text: '4006381333931')];
    expect(await _read(_ean), code);
    expect(await _read(List.filled(30, _ean).join('\n')), code);
    expect(
      await _read([for (final sign in _ean.split('')) sign * 20].join('\n')),
      code,
    );
  });

  test('Zufallsmuster ergeben keinen Code', () async {
    final random = Random(1);
    for (final (width, height) in [(21, 21), (106, 17), (200, 200), (30, 2)]) {
      for (var i = 0; i < 10; i++) {
        final cells = List.generate(width * height, (_) => random.nextBool());
        expect(await readBarcodeCells(cells, width, RunContext()), isEmpty);
      }
    }
  });

  test('Binärcode zu Bild und Tupper zeigen den Inhalt', () async {
    final modules = qrModules('N 52° 31.123');
    final size = modules.length;
    final image = await runOk('binary2image', {'input': _bits(modules)});
    expect(_codes(image, 'binary2image.code'), ['N 52° 31.123']);
    expect(
      _codes(
        await runOk('binary2image', {'input': '0110\n1001'}),
        'binary2image.code',
      ),
      isEmpty,
    );

    // k zählt spaltenweise von unten.
    var k = BigInt.zero;
    for (var x = size - 1; x >= 0; x--) {
      for (var y = 0; y < size; y++) {
        k = (k << 1) + (modules[y][x] ? BigInt.one : BigInt.zero);
      }
    }
    final tupper = await runOk('tupper_formula', {
      'mode': 'decode',
      'k': '${k * BigInt.from(size)}',
      'width': size,
      'height': size,
      'colors': 2,
    });
    expect(_codes(tupper, 'tupper_formula.code'), ['N 52° 31.123']);
  });
}
