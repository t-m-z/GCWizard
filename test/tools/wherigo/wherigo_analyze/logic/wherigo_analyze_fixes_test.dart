import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/wherigo/logic/earwigo_tools.dart';
import 'package:gc_wizard/tools/wherigo/wherigo_analyze/logic/wherigo_analyze.dart';

List<int> _int(int value, int bytes) => [for (var i = 0; i < bytes; i++) (value >> (8 * i)) & 255];

List<int> _text(String text) => [...utf8.encode(text), 0];

/// A cartridge without media around the compiled LUA code of a test.
Uint8List _cartridge(String name) {
  var lua = File('test/tools/wherigo/unluac/resources/$name.luac').readAsBytesSync();
  var header = [
    ...List.filled(24, 0), // coordinates, altitude
    ..._int(1000, 8), // date
    ..._int(0xFFFF, 2), // no splash screen, no icon
    ..._int(0xFFFF, 2),
    ..._text('Geocache'),
    ..._text('Player'),
    ..._int(4711, 8),
    for (var text in ['Name', 'GUID', 'Description', 'Start', '1.0', 'Author', 'Company', 'Device']) ..._text(text),
    ..._int(16, 4),
    ..._text('ABCDEFGHIJKLMNO'),
  ];
  return Uint8List.fromList([
    2, 11, ..._text('CART'),
    ..._int(1, 2), // number of objects
    ..._int(0, 2), ..._int(19 + header.length, 4), // LUA code
    ..._int(header.length, 4), ...header,
    ..._int(lua.length, 4), ...lua,
  ]);
}

Iterable<String> _answers(WherigoCartridge cartridge, String input) => cartridge.cartridgeLUA.Inputs.firstWhere(
    (data) => data.InputLUAName == input).InputAnswers.map((answer) => answer.AnswerAnswer);

void main() {
  test('answers belong to their input, also in a different order', () async {
    var cartridge = await getCartridge(_cartridge('058'));
    expect(_answers(cartridge, 'zinputToiToi'), contains('21'));
    expect(_answers(cartridge, 'zinputKugeln'), contains('8'));
  });

  test('a second analysis starts from the beginning', () async {
    var first = (await getCartridge(_cartridge('058'))).cartridgeLUA;
    var counts = [first.Inputs.length, first.Variables.length, first.BuilderVariables.length, first.Messages.length];
    await getCartridge(_cartridge('064'));
    var again = (await getCartridge(_cartridge('058'))).cartridgeLUA;
    expect([again.Inputs.length, again.Variables.length, again.BuilderVariables.length, again.Messages.length], counts);
    expect(again.Builder, first.Builder);
    expect(again.CartridgeLUAName, first.CartridgeLUAName);
  });

  test('player id', () async {
    expect((await getCartridge(_cartridge('058'))).cartridgeGWC.PlayerID, 4711);
  });

  test('12 PM is noon', () async {
    var cartridge = await getCartridge(_cartridge('056'));
    expect(cartridge.cartridgeLUA.CreateDate, '2022-05-12 12:38:31.000');
  });

  test('invalid files are an error, not a crash', () async {
    var damaged = _cartridge('058').sublist(0, 60);
    for (var file in [Uint8List.fromList([2, 11]), utf8.encode('This is no cartridge'), damaged]) {
      var cartridge = await getCartridge(file);
      expect(cartridge.resultStatus, WHERIGO_ANALYSE_RESULT_STATUS.ERROR_GWC);
      expect(cartridge.results, isNotEmpty);
    }
    // the next one is fine again
    expect((await getCartridge(_cartridge('058'))).cartridgeGWC.ResultStatus, WHERIGO_ANALYSE_RESULT_STATUS.OK);
  });

  test('entities count one character in WWB_deobf only', () {
    expect(deobfuscateEarwigoText('&amp;K', EARWIGO_DEOBFUSCATION.WWB_DEOBF), '&amp;A');
    expect(deobfuscateEarwigoText('A&nbsp;A', EARWIGO_DEOBFUSCATION.GSUB_WIG), 'J L');
  });
}
