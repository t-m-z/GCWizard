// Tests für den Tab-Zustand getrennt vom Widget (N9/ADR-0038).
//
// Warum eigene Datei? Persistenz, Vorschau und aktiver Tab sind jetzt reine
// Logik in `TabsController`; so sind sie ohne Widget-Baum prüfbar.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tabs_controller.dart';

import 'support/test_services.dart';

void main() {
  test('Öffnen erzeugt nur eine Vorschau, keine Kopie', () async {
    final services = inMemoryServices();
    final controller = TabsController(services);
    controller.open(await services.loadTool('rotation_rot13'));

    expect(controller.preview, isNotNull);
    expect(controller.tabs, isEmpty);
    expect(controller.index, 0);
  });

  test(
    'closeTab: angezeigter Tab bleibt angezeigt, Index rückt nach',
    () async {
      final services = inMemoryServices();
      final controller = TabsController(services);
      final entry = await services.loadTool('rotation_rot13');
      controller
        ..duplicate(entry, {'input': 'A'})
        ..duplicate(entry, {'input': 'B'})
        ..select(2); // B anzeigen
      controller.closeTab(controller.tabs.first.id); // A schließen
      expect(controller.count, 1);
      expect(controller.index, 1);
      expect(controller.tabs.single.values['input'], 'B');
    },
  );

  test('alte ID öffnet das heutige Tool mit den Werten des Alias', () async {
    final controller = TabsController(inMemoryServices());
    await controller.openById(
      'fibonacci_numbersequence_nth',
      initial: {'position': '7'},
    );
    expect(controller.preview!.entry.id, 'numbersequence_nth');
    expect(controller.preview!.values, {
      'member': 'fibonacci',
      'position': '7',
    });
  });

  test('sehr langes Ergebnis: der Tab merkt sich nur den Anfang', () async {
    final controller = TabsController(inMemoryServices());
    await controller.openById('quadratic_equation');
    final tab = controller.preview!;
    controller.setResultPreview(tab.id, '7' * 100000);
    expect(tab.resultPreview, '7' * 500);
  });

  test('gespeicherter Tab mit alter ID bleibt erhalten', () async {
    final services = inMemoryServices();
    await services.storage.writeStringList('v1/tabs/index', ['t1', 't2']);
    for (final (id, tool) in [('t1', 'base_base64'), ('t2', 'gibt_es_nicht')]) {
      await services.storage.writeString(
        'v1/tabs/$id',
        jsonEncode({
          'v': 1,
          'data': {
            'toolId': tool,
            'values': {'input': 'A'},
          },
        }),
      );
    }
    final controller = TabsController(services);
    await controller.load();
    expect(controller.tabs.single.entry.id, 'base64');
    expect(controller.tabs.single.values['input'], 'A');
  });

  test('Kopie legt einen Tab an und hält die Werte', () async {
    final services = inMemoryServices();
    final controller = TabsController(services);
    final entry = await services.loadTool('rotation_rot13');

    controller.duplicate(entry, {'input': 'Hallo'});

    expect(controller.tabs, hasLength(1));
    expect(controller.tabs.single.entry.id, 'rotation_rot13');
    expect(controller.tabs.single.values['input'], 'Hallo');
    expect(controller.index, 1);
  });

  test('Snapshot schreibt nur den geänderten Tab', () async {
    final services = inMemoryServices();
    final controller = TabsController(services);
    final entry = await services.loadTool('rotation_rot13');
    controller.duplicate(entry, {'input': 'A'});

    controller.snapshotTab(controller.tabs.single.id, {'input': 'B'});

    expect(controller.tabs.single.values['input'], 'B');
    final raw = await services.storage.readString(
      'v1/tabs/${controller.tabs.single.id}',
    );
    expect(raw, isNotNull);
    expect(
      (jsonDecode(raw!) as Map)['data']['frames'][0]['values']['input'],
      'B',
    );
  });

  test('Schließen entfernt Tab und Datensatz', () async {
    final services = inMemoryServices();
    final controller = TabsController(services);
    final entry = await services.loadTool('rotation_rot13');
    controller.duplicate(entry, {'input': 'A'});

    controller.closeCurrent();

    expect(controller.tabs, isEmpty);
    expect(controller.index, 0);
    expect(await services.storage.readStringList('v1/tabs/index'), isEmpty);
  });

  test('Neustart: Tabs da, keiner angezeigt (ui:ST-113)', () async {
    final services = inMemoryServices();
    final first = TabsController(services);
    final entry = await services.loadTool('rotation_rot13');
    first.duplicate(entry, {'input': 'A'});
    first.duplicate(entry, {'input': 'B'});
    // Nur der erste Tab ist aktiv; der zweite bleibt erhalten.
    first.select(1);

    final restored = TabsController(services);
    await restored.load();

    expect(restored.tabs, hasLength(2));
    expect(restored.tabs[0].values['input'], 'A');
    expect(restored.tabs[1].values['input'], 'B');
    expect(restored.index, 0); // Startseite, kein Tab angezeigt
    expect(restored.preview, isNull);
  });

  test('Neustart verwirft die Vorschau (ui:ST-113)', () async {
    final services = inMemoryServices();
    final first = TabsController(services);
    first.open(await services.loadTool('rotation_rot13'));
    first.snapshotTab(first.preview!.id, {'input': 'Entwurf'});

    final restored = TabsController(services);
    await restored.load();

    expect(restored.tabs, isEmpty);
    expect(restored.preview, isNull);
  });

  test('Unbekanntes Tool in der Ablage wird übersprungen', () async {
    final services = inMemoryServices();
    await services.storage.writeStringList('v1/tabs/index', ['weg']);
    await services.storage.writeString(
      'v1/tabs/weg',
      jsonEncode({
        'v': 1,
        'data': {'toolId': 'gibt_es_nicht', 'values': <String, Object?>{}},
      }),
    );

    final controller = TabsController(services);
    await controller.load();

    expect(controller.tabs, isEmpty);
  });

  test(
    'Snapshot mit ID eines geschlossenen Tabs ändert keinen anderen Tab',
    () async {
      // Regression STATE-033: Der Rückruf des geschlossenen Tabs kam früher mit
      // einem Listenindex und überschrieb den nachgerückten Nachbarn.
      final services = inMemoryServices();
      final controller = TabsController(services);
      final entry = await services.loadTool('rotation_rot13');
      controller.duplicate(entry, {'input': 'AAA'});
      controller.duplicate(entry, {'input': 'BBB'});
      final closedId = controller.tabs.first.id;
      controller.select(1);
      controller.closeCurrent();
      controller.snapshotTab(closedId, {'input': 'AAA'});
      expect(controller.tabs.single.values['input'], 'BBB');
      final raw = await services.storage.readString(
        'v1/tabs/${controller.tabs.single.id}',
      );
      expect(
        (jsonDecode(raw!) as Map)['data']['frames'][0]['values']['input'],
        'BBB',
      );
    },
  );
}
