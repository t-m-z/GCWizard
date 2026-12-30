// „Symbole im Bild ersetzen“: Tabelle wählen, Zeichen antippen und ändern.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/tools/symbols/symbol_replacer/edits.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

/// Die echten Dateien des Kerns, sofort gelesen: Auf echte Dateizugriffe wartet
/// ein Widget-Test nicht.
final class _CoreAssets implements AssetSource {
  const _CoreAssets();

  @override
  Future<String> loadString(String path) async =>
      File('../gcw_core/$path').readAsStringSync();

  @override
  Future<Uint8List> loadBytes(String path) async =>
      File('../gcw_core/$path').readAsBytesSync();
}

/// Das Bild `A B A` als BMP: ein Kreuz, ein Kasten, ein Kreuz.
Uint8List _picture() {
  const rows = ['.#...###..#..', '###..#.#.###.', '.#...###..#..'];
  const scale = 8, width = 13 * scale + 0, height = 3 * scale;
  const line = (width * 3 + 3) ~/ 4 * 4;
  final data = ByteData(54 + line * height)
    ..setUint16(0, 0x424D)
    ..setUint32(2, 54 + line * height, Endian.little)
    ..setUint32(10, 54, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, width, Endian.little)
    ..setInt32(22, height, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final light = rows[(height - 1 - y) ~/ scale][x ~/ scale] == '.';
      for (var i = 0; i < 3; i++) {
        data.setUint8(54 + y * line + x * 3 + i, light ? 255 : 0);
      }
    }
  }
  return data.buffer.asUint8List();
}

Finder _by(String name) => find.byKey(ValueKey('symbol_replacer.$name'));

/// Das Bild zum Ausschneiden entsteht außerhalb der Testuhr.
Future<void> _settle(WidgetTester tester) async {
  await run(tester);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pumpAndSettle();
}

Future<AppServices> _open(
  WidgetTester tester,
  Map<String, Object?> values,
) async {
  final services = inMemoryServices(
    assets: const _CoreAssets(),
    filePicker: FakeFilePicker(FileValue('a.bmp', _picture())),
  );
  await pumpTool(
    tester,
    'symbol_replacer',
    services: services,
    values: values,
    size: const Size(500, 2400),
  );
  await tester.tap(find.byKey(const ValueKey('field:file.pick')));
  await tester.pumpAndSettle();
  await _settle(tester);
  return services;
}

void main() {
  testWidgets('Text eingeben, trennen, zusammenlegen, zurücksetzen', (
    tester,
  ) async {
    await _open(tester, {'source': 'hand'});
    expect(find.text('???'), findsWidgets);
    expect(find.text('Symbols found: 3, different: 2'), findsOneWidget);

    Future<void> letter(int group, String text) async {
      await tester.tap(_by('group.$group'));
      await tester.pumpAndSettle();
      await tester.enterText(_by('letter'), text);
      await tester.tap(_by('apply'));
      await _settle(tester);
    }

    await letter(0, 'A');
    await letter(1, 'B');
    expect(find.text('ABA'), findsWidgets);
    expect(find.text('Changed by hand: 2'), findsOneWidget);

    // Das zweite Kreuz ist doch etwas anderes.
    await tester.tap(_by('group.0'));
    await tester.pumpAndSettle();
    await tester.tap(_by('split.2'));
    await _settle(tester);
    expect(find.text('AB?'), findsWidgets);

    // Und zwar dasselbe wie der Kasten.
    await tester.tap(_by('group.2'));
    await tester.pumpAndSettle();
    await tester.tap(_by('join.1'));
    await _settle(tester);
    expect(find.text('ABB'), findsWidgets);

    await tester.tap(_by('reset'));
    await _settle(tester);
    expect(find.text('???'), findsWidgets);
  });

  testWidgets('Tippen ins Bild öffnet das Zeichen', (tester) async {
    await _open(tester, {'source': 'hand'});
    final picture = tester.getRect(_by('picture'));
    // Das mittlere von drei Zeichen.
    await tester.tapAt(
      Offset(picture.left + picture.width * 6.5 / 13, picture.center.dy),
    );
    await tester.pumpAndSettle();
    expect(_by('letter'), findsOneWidget);
    expect(_by('join.0'), findsOneWidget);
    // Der Kasten kommt nur einmal vor, da gibt es nichts zu trennen.
    expect(_by('split.1'), findsNothing);
  });

  testWidgets('gefundene Tabelle antippen, andere auswählen', (tester) async {
    await _open(tester, const {});
    final candidates = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(
            'symbol_replacer.candidate.',
          ),
    );
    expect(candidates, findsNWidgets(5));
    expect(_by('choose'), findsNothing);
    await tester.tap(candidates.at(1));
    await _settle(tester);
    expect(candidates, findsNothing);

    await tester.tap(_by('choose'));
    await tester.pumpAndSettle();
    await tester.enterText(_by('filter'), 'zamonian');
    await tester.pumpAndSettle();
    await tester.tap(_by('table.zamonian'));
    await _settle(tester);
    expect(find.text('Zamonian Numbers'), findsOneWidget);
  });

  group('Edits', () {
    Edits read(String json) => Edits.read(json, count: 5, bytes: 9);

    test('gehören zu einem Bild', () {
      final json = (read('')..setText([0, 2], 'A')).toJson();
      expect(read(json).length, 1);
      expect(Edits.read(json, count: 4, bytes: 9).length, 0);
      expect(Edits.read(json, count: 5, bytes: 8).length, 0);
      expect(read('kaputt').length, 0);
    });

    test('nach dem Trennen behält der Rest den Text', () {
      final edits = read('')
        ..setText([0, 2, 3], 'A')
        ..split(0, [0, 2, 3]);
      expect(jsonDecode(edits.toJson()), {
        'count': 5,
        'bytes': 9,
        'moves': [
          [0, 0],
        ],
        'texts': {'2': 'A'},
      });
      edits.join([0], 2);
      expect((jsonDecode(edits.toJson()) as Map)['moves'], [
        [0, 0],
        [0, 2],
      ]);
    });
  });
}
