// Tests für Navigationsstapel, Record v2 und Vorschau (NAV-024–031, STATE-043).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/test_services.dart';

Future<(TabsController, String)> _tabWithAlphabet(
  AppServices services, {
  String input = 'HAL',
}) async {
  final controller = TabsController(services);
  controller.duplicate(await services.loadTool('alphabet_values'), {
    'input': input,
  });
  return (controller, controller.tabs.single.id);
}

void main() {
  test('push nur für deklarierte Ziele (TOOL-051)', () async {
    final services = inMemoryServices();
    final (controller, id) = await _tabWithAlphabet(services);
    expect(
      await controller.push(id, const OpenToolAction('quadratic_equation', {})),
      isFalse,
    );
    expect(
      await controller.push(id, const OpenToolAction('gibt_es_nicht')),
      isFalse,
    );
    expect(controller.tabs.single.depth, 1);
    expect(
      await controller.push(
        id,
        const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
      ),
      isTrue,
    );
    final tab = controller.tabs.single;
    expect(tab.depth, 2);
    expect(tab.entry.id, 'rotation_rot13'); // oberster Frame zeigt
    expect(tab.values['input'], 'HAL');
  });

  test(
    'pop stellt den Eltern-Frame wieder her; bei einem Frame false',
    () async {
      final services = inMemoryServices();
      final (controller, id) = await _tabWithAlphabet(services, input: 'ABC');
      expect(controller.pop(id), isFalse);
      await controller.push(
        id,
        const OpenToolAction('rotation_rot13', {'input': 'X'}),
      );
      controller.snapshotTab(id, {'input': 'Y'});
      expect(controller.pop(id), isTrue);
      final tab = controller.tabs.single;
      expect(tab.entry.id, 'alphabet_values');
      expect(tab.values['input'], 'ABC'); // Eltern-Werte unverändert
      expect(controller.pop(id), isFalse);
    },
  );

  test('Neustart stellt den Stapel wieder her, Record ist v2', () async {
    final services = inMemoryServices();
    final (controller, id) = await _tabWithAlphabet(services);
    await controller.push(
      id,
      const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
    );
    final raw =
        jsonDecode((await services.storage.readString('v1/tabs/$id'))!) as Map;
    expect(raw['v'], 2);
    expect((raw['data']['frames'] as List).length, 2);

    final restored = TabsController(services);
    await restored.load();
    final tab = restored.tabs.single;
    expect(
      [for (final f in tab.frames) f.entry.id],
      ['alphabet_values', 'rotation_rot13'],
    );
    expect(tab.top.values['input'], 'HAL');
  });

  test(
    'v1-Record wird als Stapel mit einem Frame gelesen, Schreiben nur v2',
    () async {
      final services = inMemoryServices();
      await services.storage.writeStringList('v1/tabs/index', ['alt']);
      await services.storage.writeString(
        'v1/tabs/alt',
        jsonEncode({
          'v': 1,
          'data': {
            'toolId': 'rotation_rot13',
            'values': {'input': 'Q'},
          },
        }),
      );
      final controller = TabsController(services);
      await controller.load();
      expect(controller.tabs.single.depth, 1);
      expect(controller.tabs.single.values['input'], 'Q');
      controller.snapshotTab('alt', {'input': 'R'});
      final raw = jsonDecode(
        (await services.storage.readString('v1/tabs/alt'))!,
      ) as Map;
      expect(raw['v'], 2);
      expect(raw['data']['frames'][0]['values']['input'], 'R');
    },
  );

  test(
    'unbekannte Version und kaputte Frames werden übersprungen (STATE-011)',
    () async {
      final services = inMemoryServices();
      await services.storage.writeStringList('v1/tabs/index', ['a', 'b', 'c']);
      await services.storage.writeString(
        'v1/tabs/a',
        jsonEncode({'v': 9, 'data': {}}),
      );
      await services.storage.writeString(
        'v1/tabs/b',
        jsonEncode({
          'v': 2,
          'data': {'frames': <Object?>[]},
        }),
      );
      await services.storage.writeString(
        'v1/tabs/c',
        jsonEncode({
          'v': 2,
          'data': {
            'frames': [
              {'toolId': 'gibt_es_nicht', 'values': {}},
            ],
          },
        }),
      );
      final controller = TabsController(services);
      await controller.load();
      expect(controller.tabs, isEmpty);
    },
  );

  test('„In neuem Tab öffnen“ kopiert nur das Kind (NAV-026)', () async {
    final services = inMemoryServices();
    final (controller, id) = await _tabWithAlphabet(services);
    await controller.push(
      id,
      const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
    );
    controller.duplicateTop(id);
    expect(controller.tabs.length, 2);
    expect(controller.tabs[0].depth, 2); // Original unverändert
    expect(controller.tabs[1].depth, 1);
    expect(controller.tabs[1].entry.id, 'rotation_rot13');
  });

  test('spätes Snapshot eines entfernten Frames ändert nichts', () async {
    final services = inMemoryServices();
    final (controller, id) = await _tabWithAlphabet(services, input: 'ABC');
    await controller.push(
      id,
      const OpenToolAction('rotation_rot13', {'input': 'X'}),
    );
    final childFrame = controller.tabs.single.top.frameId;
    controller.pop(id);
    controller.snapshotTab(id, {'input': 'SPÄT'}, frameId: childFrame);
    expect(controller.tabs.single.values['input'], 'ABC');
  });

  test(
    'Vorschau: Standard aus Snapshot, resultPreview wird mitgespeichert',
    () async {
      final services = inMemoryServices();
      final (controller, id) = await _tabWithAlphabet(services, input: 'HAL');
      var preview = controller.previewOf(
        controller.tabs.single,
        title: 'Titel',
      );
      expect(preview.title, 'Titel');
      expect(preview.subtitle, 'HAL');
      expect(preview.lines, isEmpty); // nie gelaufen, kein Lauf gestartet
      controller.snapshotTab(id, {
        'input': 'HAL',
      }, resultPreview: '8 1 12 = 21');

      final restored = TabsController(services);
      await restored.load();
      preview = restored.previewOf(restored.tabs.single, title: 'Titel');
      expect(preview.lines, ['8 1 12 = 21']);
    },
  );

  test('Link trägt nur das oberste Tool (NAV-027)', () async {
    final services = inMemoryServices();
    final (controller, id) = await _tabWithAlphabet(services);
    await controller.push(
      id,
      const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
    );
    final tab = controller.tabs.single;
    expect(tab.entry.id, 'rotation_rot13');
    expect(tab.values, {'input': 'HAL'});
  });
}
