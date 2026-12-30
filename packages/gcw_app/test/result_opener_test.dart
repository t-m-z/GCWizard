// „In anderem Tool öffnen“ für Dateien und Farben im Ergebnis.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/result_opener.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  final services = inMemoryServices();

  Future<OpenToolAction> open(String from, String to, FileValue file) async {
    OpenToolAction? action;
    final opener = ResultOpener(
      services.toolById(from)!,
      services,
      (a) async => action = a,
    );
    final target = opener
        .targets(file.name, file.mime)
        .firstWhere((tool) => tool.id == to);
    await opener.open(target, file);
    return action!;
  }

  final png = FileValue('a.png', Uint8List(3), mime: 'image/png');
  final wav = FileValue('a.wav', Uint8List(3), mime: 'audio/wav');

  test(
    'Die Datei landet im Dateifeld, in der Richtung, die sie liest',
    () async {
      expect((await open('image_fliprotate', 'exif', png)).values, {
        'file': png,
      });
      for (final id in ['hiddendata', 'qr_code']) {
        expect((await open('image_fliprotate', id, png)).values, {
          'mode': 'decode',
          'file': png,
        });
      }
      expect((await open('dtmf', 'waveform', wav)).values, {'file': wav});
    },
  );

  test('Nur Ziele, die den Dateityp annehmen', () {
    List<String> ids(FileValue file) => [
      for (final tool in ResultOpener(
        services.toolById('hexstring2file')!,
        services,
        (_) async {},
      ).targets(file.name, file.mime))
        tool.id,
    ];
    expect(ids(png), isNot(contains('waveform')));
    expect(ids(wav), ['hex_dump', 'hiddendata', 'waveform']);
    expect(ids(FileValue('a.bin', Uint8List(1))), ['hex_dump', 'hiddendata']);
  });

  test('Jedes Ziel mit Dateifeld gibt es und öffnet sich nicht selbst', () {
    for (final tool in services.tools) {
      expect(tool.opensTools, isNot(contains(tool.id)), reason: tool.id);
    }
  });

  testWidgets('Farbfeld einer Liste öffnet die Farbräume', (tester) async {
    OpenToolAction? action;
    await pumpTool(
      tester,
      'ralcolorcodes',
      values: {'search': '3000'},
      onOpenTool: (a) async => action = a,
    );
    await run(tester);
    await tester.tap(find.byTooltip('Open in Color converter'));
    expect(action!.toolId, 'colors');
    expect(action!.values['space'], 'hex');
    expect(action!.values['value'], startsWith('#'));
  });
}
