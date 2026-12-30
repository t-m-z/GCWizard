// QR-Code und Strichcode: erzeugen und lesen. Die Bilder in fixtures/barcodes
// stammen aus zxing-cpp, nicht aus der hier geprüften Bibliothek.
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<List<(String, String)>> _read(Uint8List bytes) async {
  final output = await runOk('qr_code', {
    'mode': 'decode',
    'file': FileValue('code.png', bytes),
  });
  final texts = [
    for (final (labelKey: _, :output) in (output as SectionsOutput).sections)
      output.display,
  ];
  return [for (var i = 0; i < texts.length; i += 2) (texts[i + 1], texts[i])];
}

Uint8List _fixture(String name) =>
    File('test/fixtures/barcodes/$name').readAsBytesSync();

Map<String, Object?> _encode(
  String input, {
  String level = 'low',
  int version = 1,
  int size = 5,
}) => {
  'mode': 'encode',
  'input': input,
  'level': level,
  'version': version,
  'module_size': size,
};

Future<(Uint8List, String)> _write(Map<String, Object?> values) async {
  final sections = (await runOk('qr_code', values) as SectionsOutput).sections;
  return (
    (sections.first.output as BinaryOutput).bytes,
    sections.last.output.display,
  );
}

void main() {
  const codes = {
    'qrcode': ('QR-Code', 'Größe N 52° 12.345'),
    'datamatrix': ('Data Matrix', 'GC1ABCD'),
    'aztec': ('Aztec', 'Hello Aztec'),
    'pdf417': ('PDF417', 'Hello PDF417 World'),
    'ean13': ('EAN-13', '4006381333931'),
    'ean8': ('EAN-8', '96385074'),
    'code128': ('Code 128', 'ABC-1234'),
    'code39': ('Code 39', 'GC4XYZ'),
    'code93': ('Code 93', 'GC4XYZ'),
    'itf': ('ITF', '12345678901231'),
    'upca': ('UPC-A', '036000291452'),
    'upce': ('UPC-E', '01234565'),
    'codabar': ('Codabar', '12345'),
  };
  for (final MapEntry(key: name, value: code) in codes.entries) {
    test('liest $name', () async {
      expect(await _read(_fixture('$name.png')), [code]);
    });
  }

  test('liest umgekehrte und gedrehte Codes', () async {
    expect(await _read(_fixture('qrcode_inverted.png')), [codes['qrcode']]);
    expect(await _read(_fixture('ean13_turned.png')), [codes['ean13']]);
  });

  test('liest schräge, unscharfe Codes vor unruhigem Grund', () async {
    for (final name in ['qrcode', 'code128', 'ean13']) {
      expect(await _read(_fixture('${name}_photo.jpg')), [codes[name]]);
    }
  });

  test('liest mehrere QR-Codes in einem Bild', () async {
    expect(
      await _read(_fixture('two.png')),
      unorderedEquals([codes['qrcode'], ('QR-Code', 'Zweiter Code')]),
    );
  });

  test('liest, was es erzeugt', () async {
    for (final (values, version) in [
      (_encode('GC1ABC'), '1 (21 × 21)'),
      (_encode('Größe 52° € 日本', level: 'high'), '3 (29 × 29)'),
      (
        _encode('N 52° 12.345', level: 'quartile', version: 10, size: 3),
        '10 (57 × 57)',
      ),
      (
        _encode('123456', level: 'medium', version: 40, size: 1),
        '40 (177 × 177)',
      ),
      (_encode('Zeile 1\nZeile 2', version: 3, size: 1), '3 (29 × 29)'),
      (_encode('x' * 2953, size: 2), '40 (177 × 177)'),
    ]) {
      final (bytes, used) = await _write(values);
      expect(used, version);
      expect(await _read(bytes), [('QR-Code', values['input'])]);
    }
  });

  test('zu lang für die Fehlerkorrektur ist ein Fehler', () async {
    await _write(_encode('x' * 1273, level: 'high', size: 1));
    for (final values in [
      _encode('x' * 1274, level: 'high', size: 1),
      _encode('x' * 2954, size: 1),
    ]) {
      final error = await runErr('qr_code', values);
      expect(error.code, 'error_qr_code_length');
    }
  });

  test('ein Bild ohne Code ist ein Fehler', () async {
    final error = await runErr('qr_code', {
      'mode': 'decode',
      'file': FileValue('leer.png', _fixture('none.png')),
    });
    expect(error.code, 'error_qr_code_nothing');
  });
}
