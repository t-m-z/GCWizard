import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/crypto_and_encodings/porta/logic/porta.dart';

void main() {
  group("Porta: togglePorta:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': '', 'key': '', 'version': PortaTableVersion.ORIGINAL, 'classic': false, 'expectedOutput': ''},
      {
        'input': 'The quick brown fox jumps.',
        'key': 'foxbrown',
        'version': PortaTableVersion.ORIGINAL,
        'classic': true,
        'expectedOutput': 'IOTDOVVGHLSIDSEA'
      },
      {
        'input': 'IOTDOVVGHLSIDSEA',
        'key': 'foxbrown',
        'version': PortaTableVersion.ORIGINAL,
        'classic': true,
        'expectedOutput': 'THEQICBRONFOXMPS'
      },
      {
        'input': 'Defend the eastwall of the castle',
        'key': 'kingarthur',
        'version': PortaTableVersion.REVERSE,
        'classic': false,
        'expectedOutput': 'VVYUAYKXOZSBAGNTULPLZVVQFLUU'
      },
      {
        'input': 'VVYUAYKXOZSBAGNTULPLZVVQFLUU',
        'key': 'kingarthur',
        'version': PortaTableVersion.REVERSE,
        'classic': false,
        'expectedOutput': 'DEFENDTHEEASTWALLOFTHECASTLE'
      },
      {
        'input': 'chiffredeporta',
        'key': 'acier',
        'version': PortaTableVersion.ORIGINAL,
        'classic': false,
        'expectedOutput': 'PTRQXEQZPKBFKY'
      },
      {
        'input': 'ABCDEFG',
        'key': 'ABCDEFG',
        'version': PortaTableVersion.ORIGINAL,
        'classic': false,
        'expectedOutput': 'NOOPPQQ'
      },
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = togglePorta(
            elem['input'] as String, elem['key'] as String,
            version: elem['version'] as PortaTableVersion, classic: elem['classic'] as bool);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });


  group("Porta: classic table", () {
    test('neighbouring key letters share one of eleven rows', () {
      var rows = <String>{};
      for (var pair in 'AB CD EF GH IL MN OP QR ST VX YZ'.split(' ')) {
        var row = togglePorta('ABCDEFGHILM', pair[0], classic: true);
        expect(togglePorta('ABCDEFGHILM', pair[1], classic: true), row, reason: pair);
        rows.add(row);
      }
      expect(rows.length, 11);
    });

    test('key without usable letters', () {
      expect(togglePorta('ABC', 'JK', classic: true), '');
      expect(togglePorta('ABC', '12'), '');
    });
  });
}
