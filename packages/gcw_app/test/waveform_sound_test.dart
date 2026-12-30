// Gepackter Ton in der App: Der Dienst `decodeSound` entpackt ihn vor dem Lauf.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/fake_file_picker.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

/// Stille mit einem Wert je Millisekunde, 8 Bit.
Uint8List _silence(int length) {
  final data = ByteData(44 + length);
  for (final (at, text) in [(0, 'RIFF'), (8, 'WAVEfmt '), (36, 'data')]) {
    for (final (i, unit) in text.codeUnits.indexed) {
      data.setUint8(at + i, unit);
    }
  }
  for (final (at, value) in [(16, 16), (24, 1000), (28, 1000), (40, length)]) {
    data.setUint32(at, value, Endian.little);
  }
  for (final (at, value) in [(20, 1), (22, 1), (32, 1), (34, 8)]) {
    data.setUint16(at, value, Endian.little);
  }
  return data.buffer.asUint8List()..fillRange(44, 44 + length, 128);
}

void main() {
  Future<void> pick(WidgetTester tester, SoundDecoder? decode) async {
    final file = FileValue(
      'ton.ogg',
      Uint8List.fromList('OggS\x00gepackt'.codeUnits),
    );
    await pumpTool(
      tester,
      'waveform',
      services: inMemoryServices(
        filePicker: FakeFilePicker(file),
        decodeSound: decode,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('field:file.pick')));
    await tester.pumpAndSettle();
    await run(tester);
  }

  testWidgets('OGG wird vor dem Lauf entpackt', (tester) async {
    final asked = <String>[];
    await pick(tester, (bytes, extension) async {
      asked.add(extension);
      return _silence(2500);
    });
    expect(asked, ['ogg']);
    expect(find.textContaining('2.5 s'), findsOneWidget);
    expect(find.textContaining('kbit/s'), findsNothing);
  });

  testWidgets('kann das Gerät es nicht, sagt das Tool es', (tester) async {
    await pick(tester, null);
    expect(find.textContaining('This ogg file cannot be read'), findsWidgets);
  });
}
