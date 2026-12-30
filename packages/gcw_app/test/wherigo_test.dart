// Wherigo-Cartridge: Kopfdaten, Listen, Suche, Bilder, Lua-Code, Speichern.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../gcw_core/test/support/cartridge.dart';
import 'support/fake_file_picker.dart';
import 'support/fake_sound.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String name) => find.byKey(ValueKey('wherigo.$name'));

final _bytes = cartridge(
  File('../gcw_core/test/fixtures/wherigo/cartridge.luac').readAsBytesSync(),
  media: [(3, pngDot), (18, wavStart), null],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late List<FileValue> saved;
  late FakeSound sound;

  Future<void> open(WidgetTester tester, {Uint8List? bytes}) async {
    saved = [];
    sound = FakeSound();
    await pumpTool(
      tester,
      'wherigo',
      services: inMemoryServices(
        filePicker: FakeFilePicker(FileValue('spiel.gwc', bytes ?? _bytes)),
        sound: sound,
        saveFile: (file) async {
          saved.add(file);
          return true;
        },
      ),
    );
    await _tap(tester, find.text('Choose file'));
    await run(tester);
  }

  testWidgets('Kopfdaten, technische Angaben auf Wunsch', (tester) async {
    await open(tester);
    expect(find.text('Testspiel'), findsWidgets);
    expect(find.text('ABCDEFGHIJKLMNO'), findsOneWidget);
    expect(find.text('guid-1'), findsNothing);
    expect(_key('open_hex'), findsNothing);
    expect(_key('picture.objBild'), findsOneWidget, reason: 'Titelbild');
    await _tap(tester, _key('technical'));
    expect(find.text('guid-1'), findsOneWidget);
    expect(_key('open_hex'), findsOneWidget);
    // Was leer ist, steht nicht in der Liste.
    expect(_key('zones'), findsOneWidget);
    expect(_key('tasks'), findsNothing);
  });

  testWidgets('Zonen: Name statt Code, Suche, Karte', (tester) async {
    await open(tester);
    await _tap(tester, _key('items'));
    expect(find.text('Die Brücke'), findsOneWidget, reason: 'liegt dort');
    await _tap(tester, _key('close'));

    await _tap(tester, _key('zones'));
    expect(find.text('Zones (1)'), findsOneWidget);
    expect(find.text('Die Brücke'), findsOneWidget);
    expect(find.text('zoneBruecke'), findsNothing);
    await _tap(tester, _key('section_technical'));
    expect(find.text('zoneBruecke'), findsOneWidget);
    await tester.enterText(_key('filter'), 'gibt es nicht');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.enterText(_key('filter'), 'BRÜCKE');
    await tester.pumpAndSettle();
    expect(find.text('Die Brücke'), findsOneWidget);
    await _tap(tester, _key('section_map'));
    // `pumpTool` hat keine Tabs; die Karte selbst prüft der Kern.
    expect(_key('filter'), findsNothing);
  });

  testWidgets('Fragen mit gelösten Hashwerten', (tester) async {
    await open(tester);
    await _tap(tester, _key('inputs'));
    expect(find.textContaining('only holds the hash'), findsOneWidget);
    await tester.enterText(_key('filter'), 'Farbe');
    await tester.pumpAndSettle();
    expect(find.text('blau'), findsOneWidget);
    expect(find.text('Blau stimmt'), findsOneWidget);
    expect(find.text('Multiple choice'), findsOneWidget);
    expect(find.text('Hash 24815'), findsNothing);
    await _tap(tester, _key('section_technical'));
    expect(find.text('Hash 24815'), findsOneWidget);
  });

  testWidgets('Medien ansehen und speichern', (tester) async {
    await open(tester);
    await _tap(tester, _key('media'));
    expect(find.textContaining('not included'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('sound.play')));
    expect(sound.calls.single, 'play ${wavStart.length} audio/wav');
    await _tap(tester, _key('picture.objBild').last);
    await _tap(tester, _key('save.schild.png').last);
    expect(saved.single.bytes, pngDot);
    await _tap(tester, _key('close').last);
    await _tap(tester, _key('close'));
    await _tap(tester, _key('all_media'));
    expect(saved.last.name, 'media.zip');
    await _tap(tester, _key('save_lua'));
    expect(utf8.decode(saved.last.bytes), contains('Die Brücke'));
  });

  testWidgets('Lua-Code: lesbar oder wie in der Datei, mit Suche', (
    tester,
  ) async {
    await open(tester);
    await _tap(tester, _key('lua'));
    await tester.enterText(_key('code_filter'), 'zoneBruecke.Name');
    await tester.pumpAndSettle();
    expect(find.textContaining('Die Brücke'), findsOneWidget);
    await _tap(tester, _key('readable'));
    expect(find.textContaining('Die Brücke'), findsNothing);
    expect(find.textContaining('_x1('), findsOneWidget);
  });

  testWidgets('Lua-Code nicht lesbar: Hinweis, Rest bleibt', (tester) async {
    await open(tester, bytes: cartridge(utf8.encode('kein Lua')));
    expect(_key('problem'), findsOneWidget);
    expect(find.text('Testspiel'), findsWidgets);
    expect(_key('lua'), findsNothing);
  });
}
