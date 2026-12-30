// Dateien und Bilder in der App (ADR-0052, UI-029, OUT-011, NAV-029, A-37):
// Dateifeld mit `FilePickerPort`, Bildausgabe, Tool→Tool mit `AssetRef`,
// Dateispeicher je Tab, Speichern (A-49). Kein echter Dateidialog.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/platform/files.dart';
import 'package:gcw_app/src/file_picker_port.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_app/src/ui_kit/gcw_painter.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

FileValue _file(String name, List<int> bytes) =>
    FileValue(name, Uint8List.fromList(bytes));

final _pick = find.byKey(const ValueKey('field:file.pick'));
final _summary = find.byKey(const ValueKey('field:file.summary'));

final class _BrokenPicker implements FilePickerPort {
  const _BrokenPicker();

  @override
  bool get isWired => true;

  @override
  Future<FileValue?> pick({
    List<String> extensions = const [],
    List<String> mimeTypes = const [],
  }) => throw StateError('kaputt');
}

/// Ein Bild von einem Punkt als Hexadezimalzahlen: das Tool macht eine Datei.
const _png = {
  'input':
      '89504e470d0a1a0a0000000d4948445200000001000000010806000000'
      '1f15c4890000000a49444154789c63000100000500010d0a2db4'
      '0000000049454e44ae426082',
  'digits': 'hex',
};

void main() {
  group('Dateifeld mit FilePickerPort (UI-029)', () {
    testWidgets('nicht verdrahtet: Hinweis, Knopf gesperrt, kein Lauf', (
      tester,
    ) async {
      await pumpTool(tester, 'hex_dump');
      expect(
        find.text('Choosing files is not available here.'),
        findsOneWidget,
      );
      expect(tester.widget<ButtonStyleButton>(_pick).onPressed, isNull);
      expect(find.text('No file chosen'), findsOneWidget);
      // Ohne Datei: kein Ergebnis, kein Fehler („Bitte Feld ausfüllen“).
      expect(find.byKey(const ValueKey('result')), findsNothing);
      expect(find.textContaining('highlighted field'), findsNothing);
    });

    testWidgets('Fake-Port speist Bytes ein: Hex-Dump erscheint', (
      tester,
    ) async {
      final picker = FakeFilePicker(_file('a.txt', 'Hello'.codeUnits));
      await pumpTool(
        tester,
        'hex_dump',
        services: inMemoryServices(filePicker: picker),
      );
      expect(find.textContaining('not available here'), findsNothing);
      expect(tester.widget<ButtonStyleButton>(_pick).onPressed, isNotNull);

      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(picker.calls, 1);
      expect(tester.widget<Text>(_summary).data, 'a.txt · 5 B');
      await run(tester);
      expect(find.textContaining('48 65 6c 6c 6f'), findsWidgets);
      expect(find.textContaining('|Hello|'), findsWidgets);

      // „Entfernen“ räumt Auswahl und Ergebnis ab.
      await tester.tap(find.byKey(const ValueKey('field:file.clear')));
      await tester.pumpAndSettle();
      expect(find.text('No file chosen'), findsOneWidget);
      expect(find.textContaining('48 65'), findsNothing);
    });

    testWidgets('Vorschau nur bei Bildern, egal wie die Datei heißt (UI-150)', (
      tester,
    ) async {
      final hex = _png['input']!;
      final bytes = [
        for (var i = 0; i < hex.length; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16),
      ];
      final preview = find.byKey(const ValueKey('field:file.preview'));
      await pumpTool(
        tester,
        'hex_dump',
        values: {'file': _file('bild.dat', bytes)},
      );
      expect(preview, findsOneWidget);
      expect(find.bySemanticsLabel('bild.dat'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('field:file.clear')));
      await tester.pumpAndSettle();
      expect(preview, findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpTool(
        tester,
        'hex_dump',
        values: {'file': _file('text.png', 'Hallo'.codeUnits)},
      );
      expect(preview, findsNothing);
    });

    testWidgets('Abbruch im Dialog ändert nichts', (tester) async {
      final picker = FakeFilePicker(null);
      await pumpTool(
        tester,
        'hex_dump',
        services: inMemoryServices(filePicker: picker),
      );
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(picker.calls, 1);
      expect(find.text('No file chosen'), findsOneWidget);
    });

    testWidgets('Lesefehler: Meldung, das Feld bleibt leer', (tester) async {
      await pumpTool(
        tester,
        'hex_dump',
        services: inMemoryServices(filePicker: const _BrokenPicker()),
      );
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isA<StateError>());
      expect(find.text('The file could not be read.'), findsOneWidget);
      expect(find.text('No file chosen'), findsOneWidget);
    });

    testWidgets('Verweis ohne Datei: ruhiger Hinweis, kein Fehlerkasten', (
      tester,
    ) async {
      final picker = FakeFilePicker(_file('neu.bin', [1, 2, 3]));
      await pumpTool(
        tester,
        'hex_dump',
        services: inMemoryServices(filePicker: picker),
        values: {
          'file': const AssetRef('alt-0', name: 'alt.bin', size: 9).toJson(),
        },
      );
      expect(
        tester.widget<Text>(_summary).data,
        'alt.bin · file is no longer available',
      );
      // Weder Dialog noch Fehlerkarte; es wird auch nicht gerechnet.
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('no longer available.'), findsNothing);
      expect(find.byKey(const ValueKey('result')), findsNothing);
      // Neu wählen heilt es.
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      await run(tester);
      expect(find.textContaining('neu.bin · 3 B'), findsWidgets);
    });

    testWidgets('Filter des Feldes gehen an den Port', (tester) async {
      // hex_dump hat keinen Filter; das Feld reicht die (leeren) Listen durch.
      final picker = FakeFilePicker(_file('a', [1]))
        ..lastExtensions = const ['x'];
      await pumpTool(
        tester,
        'hex_dump',
        services: inMemoryServices(filePicker: picker),
      );
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(picker.lastExtensions, isEmpty);
    });
  });

  group('Bildausgabe (OUT-011, OUT-006)', () {
    testWidgets('ein Bild, aber keinen Kopierknopf', (tester) async {
      await pumpTool(tester, 'hexstring2file', values: _png);
      await run(tester);
      expect(find.byKey(const ValueKey('result.image')), findsOneWidget);
      final image = tester.widget<Image>(
        find.byKey(const ValueKey('result.image')),
      );
      expect(image.image, isA<MemoryImage>());
      expect(find.textContaining('hex.png · '), findsWidgets);
      expect(find.byKey(const ValueKey('gcw_copy')), findsNothing);
    });

    testWidgets('Textskala 3.0 bei 360 dp läuft nicht über', (tester) async {
      await pumpTool(
        tester,
        'hexstring2file',
        values: _png,
        size: const Size(360, 800),
        textScale: 3.0,
      );
      await run(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Speichern (A-49)', () {
    final save = find.byKey(const ValueKey('gcw_save'));

    Future<void> tapSave(WidgetTester tester, FileSaver saver) async {
      await pumpTool(
        tester,
        'hexstring2file',
        values: _png,
        services: inMemoryServices(saveFile: saver),
      );
      await run(tester);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
    }

    testWidgets('Bild: Name, Typ und Bytes gehen an die Plattform', (
      tester,
    ) async {
      FileValue? saved;
      await tapSave(tester, (file) async {
        saved = file;
        return true;
      });
      expect(saved!.name, 'hex.png');
      expect(saved!.mime, 'image/png');
      expect(saved!.bytes.sublist(1, 4), 'PNG'.codeUnits);
      expect(find.text('File saved.'), findsOneWidget);
    });

    testWidgets('Abbruch: keine Meldung', (tester) async {
      await tapSave(tester, (_) async => false);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Schreibfehler: Meldung statt Absturz', (tester) async {
      await tapSave(tester, (_) async => throw StateError('voll'));
      expect(tester.takeException(), isA<StateError>());
      expect(find.text('The file could not be saved.'), findsOneWidget);
    });

    test('Name ohne Endung bekommt eine', () {
      String name(String name, String? mime) =>
          fileNameWithExtension(FileValue(name, Uint8List(0), mime: mime));
      expect(name('a.txt', null), 'a.txt');
      expect(name('output', 'image/png'), 'output.png');
      expect(name('output', 'application/zip'), 'output.bin');
      expect(name('output', null), 'output.bin');
    });

    testWidgets(
      'Zeichnungen: Beschreibung, kein Kopieren, PNG erst beim Tippen',
      (tester) async {
        FileValue? saved;
        await pumpTool(
          tester,
          'beghilos',
          values: {'input': 'ESEL'},
          services: inMemoryServices(
            saveFile: (file) async {
              saved = file;
              return true;
            },
          ),
        );
        await run(tester);
        expect(find.byType(GcwPainter), findsNWidgets(4));
        expect(find.bySemanticsLabel('7353'), findsOneWidget);
        // Nur der Text lässt sich kopieren.
        expect(find.byKey(const ValueKey('gcw_copy')), findsOneWidget);
        expect(saved, isNull);

        await tester.ensureVisible(save);
        // Das Bild entsteht in der Engine, also im echten Ereignis-Loop.
        await tester.runAsync(() async {
          await tester.tap(save);
          for (var i = 0; saved == null && i < 100; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        });
        expect(saved!.name, 'beghilos.png');
        expect(saved!.bytes.sublist(1, 4), 'PNG'.codeUnits);
      },
    );

    testWidgets('Textergebnis hat keinen Speichern-Knopf', (tester) async {
      await pumpTool(tester, 'rotation_rot13', values: {'input': 'abc'});
      await run(tester);
      expect(find.byKey(const ValueKey('gcw_copy')), findsWidgets);
      expect(save, findsNothing);
    });
  });

  group('Tool→Tool mit AssetRef (NAV-029)', () {
    Future<(AppServices, TabsController, String)> seeded() async {
      final services = inMemoryServices();
      final tabs = TabsController(services)
        ..duplicate(await services.loadTool('hexstring2file'), _png);
      return (services, tabs, tabs.tabs.single.id);
    }

    final action = OpenToolAction('hex_dump', {
      'file': _file('bild.png', [0x89, 0x50, 0x4e, 0x47]),
    });

    test(
      'push: Bytes bleiben im Tab-Speicher, im Frame steht nur der Verweis',
      () async {
        final (services, tabs, id) = await seeded();
        expect(await tabs.push(id, action), isTrue);
        final tab = tabs.tabs.single;
        final ref = tab.values['file']! as AssetRef;
        expect(ref.name, 'bild.png');
        expect(tab.assets.resolve(ref)!.bytes, [0x89, 0x50, 0x4e, 0x47]);
        // Persistiert: Metadaten ja, Bytes nie (STATE-043).
        final raw = (await services.storage.readString('v1/tabs/$id'))!;
        final frames =
            ((jsonDecode(raw) as Map)['data'] as Map)['frames'] as List;
        final file = ((frames[1] as Map)['values'] as Map)['file'] as Map;
        expect(file, {'asset': ref.id, 'name': 'bild.png', 'size': 4});
        expect(raw, isNot(contains('137'))); // 0x89 als Zahl: keine Bytes
        tabs.dispose();
      },
    );

    test('Tab schließen gibt den Speicher frei (NAV-036)', () async {
      final (_, tabs, id) = await seeded();
      await tabs.push(id, action);
      final store = tabs.tabs.single.assets;
      expect(store.count, 1);
      tabs.closeTab(id);
      expect(store.count, 0);
      tabs.dispose();
    });

    test('Neustart: Verweis bleibt, Datei ist weg (NAV-037)', () async {
      final (services, tabs, id) = await seeded();
      await tabs.push(id, action);
      tabs.dispose();
      final reloaded = TabsController(services);
      await reloaded.load();
      final tab = reloaded.tabs.single;
      final ref = AssetRef.tryParse(tab.values['file'])!;
      expect(ref.name, 'bild.png');
      expect(tab.assets.resolve(ref), isNull);
      reloaded.dispose();
    });

    test('Tab kopieren: die Datei wandert in den Speicher der Kopie', () async {
      final (services, tabs, id) = await seeded();
      await tabs.push(id, action);
      final original = tabs.tabs.single;
      tabs.duplicate(
        await services.loadTool('hex_dump'),
        original.values,
        afterId: id,
      );
      final copy = tabs.tabs[1];
      final ref = copy.values['file']! as AssetRef;
      expect(copy.assets.resolve(ref)!.bytes, [0x89, 0x50, 0x4e, 0x47]);
      expect(ref.id, isNot((original.values['file']! as AssetRef).id));
      tabs.closeTab(id); // Original weg, Kopie behält die Datei
      expect(copy.assets.resolve(ref), isNotNull);
      tabs.dispose();
    });

    test(
      'Ziel nicht in opensTools wird abgelehnt, Speicher bleibt leer',
      () async {
        final (_, tabs, id) = await seeded();
        final ok = await tabs.push(
          id,
          OpenToolAction('quadratic_equation', {
            'file': _file('x', [1]),
          }),
        );
        expect(ok, isFalse);
        expect(tabs.tabs.single.assets.count, 0);
        tabs.dispose();
      },
    );

    testWidgets('„In anderem Tool öffnen“: das Bild wandert als Datei mit', (
      tester,
    ) async {
      final (services, tabs, id) = await seeded();
      await pumpApp(tester, services: services, size: const Size(800, 900));
      await tester.tap(find.byKey(const ValueKey('nav.tabs')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('tabs.$id')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gcw_open_file')));
      await tester.pumpAndSettle();
      // Ein Bild passt nicht in „Waveform“, das nur Ton annimmt.
      expect(find.byKey(const ValueKey('open_file.waveform')), findsNothing);
      expect(find.byKey(const ValueKey('open_file.qr_code')), findsOneWidget);
      final open = find.byKey(const ValueKey('open_file.hex_dump'));
      expect(open, findsOneWidget);

      await tester.tap(open);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      // Ziel zeigt Dateiname und Größe und hat schon gerechnet.
      expect(tester.widget<Text>(_summary).data, startsWith('hex.png · '));
      expect(find.textContaining('89 50 4e 47'), findsWidgets);
      expect(find.textContaining('no longer available'), findsNothing);

      // Auf der Platte: nur der Verweis des Kind-Frames, die Werte des
      // Eltern-Frames bleiben bei ihm (kein Überschreiben beim Entsorgen).
      await tester.pump(const Duration(seconds: 1));
      final raw = (await services.storage.readString('v1/tabs/$id'))!;
      final frames =
          ((jsonDecode(raw) as Map)['data'] as Map)['frames'] as List;
      expect((frames[0] as Map)['values'], _png);
      final file = ((frames[1] as Map)['values'] as Map)['file'] as Map;
      expect(file.keys.toSet(), {'asset', 'name', 'size', 'mime'});
    });
  });
}
