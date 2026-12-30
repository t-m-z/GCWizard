// Sicherung im heutigen Format (STATE-020, ui:ST-207 bis ST-232).
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/backup.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

final _all = BackupSection.values.toSet();

String _record(Object data) => jsonEncode({'v': 1, 'data': data});

Map<String, Object?> _entry(String id, String at) => {
  'id': id,
  'toolId': 'rotation_rot13',
  'at': at,
  'summary': id,
  'values': {'input': id},
};

Future<InMemoryKeyValueStore> _store(Map<String, Object> values) async {
  final store = InMemoryKeyValueStore();
  for (final MapEntry(:key, :value) in values.entries) {
    value is List<String>
        ? await store.writeStringList(key, value)
        : await store.writeString(key, value as String);
  }
  return store;
}

Future<Map<String, Object?>> _content(KeyValueStore store) async => {
  for (final key in (await store.keys()).toList()..sort())
    key: ['v1/favorites', 'v1/history/index', 'v1/tabs/index'].contains(key)
        ? await store.readStringList(key)
        : await store.readString(key),
};

final _data = <String, Object>{
  'v1/settings/theme': 'dark',
  'v1/settings/home.layout': _record({'blocks': <Object>[], 'len': 5}),
  'v1/favorites': ['base64', 'morse'],
  'v1/usage/base64': _record({'count': 3, 'lastUsed': '2026-01-02T00:00:00'}),
  'v1/usage.searches': _record({
    'items': ['Morse'],
  }),
  'v1/history/index': ['a'],
  'v1/history/a': _record(_entry('a', '2026-01-01T00:00:00')),
  'v1/tool_data/formulasolver': _record([
    {'id': 1, 'name': 'Eins', 'formulas': <Object>[], 'values': <Object>[]},
  ]),
  'v1/tool_data/clipboard': _record([
    {'id': 'c1', 'text': 'kopiert', 'created': 5},
  ]),
};

/// Nie in einer Sicherung.
final _local = <String, Object>{
  'v1/tabs/index': ['t1'],
  'v1/tabs/t1': '{}',
  'v1/meta/app': _record({'onboarded': true}),
  'favorites': 'alte App',
};

Future<List<int>> _write(
  KeyValueStore store, {
  Set<BackupSection>? sections,
  bool clipboard = true,
}) => writeBackup(
  store,
  sections: sections ?? _all,
  clipboard: clipboard,
  now: DateTime.utc(2026, 1, 2),
);

/// Bricht beim Schreiben von [_key] einmal ab.
final class _FailingStore implements KeyValueStore {
  _FailingStore(this._inner, this._key);
  final KeyValueStore _inner;
  final String _key;
  bool _failed = false;

  @override
  Future<void> writeString(String key, String value) async {
    if (key == _key && !_failed) {
      _failed = true;
      throw const AppException('error_storage_write', kind: ErrorKind.io);
    }
    await _inner.writeString(key, value);
  }

  @override
  Future<void> writeStringList(String key, List<String> value) =>
      _inner.writeStringList(key, value);
  @override
  Future<String?> readString(String key) => _inner.readString(key);
  @override
  Future<List<String>?> readStringList(String key) =>
      _inner.readStringList(key);
  @override
  Future<void> remove(String key) => _inner.remove(key);
  @override
  Future<Set<String>> keys() => _inner.keys();
}

void main() {
  group('Datei', () {
    test('Hin und zurück, ohne Tabs und Meta', () async {
      final bytes = await _write(await _store({..._data, ..._local}));
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      expect(json['format'], 'gcwizard-backup');
      expect(json['version'], 1);
      expect(json['createdAt'], '2026-01-02T00:00:00.000Z');
      expect((json['sections']! as Map)['usage'], {
        'usage.searches': {
          'v': 1,
          'data': {
            'items': ['Morse'],
          },
        },
        'usage/base64': {
          'v': 1,
          'data': {'count': 3, 'lastUsed': '2026-01-02T00:00:00'},
        },
      });

      final target = await _store(const {});
      await applyBackup(
        target,
        readBackup(bytes)!,
        sections: _all,
        mode: BackupMode.replace,
      );
      expect(await _content(target), _data);
    });

    test('Bereiche und Zwischenablage nur auf Wunsch', () async {
      final backup = readBackup(
        await _write(
          await _store(_data),
          sections: {BackupSection.toolData},
          clipboard: false,
        ),
      )!;
      expect(backup.keys, [BackupSection.toolData]);
      expect(backup[BackupSection.toolData]!.keys, ['tool_data/formulasolver']);
    });

    test('Fremde, kaputte und neuere Dateien', () {
      List<int> file(Map<String, Object?> json) =>
          utf8.encode(jsonEncode({'format': 'gcwizard-backup', ...json}));
      Matcher problem(BackupProblem problem) => throwsA(
        isA<BackupException>().having((e) => e.problem, 'problem', problem),
      );
      expect(readBackup(utf8.encode('kein JSON')), isNull);
      expect(readBackup([0xff, 0xfe]), isNull);
      expect(readBackup(utf8.encode('{"favorites":[]}')), isNull);
      expect(
        () => readBackup(file({'version': 2})),
        problem(BackupProblem.newer),
      );
      expect(
        () => readBackup(file({'version': 1})),
        problem(BackupProblem.invalid),
      );
      expect(
        () => readBackup(List.filled(backupMaxBytes + 1, 0x20)),
        problem(BackupProblem.tooLarge),
      );
      expect(
        () => readBackup(
          file({
            'version': 1,
            'sections': {
              'toolData': {
                'tool_data/x': {'v': 2, 'data': 1},
              },
            },
          }),
        ),
        problem(BackupProblem.newer),
      );
      // Unbekanntes und Kaputtes entfällt.
      final backup = readBackup(
        file({
          'version': 1,
          'sections': {
            'settings': {
              'settings/theme': 'dark',
              'settings/x': 3,
              'meta/app': 'x',
              'favorites': ['a'],
            },
            'usage': {'usage/a': 'kein Datensatz'},
            'history': {
              'history/index': ['weg'],
            },
            'fremd': {'a': 'b'},
          },
        }),
      )!;
      expect(backup, {
        BackupSection.settings: {'settings/theme': 'dark'},
        BackupSection.usage: <String, Object>{},
        BackupSection.history: {'history/index': <String>[]},
      });
    });
  });

  group('Laden', () {
    final mine = <String, Object>{
      'v1/settings/theme': 'light',
      'v1/settings/locale': 'de',
      'v1/favorites': ['rotation_rot13', 'base64'],
      'v1/usage/base64': _record({
        'count': 9,
        'lastUsed': '2026-01-01T00:00:00',
      }),
      'v1/usage.searches': _record({
        'items': ['Caesar', 'morse'],
      }),
      'v1/history/index': ['b'],
      'v1/history/b': _record(_entry('b', '2026-01-05T00:00:00')),
      'v1/tool_data/formulasolver': _record([
        {
          'id': 1,
          'name': 'Meine',
          'formulas': <Object>[],
          'values': <Object>[],
        },
        {'id': 2, 'name': 'Eins', 'values': <Object>[]},
      ]),
      'v1/tool_data/clipboard': _record([
        {'id': 'c1', 'text': 'eigener', 'created': 9},
        {'id': 'c2', 'text': 'kopiert', 'created': 1},
      ]),
    };

    Future<Map<String, Object?>> load(
      BackupMode mode, {
      Set<BackupSection>? sections,
      bool clipboard = true,
    }) async {
      final target = await _store({...mine, ..._local});
      await applyBackup(
        target,
        readBackup(await _write(await _store(_data), clipboard: clipboard))!,
        sections: sections ?? _all,
        mode: mode,
      );
      return _content(target);
    }

    test('Ersetzen: nur die gewählten Bereiche, Tabs bleiben', () async {
      expect(await load(BackupMode.replace), {..._data, ..._local});
      expect(
        await load(BackupMode.replace, sections: {BackupSection.favorites}),
        {
          ...mine,
          ..._local,
          'v1/favorites': ['base64', 'morse'],
        },
      );
      expect(
        (await load(
          BackupMode.replace,
          clipboard: false,
        ))['v1/tool_data/clipboard'],
        mine['v1/tool_data/clipboard'],
      );
    });

    test('Ergänzen je Bereich', () async {
      final merged = await load(BackupMode.merge);
      Object? data(String key) =>
          (jsonDecode(merged[key]! as String) as Map)['data'];
      expect(merged['v1/settings/theme'], 'dark');
      expect(merged['v1/settings/locale'], 'de');
      expect(merged['v1/favorites'], ['rotation_rot13', 'base64', 'morse']);
      expect(data('v1/usage/base64'), {
        'count': 9,
        'lastUsed': '2026-01-02T00:00:00.000',
      });
      expect(data('v1/usage.searches'), {
        'items': ['Caesar', 'morse'],
      });
      expect(merged['v1/history/index'], ['b', 'a']);
      expect(data('v1/tool_data/formulasolver'), [
        {
          'id': 1,
          'name': 'Meine',
          'formulas': <Object>[],
          'values': <Object>[],
        },
        {'id': 2, 'name': 'Eins', 'formulas': <Object>[], 'values': <Object>[]},
      ]);
      expect(data('v1/tool_data/clipboard'), [
        {'id': 'c1', 'text': 'eigener', 'created': 9},
        {'id': 'c1-2', 'text': 'kopiert', 'created': 5},
      ]);
    });

    test('Ergänzen: eine gleiche Nummer überschreibt keine Gruppe', () async {
      final target = await _store({
        'v1/tool_data/formulasolver': _record([
          {'id': 1, 'name': 'Meine'},
        ]),
      });
      await applyBackup(
        target,
        readBackup(await _write(await _store(_data)))!,
        sections: {BackupSection.toolData},
        mode: BackupMode.merge,
      );
      final stored = jsonDecode(
        (await target.readString('v1/tool_data/formulasolver'))!,
      ) as Map;
      expect(
        [for (final g in stored['data'] as List) (g['id'], g['name'])],
        [(1, 'Meine'), (2, 'Eins')],
      );
    });

    test('Ergänzen: Punkte beider Karten bleiben', () async {
      String map(double lat) {
        final drawing = MapDrawing();
        drawing.points.add(DrawnPoint(Coordinate(lat, 13)));
        return _record(jsonDecode(writeDrawing(drawing)) as Object);
      }

      final target = await _store({'v1/tool_data/coords_openmap': map(52)});
      await applyBackup(
        target,
        readBackup(
          await _write(await _store({'v1/tool_data/coords_openmap': map(53)})),
        )!,
        sections: _all,
        mode: BackupMode.merge,
      );
      final stored = jsonDecode(
        (await target.readString('v1/tool_data/coords_openmap'))!,
      ) as Map;
      expect(readDrawing(stored['data'])!.points, hasLength(2));
    });

    for (final mode in BackupMode.values) {
      test('Alles oder nichts: ${mode.name}', () async {
        final target = await _store({...mine, ..._local});
        await expectLater(
          applyBackup(
            _FailingStore(target, 'v1/tool_data/formulasolver'),
            readBackup(await _write(await _store(_data)))!,
            sections: _all,
            mode: mode,
          ),
          throwsA(isA<AppException>()),
        );
        expect(await _content(target), {...mine, ..._local});
      });
    }
  });

  group('Oberfläche', () {
    Future<void> tap(WidgetTester tester, String key) async {
      final target = find.byKey(ValueKey(key));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    testWidgets('Speichern: Vorgabe und Dateiname', (tester) async {
      FileValue? saved;
      final services = inMemoryServices(
        storage: await _store(_data),
        saveFile: (file) async {
          saved = file;
          return true;
        },
      );
      await pumpApp(tester, services: services);
      await visit(tester, '/settings');
      await tap(tester, 'settings.backup');
      expect(find.textContaining('not encrypted'), findsOneWidget);
      await tap(tester, 'dialog.done');
      expect(saved!.name, 'gcwizard_2026-01-01.gcw');
      expect(readBackup(saved!.bytes)!.keys, [
        BackupSection.settings,
        BackupSection.favorites,
        BackupSection.toolData,
      ]);
      expect(find.text('File saved.'), findsOneWidget);
    });

    testWidgets('Laden: Vorschau, dann gilt es sofort', (tester) async {
      final bytes = await _write(
        await _store({..._data, 'v1/settings/locale': 'de'}),
      );
      final services = inMemoryServices(
        storage: await _store({
          'v1/favorites': ['beghilos'],
        }),
        filePicker: FakeFilePicker(
          FileValue('a.gcw', Uint8List.fromList(bytes)),
        ),
      );
      await pumpApp(tester, services: services);
      // Ein offener Tab mit Eingabe überlebt das Laden.
      await openFromList(tester, 'ROT-13');
      await enter(tester, 'input', 'HALLO');
      await tester.tap(find.byTooltip('Copy to new tab'));
      await tester.pumpAndSettle();
      await visit(tester, '/settings');
      await tap(tester, 'settings.import');
      expect(find.text('Entries: 2'), findsNWidgets(3));
      await tap(tester, 'dialog.done');
      await settleDataChange(tester);
      expect(find.text('Die Sicherung ist geladen.'), findsOneWidget);
      expect(find.text('Einstellungen'), findsWidgets);
      expect(
        Theme.of(tester.element(find.text('Einstellungen').first)).brightness,
        Brightness.dark,
      );
      expect(await services.storage.readStringList('v1/favorites'), [
        'beghilos',
        'base64',
        'morse',
      ]);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nav.tabs.counter')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Laden: Abbrechen und fremde Datei ändern nichts', (
      tester,
    ) async {
      final picker = FakeFilePicker(
        FileValue(
          'a.gcw',
          Uint8List.fromList(await _write(await _store(_data))),
        ),
      );
      final services = inMemoryServices(filePicker: picker);
      await pumpApp(tester, services: services);
      final before = await services.storage.keys();
      await visit(tester, '/settings');
      await tap(tester, 'settings.import');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      picker.next = FileValue('b', Uint8List.fromList(utf8.encode('{}')));
      await tap(tester, 'settings.import');
      expect(find.text('This is not a backup of GC Wizard.'), findsOneWidget);
      expect(await services.storage.keys(), before);
    });

    testWidgets('Dialoge bei 360 dp und Textskala 3.0', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final services = inMemoryServices(
        filePicker: FakeFilePicker(
          FileValue(
            'a.gcw',
            Uint8List.fromList(await _write(await _store(_data))),
          ),
        ),
      );
      await pumpApp(tester, services: services, size: const Size(360, 640));
      await visit(tester, '/settings');
      for (final id in ['backup', 'import', 'erase']) {
        final card = find.byKey(ValueKey('settings.$id'));
        await tester.scrollUntilVisible(
          card,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    });
  });
}
