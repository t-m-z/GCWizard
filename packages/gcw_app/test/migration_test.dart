// Übernahme der Daten der alten App (STATE-017, STATE-046, EXT-031). Die Werte
// haben die Form, in der die alte App sie schreibt.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_app/src/legacy_decoders.dart';
import 'package:gcw_app/src/legacy_import.dart';
import 'package:gcw_app/src/prefs_key_value_store.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/start_settings.dart';
import 'package:gcw_app/src/tool_data.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fake_file_picker.dart';
import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

final _now = DateTime.utc(2026, 1, 1, 12);

Map<String, Object> _old() => {
  'favorites': [
    'Rot13_rotation_rot13',
    'MorseSelection_morse_selection',
    'WaypointProjection_coords_waypointprojection',
    'GamesSelection_games_selection',
    'GibtEsNicht_gibt_es_nicht',
  ],
  'tool_count': jsonEncode({
    'Rot5_rotation_rot5': 4,
    'Rot18_rotation_rot18': 3,
    'GibtEsNicht_gibt_es_nicht': 9,
  }),
  'formulasolver_formulas': [
    '{"id":1,"name":"Mystery 1","formulas":[{"id":1,"formula":"N 52° [A*B]"}],'
        '"values":[{"id":1,"key":"A","value":"3"},'
        '{"id":2,"key":"B","value":"5-7","type":"interpolate"}]}',
    'kein JSON',
  ],
  'mapview_mapviews': [
    '{"id":1,"name":"","points":[{"uuid":"u1","name":"Start","latitude":52.5,'
        '"longitude":13.4,"coordinateFormat":"coords_dmm","isVisible":true,'
        '"color":"#FF0000"}],"polylines":[]}',
    '{"id":2,"points":[{"uuid":"u1","name":"Zwei","latitude":1.0,'
        '"longitude":2.0,"coordinateFormat":"coords_dec","isVisible":true,'
        '"color":"#FF0000"}],"polylines":[]}',
  ],
  'multidecoder_tools': [
    _decoder('multidecoder_tool_rot18_title'),
    _decoder('multidecoder_tool_rotation_title', {
      'multidecoder_tool_rotation_option_key': 25,
    }),
    _decoder('gibt_es_nicht'),
  ],
  'clipboard_items': [
    jsonEncode({
      'text': 'neu',
      'created':
          '${_now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch}',
    }),
    jsonEncode({
      'text': 'älter ✓',
      'created':
          '${_now.subtract(const Duration(days: 3)).millisecondsSinceEpoch}',
    }),
    '{"text":"ohne Zeit"}',
  ],
  'alphabetvalues_custom_alphabets': [
    '{"key":"u","name":"Mein","alphabet":{"A":"1","Ä":"1,5","SCH":"7"}}',
    '{"key":"v","name":"Mein","alphabet":{"A":"2"}}',
    '{"key":"w","name":"leer","alphabet":{}}',
  ],
  'coord_variablecoordinate_formulas': [
    '{"id":1,"name":"Final","formula":"N 52° [A].000 E 13° 0.000",'
        '"projection":{"distance":"[A]*2",'
        '"distanceUnit":"common_unit_length_nm_name","bearing":"90",'
        '"reverse":true},"values":[{"id":1,"key":"A","value":"1-3"}]}',
    '{"id":2,"name":"","formula":"N 1 E 2","projection":{},"values":[]}',
  ],
  'randomizer_lists': '{"Team":["Anna","Ben"],"Leer":[]}',
  'clipboard_keep_entries_in_days': 7,
  'clipboard_max_items': 25,
  'coord_default_format': 'coords_gausskrueger',
  'coord_default_format_subtype': 'coords_gausskrueger_gk4',
  'default_length_unit': 'nm',
  'coord_default_ellipsoid_type': 'EllipsoidType.USER_DEFINED',
  'coord_default_ellipsoid_name': 'Bessel 1841',
  'coord_default_ellipsoid_a': 6370000.0,
  'coord_default_ellipsoid_invf': 0.0,
  'language_code': 'de',
  'theme_color': 'ThemeType.LIGHT',
  'theme_font_size': 20.0,
  'tabs_use_default_tab': false,
  'tabs_default_tab': 0,
  'tabs_last_viewed_tab': 2,
  'tool_count_sort': true,
  'toollist_show_descriptions': true,
  'toollist_show_examples': false,
};

String _decoder(String type, [Map<String, Object> options = const {}]) =>
    jsonEncode({
      'id': 1,
      'name': type,
      'decoderFunctionName': type,
      'options': [
        for (final MapEntry(key: name, :value) in options.entries)
          {'name': name, 'value': value},
      ],
    });

AppServices _services([KeyValueStore? storage]) =>
    inMemoryServices(now: () => _now, storage: storage);

Future<List<String>> _favorites(AppServices services) async =>
    await services.storage.readStringList('v1/favorites') ?? [];

Future<Map<String, Object?>> _dump(AppServices services) async => {
  for (final key in await services.storage.keys())
    key: key == 'v1/favorites'
        ? await services.storage.readStringList(key)
        : await services.storage.readString(key),
};

void main() {
  // Außerhalb der Testuhr laden: Mehrere Tests teilen sich das Ergebnis.
  setUpAll(() => ensureLocale('de'));

  test('Jeder der 42 alten Schlüssel ist zugeordnet (STATE-017)', () {
    expect(legacyKeys, hasLength(42));
    // Alles Übernommene kommt in den Beispieldaten vor.
    expect(_old().keys.toSet(), {
      for (final MapEntry(:key, :value) in legacyKeys.entries)
        if (value == LegacyUse.taken) key,
    });
  });

  test('Übernimmt jeden Bereich, Kaputtes und Unbekanntes entfällt', () async {
    final services = _services();
    final added = await importLegacyData(services, _old(), replace: false);
    expect(added, (favorites: 3, groups: 1, points: 2, saved: 5));

    Future<Object?> tool(String id) =>
        ToolDataStore(services.storage, id).read();
    Future<String?> setting(String key) =>
        services.storage.readString('v1/settings/$key');

    expect(await _favorites(services), [
      'rotation_rot13',
      'morse',
      'waypoint_projection/geodetic',
    ]);
    // Mitglieder einer Familie zählen einzeln (STATE-031).
    expect(await services.usage.load(), {
      'rotation/rot5': 4,
      'rotation/rot18': 3,
    });
    expect(await tool('formulasolver'), [
      {
        'id': 1,
        'name': 'Mystery 1',
        'formulas': [
          {'id': 1, 'formula': 'N 52° [A*B]'},
        ],
        'values': [
          {'id': 1, 'key': 'A', 'value': '3'},
          {'id': 2, 'key': 'B', 'value': '5-7', 'type': 'interpolate'},
        ],
      },
    ]);
    final map = readDrawing((await tool('coords_openmap'))!)!;
    expect([for (final point in map.points) point.name], ['Start', 'Zwei']);
    expect(await tool('multi_tool'), hasLength(2));
    expect(await tool('shared/alphabets'), [
      {
        'name': 'Mein',
        'values': {'custom_alphabet': 'A = 1\nÄ = 1, 5\nSCH = 7'},
      },
      {
        'name': 'Mein (2)',
        'values': {'custom_alphabet': 'A = 2'},
      },
    ]);
    expect(await tool('randomizer_lists'), [
      {
        'name': 'Team',
        'values': {'items': 'Anna\nBen'},
      },
    ]);
    expect(await tool('coords_variablecoordinate'), [
      {
        'name': 'Final',
        'values': {
          'coordinate': 'N 52° [A].000 E 13° 0.000',
          'variables': 'A = 1-3',
          'bearing': '90',
          'distance': '[A]*2',
          'unit': 'nautical_mile',
          'reverse': true,
        },
      },
      {
        'name': 'N 1 E 2',
        'values': {
          'coordinate': 'N 1 E 2',
          'variables': '',
          'bearing': '',
          'distance': '',
          'unit': 'meter',
          'reverse': false,
        },
      },
    ]);
    expect(
      [for (final entry in await services.clipboard.load()) entry.text],
      ['neu', 'älter ✓'],
    );
    expect(await setting('clipboard.keep_days'), '7');
    expect(await setting('clipboard.keep_entries'), '25');
    expect(await setting('coord.default'), 'coords_gausskrueger');
    expect(await setting('coord.default_subtype'), 'coords_gausskrueger_gk4');
    expect(await setting('length_unit'), 'nautical_mile');
    expect(await setting('coord.ellipsoid'), '6370000 / 298.257223563');
    expect(await setting('locale'), 'de');
    expect(await setting('theme'), 'light');
    expect(await setting('font.level'), 'large');
    expect(await setting('start.page'), 'last');
    expect(await services.storage.readString('v1/meta/last_page'), 'favorites');
    expect(await setting('toollist.sort'), 'frequent');
  });

  test('Schrift, Einheit und alter Formatname', () async {
    Future<String?> imported(String key, Object value, String setting) async {
      final services = _services();
      await importLegacyData(services, {key: value}, replace: true);
      return services.storage.readString('v1/settings/$setting');
    }

    // ui:ST-165: bis 12 klein, bis 18 mittel.
    for (final (size, level) in [
      (12.0, 'small'),
      (13.0, 'medium'),
      (18.0, 'medium'),
      (19.0, 'large'),
    ]) {
      expect(await imported('theme_font_size', size, 'font.level'), level);
    }
    for (final (symbol, unit) in [
      ('km', 'kilometer'),
      ('ft', 'foot'),
      ('kbl', 'cable_length_imperial'),
      ('???', null),
    ]) {
      expect(
        await imported('default_length_unit', symbol, 'length_unit'),
        unit,
      );
    }
    expect(
      await imported('coord_default_format', 'coords_deg', 'coord.default'),
      'coords_dmm',
    );
    expect(
      await imported(
        'coord_default_format_subtype',
        'coords_gausskrueger_gk4',
        'coord.default_subtype',
      ),
      isNull,
    );
  });

  test('Startseite: feste Liste; ohne Angabe bleibt die Vorgabe', () async {
    Future<StartAt> imported(Map<String, Object> old) async {
      final services = _services();
      await importLegacyData(services, old, replace: true);
      return (await StartSettings.load(services.storage)).page;
    }

    for (final (tab, page) in [
      (0, StartAt.tools),
      (1, StartAt.tools),
      (2, StartAt.favorites),
      (7, StartAt.home),
    ]) {
      expect(
        await imported({'tabs_use_default_tab': true, 'tabs_default_tab': tab}),
        page,
      );
    }
    expect(await imported({'tool_count_sort': false}), StartAt.home);
  });

  test('Ellipsoid: bekannter Name, WGS84 und Unbrauchbares', () async {
    Future<String?> imported(String name) async {
      final services = _services();
      await importLegacyData(services, {
        'coord_default_ellipsoid_type': 'EllipsoidType.STANDARD',
        'coord_default_ellipsoid_name': name,
      }, replace: true);
      return services.storage.readString('v1/settings/coord.ellipsoid');
    }

    expect(await imported('coords_ellipsoid_mars'), 'coords_ellipsoid_mars');
    expect(await imported('WGS84'), isNull);
    expect(await imported('gibt es nicht'), isNull);
  });

  test('Ein zweites Mal ändert nichts', () async {
    final services = _services();
    await importLegacyData(services, _old(), replace: true);
    final first = await _dump(services);
    final added = await importLegacyData(services, _old(), replace: true);
    expect(added, (favorites: 0, groups: 0, points: 0, saved: 0));
    expect(await _dump(services), first);
  });

  test('Vorhandenes bleibt; nur die Sicherung ersetzt Einstellungen', () async {
    final services = _services();
    await services.favorites.toggle('quadratic_equation');
    await services.storage.writeString('v1/settings/theme', 'dark');
    await ToolDataStore(services.storage, 'formulasolver').write([
      {'id': 1, 'name': 'Eigene', 'formulas': <Object>[], 'values': <Object>[]},
    ]);

    await importLegacyData(services, _old(), replace: false);
    expect(await services.storage.readString('v1/settings/theme'), 'dark');
    expect(await _favorites(services), hasLength(4));
    final groups =
        (await ToolDataStore(services.storage, 'formulasolver').read())!
            as List<Object?>;
    expect(
      [
        for (final group in groups)
          ((group! as Map)['id'], (group as Map)['name']),
      ],
      [(1, 'Eigene'), (2, 'Mystery 1')],
    );

    await importLegacyData(services, _old(), replace: true);
    expect(await services.storage.readString('v1/settings/theme'), 'light');
  });

  test('Falsche Werte in jedem Schlüssel stören nicht', () async {
    for (final junk in <Object>[
      'x',
      7,
      true,
      1.5,
      ['x', '[]', '{}', '{"points":3}'],
    ]) {
      final services = _services();
      final added = await importLegacyData(services, {
        for (final key in legacyKeys.keys) key: junk,
      }, replace: true);
      expect(added, (
        favorites: 0,
        groups: 0,
        points: 0,
        saved: 0,
      ), reason: '$junk');
    }
  });

  test('Alte Decoder ohne Gegenstück entfallen', () {
    MultiToolInstance? decode(
      String type, [
      Map<String, Object> o = const {},
    ]) => legacyDecoder(jsonDecode(_decoder(type, o)) as Map<String, Object?>);
    expect('${decode('multidecoder_tool_rot18_title')}', contains('rot18'));
    expect(
      decode('multidecoder_tool_coordinateformats_title', {
        'multidecoder_tool_coordinateformats_option_format': 'coords_dmm',
      }),
      isNull,
    );
  });

  test('Eine fremde Datei ist keine Sicherung', () {
    expect(readLegacyBackup(utf8.encode(jsonEncode(_old()))), isNotNull);
    expect(readLegacyBackup(utf8.encode('{"a":1}')), isNull);
    expect(readLegacyBackup(utf8.encode('Text')), isNull);
    expect(readLegacyBackup([0xFF, 0xFE, 0]), isNull);
  });

  group('Erster Start nach dem Update', () {
    for (final prefix in ['', 'gold/']) {
      test('Präfix "$prefix": einmal, alte Schlüssel bleiben', () async {
        SharedPreferences.setMockInitialValues(_old());
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        final services = _services(PrefsKeyValueStore(prefix: prefix));
        await importLegacyPrefs(services);
        expect(await _favorites(services), hasLength(3));
        final legacy = await SharedPreferences.getInstance();
        expect(legacy.getStringList('favorites'), hasLength(5));

        await services.favorites.toggle('morse');
        await importLegacyPrefs(services);
        expect(await _favorites(services), hasLength(2));
      });
    }

    test('Ohne alte Daten bleibt der Speicher leer', () async {
      final services = _services();
      await importLegacyPrefs(services, read: (_) async => {});
      expect(await services.storage.keys(), isEmpty);
    });

    test('Nach einem Abbruch holt der nächste Start alles nach', () async {
      final services = _services();
      await expectLater(
        importLegacyPrefs(services, read: (_) async => throw StateError('x')),
        throwsStateError,
      );
      await importLegacyPrefs(services, read: (_) async => _old());
      expect(await _favorites(services), hasLength(3));
    });

    testWidgets('Die Willkommensseite erscheint trotzdem', (tester) async {
      final services = inMemoryServices(now: () => _now, welcome: true);
      await importLegacyPrefs(services, read: (_) async => _old());
      await tester.pumpWidget(GcWizardApp(services: services));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('welcome.start')), findsOneWidget);
    });
  });

  group('Karte in den Einstellungen', () {
    Future<AppServices> open(WidgetTester tester, List<int>? bytes) async {
      final services = inMemoryServices(
        now: () => _now,
        filePicker: FakeFilePicker(
          bytes == null
              ? null
              : FileValue('alt.gcw', Uint8List.fromList(bytes)),
        ),
      );
      await pumpApp(tester, services: services);
      await visit(tester, '/settings');
      final card = find.byKey(const ValueKey('settings.import'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      final sure = find.byKey(const ValueKey('dialog.confirm'));
      if (sure.evaluate().isNotEmpty) {
        await tester.tap(sure);
        await settleDataChange(tester);
      }
      return services;
    }

    testWidgets('lädt eine Sicherung und wendet sie sofort an', (tester) async {
      final services = await open(tester, utf8.encode(jsonEncode(_old())));
      expect(await _favorites(services), hasLength(3));
      // Sprache der Sicherung.
      expect(
        find.textContaining('Favoriten 3, Formelgruppen 1'),
        findsOneWidget,
      );
      expect(find.text('Einstellungen'), findsWidgets);
    });

    testWidgets('lehnt eine fremde Datei ab', (tester) async {
      final services = await open(tester, utf8.encode('{}'));
      expect(await _favorites(services), isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('Abbrechen ändert nichts', (tester) async {
      await open(tester, null);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
