import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/lua_decompiler/decompile.dart';
import 'package:test/test.dart';

/// Übersetzte Cartridges und ihr Quelltext aus dem Original `unluac` (Java),
/// übernommen aus den Tests der alten App.
const fixtures = 'test/fixtures/lua_decompiler';

/// Mit `luac5.1 -s` übersetzt.
const lua51 =
    'G0x1YVEAAQQIBAgAAAAAAAAAAAAAAAAAAAAAAAAAAggRAAAACoCAA0EAAACBQAAAwYAAAAHB'
    'AABBAQEAgUEBAMGBAQAJAMKDCYDChCJAgANkAAAAAAAAAEfAAgBkQAAACUAAhh4AgAANAAAA'
    'AwAAAAAAAPA/AwAAAAAAAARAAwAAAAAAABzAA5x1AIg85Dd+A5qZmZmZmbk/AwAAFBqZvjxC'
    'BAkAAAAAAAAAYSJiXGMKw6QABAIAAAAAAAAAeAABAQMAAAAAAAAIQAAEAgAAAAAAAABmAAQC'
    'AAAAAAAAAGcAAgAAAAAAAAAAAAAAAgAAAAkAAAABAQMKKAAAAIEAAADBQAAABAEAABQBAAJB'
    'QQAA4AAAgIyAAQHfQP9/xYAAAAQBAADcAAEBFsACgBfAwAMWQACAFwBBAxZAAIAaAAAAFsAA'
    'gAACAAFAAgADlUACBBZAAIADAgAEHgIAAeGAAAAWQPx/GEBBARYAAYCMQEABF4BBARaA/n8W'
    'AACAFgD+f41AQAEZAEABFgD/f8AAAAElAQAA3gAAAB4AgAAHAAAAAwAAAAAAAAAAAwAAAAAA'
    'APA/BAYAAAAAAAAAcGFpcnMAAwAAAAAAAAhAAwAAAAAAABBAAwAAAAAAACRAAwAAAAAAABRA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACgAAAAoAAAAAAQAEBwAAAEsAQADBQAAAXICAAYGA'
    'AABdAAABXgAAAB4AgAADAAAABAIAAAAAAAAAaAADAAAAAAAA8D8DAAAAAAAAAEAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAA';

/// `x = 9223372036854775807 y = 5.0 z = 7 // 2 w = 3 & 1`, mit `luac5.3`.
const lua53 =
    'G0x1YVMAGZMNChoKBAgECAh4VgAAAAAAAAAAAAAAKHdAAQdAYi5sdWEAAAAAAAAAAAABAgUA'
    'AAAIQECACMBAgQhAQYIIwEGDJgCAAAgAAAAEAngT/////////38EAnkDAAAAAAAAFEAEAnoT'
    'AwAAAAAAAAAEAncTAQAAAAAAAAABAAAAAQAAAAAABQAAAAEAAAABAAAAAQAAAAEAAAABAAAA'
    'AAAAAAEAAAAFX0VOVg==';

void main() {
  for (final name in ['055', '058', '064']) {
    test('Cartridge $name ergibt denselben Quelltext wie das Original', () {
      final code = File('$fixtures/$name.luac').readAsBytesSync();
      final source = File('$fixtures/$name.lua').readAsBytesSync();
      expect(decompileLua(code), latin1.decode(source));
    });
  }

  test('Zahlen und Texte bleiben genau', () {
    final source = decompileLua(base64Decode(lua51));
    expect(
      source,
      startsWith(
        'local L0_0\nL0_0 = {\n  1,\n  2.5,\n  -7,\n  1.0E300,\n  0.1,\n'
        r'  123456789012,'
        '\n'
        r'  "a\"b\\c\n\195\164"',
      ),
    );
    expect(source, contains('return A0_8:h(1)(2)'));
  });

  test('derselbe Code ergibt immer denselben Text', () {
    final code = base64Decode(lua51);
    expect(decompileLua(code), decompileLua(code));
  });

  test('ganze Zahlen aus Lua 5.3 behalten 64 Bit', () {
    expect(
      decompileLua(base64Decode(lua53)),
      'x = 9223372036854775807\ny = 5.0\nz = 3\nw = 1\n',
    );
  });

  test('jedes abgeschnittene Ende wird gemeldet', () {
    final code = base64Decode(lua51);
    for (var length = 0; length < code.length; length++) {
      expect(
        () => decompileLua(Uint8List.sublistView(code, 0, length)),
        throwsFormatException,
        reason: '$length Bytes',
      );
    }
  });

  test('andere Dateien und Lua-Versionen werden gemeldet', () {
    expect(() => decompileLua(utf8.encode('print(1)')), throwsFormatException);
    final code = base64Decode(lua51)..[4] = 0x54;
    expect(() => decompileLua(code), throwsFormatException);
  });
}
