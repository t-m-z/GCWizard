// UI-Tests zur Lauf-Fläche `GcwRunArea` (RUN-025, RUN-026, RUN-032, TEST-032).
//
// Gebaut mit dem `FakeRunController`: Der Test bestimmt den Zustand, die
// Oberfläche zeigt ihn. Keine Isolates, keine echte Zeit. Die Zeitlogik
// (500 ms, Abbruch, neuester Lauf) prüft der Kern mit `fake_async`.
//
// Tool: ROT-13 (Feld `input`). Die Sitzung kommt von außen (`session:`), so
// wie sie im Betrieb dem Tab gehört (RUN-016).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_run_controller.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

const _tool = 'rotation_rot13';
final _progress = find.byKey(const ValueKey('run.progress'));
final _cancel = find.byKey(const ValueKey('cancel'));
final _runButton = find.byKey(const ValueKey('run'));
final _stale = find.byKey(const ValueKey('run.stale'));
final _switched = find.byKey(const ValueKey('run.switched'));

/// Zustand setzen und einen Frame abwarten (der Strom ist asynchron).
Future<void> _show(WidgetTester tester, void Function() change) async {
  change();
  await tester.pump(); // Strom-Ereignis zustellen (Microtask)
  await tester.pump(); // …und neu bauen
}

double? _barValue(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .value;

void main() {
  group('Fortschritt (RUN-026)', () {
    testWidgets('unter 500 ms: kein Balken, kein Abbrechen', (tester) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(
        tester,
        () => fake.start((_) => const RunDone(TextOutput('x'))),
      );
      expect(_progress, findsNothing);
      expect(_cancel, findsNothing);
    });

    testWidgets('bestimmt: Balken mit Wert, Zähler und Prozent', (
      tester,
    ) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.emit(const RunProgress(3, total: 10));
        fake.becomeVisible();
      });
      expect(_progress, findsOneWidget);
      expect(_barValue(tester), closeTo(0.3, 1e-9));
      expect(find.text('3 / 10 · 30 %'), findsOneWidget);
      expect(_cancel, findsOneWidget);
    });

    testWidgets('unbestimmt (total null): Balken ohne Wert', (tester) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.emit(const RunProgress(7));
        fake.becomeVisible();
      });
      expect(_barValue(tester), isNull);
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('„Abbrechen“ ruft cancel und blendet die Karte aus', (
      tester,
    ) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.becomeVisible();
      });
      await tester.tap(_cancel);
      await tester.pump();
      expect(fake.cancelCount, 1);
      expect(_progress, findsNothing);
    });

    testWidgets('Ergebnis ersetzt den Balken', (tester) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.becomeVisible();
      });
      await _show(tester, () => fake.emit(const RunDone(TextOutput('FERTIG'))));
      expect(_progress, findsNothing);
      expect(find.text('FERTIG'), findsWidgets);
    });
  });

  group('Teilergebnis (RUN-032)', () {
    testWidgets('erst ab sichtbar, Ende ersetzt es', (tester) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.emit(const RunPartial(TextOutput('TEIL')));
      });
      expect(find.text('TEIL'), findsNothing); // <500 ms: noch unsichtbar
      await _show(tester, fake.becomeVisible);
      expect(find.text('TEIL'), findsWidgets);
      await _show(tester, () => fake.emit(const RunDone(TextOutput('ENDE'))));
      expect(find.text('TEIL'), findsNothing);
      expect(find.text('ENDE'), findsWidgets);
    });

    testWidgets('Abbruch durch den Nutzer verwirft es', (tester) async {
      final fake = FakeRunController();
      await pumpTool(tester, _tool, session: fakeSession(fake));
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.emit(const RunPartial(TextOutput('TEIL')));
        fake.becomeVisible();
      });
      await tester.tap(_cancel);
      await tester.pump();
      expect(find.text('TEIL'), findsNothing);
    });
  });

  group('Betriebsart (RUN-021, RUN-022)', () {
    testWidgets('auto: kein Run-Button', (tester) async {
      await pumpTool(tester, _tool, session: fakeSession(FakeRunController()));
      expect(_runButton, findsNothing);
    });

    testWidgets('manual: Run-Button von Anfang an, Tippen startet', (
      tester,
    ) async {
      final fake = FakeRunController();
      await pumpTool(
        tester,
        _tool,
        session: fakeSession(fake, mode: RunMode.manual),
      );
      expect(_runButton, findsOneWidget);
      expect(fake.startCount, 0); // manual rechnet nie von selbst
      await enter(tester, 'input', 'abc');
      await tester.pump(const Duration(milliseconds: 400));
      expect(fake.startCount, 0);
      await tester.tap(_runButton);
      await tester.pump();
      expect(fake.startCount, 1);
    });

    testWidgets('manual: Eingabe nach dem Ergebnis → „veraltet“', (
      tester,
    ) async {
      final fake = FakeRunController();
      await pumpTool(
        tester,
        _tool,
        values: {'input': 'abc'},
        session: fakeSession(fake, mode: RunMode.manual),
      );
      await _show(tester, () => fake.emit(const RunDone(TextOutput('ALT'))));
      expect(_stale, findsNothing);
      await enter(tester, 'input', 'neu');
      await tester.pump(const Duration(milliseconds: 300));
      expect(_stale, findsOneWidget);
      expect(find.text('ALT'), findsWidgets); // abgedimmt, aber da
      await tester.tap(_runButton);
      await tester.pump();
      expect(_stale, findsNothing);
    });
  });

  group('Auto → Manuell (RUN-024)', () {
    testWidgets('zwei langsame Läufe: Hinweis + Run-Button, nie zurück', (
      tester,
    ) async {
      final fake = FakeRunController();
      fake.fakeDurations.addAll(const [
        Duration(milliseconds: 600),
        Duration(milliseconds: 600),
      ]);
      final session = fakeSession(fake);
      await pumpTool(tester, _tool, session: session);
      expect(_switched, findsNothing);
      expect(_runButton, findsNothing);

      await enter(tester, 'input', 'abc');
      await tester.pump(const Duration(milliseconds: 300)); // Entprellung
      expect(fake.startCount, 1);
      await _show(tester, fake.becomeVisible); // langsam → Wechsel
      expect(session.mode, RunMode.manual);
      expect(_switched, findsOneWidget);
      expect(_runButton, findsOneWidget);

      // Schnelle Läufe schalten **nicht** zurück auf live.
      fake.fakeDurations.addAll(const [
        Duration(milliseconds: 5),
        Duration(milliseconds: 5),
        Duration(milliseconds: 5),
      ]);
      await _show(tester, () => fake.emit(const RunDone(TextOutput('OK'))));
      expect(session.mode, RunMode.manual);
      expect(_switched, findsOneWidget);
      expect(_runButton, findsOneWidget);
    });
  });

  group('Der Tab besitzt die Sitzung (RUN-016, RUN-017)', () {
    testWidgets('Seite verschwindet (Tab-Wechsel): Lauf läuft weiter', (
      tester,
    ) async {
      final fake = FakeRunController();
      final session = fakeSession(fake);
      await pumpTool(tester, _tool, session: session);
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.becomeVisible();
      });
      await tester.pumpWidget(const SizedBox()); // Seite wird zerstört
      expect(fake.cancelCount, 0);
      expect(fake.disposed, isFalse);
      expect(fake.state.phase, RunPhase.runningVisible);
    });

    testWidgets('Tab schließen: Sitzung endet, Lauf wird abgebrochen', (
      tester,
    ) async {
      final services = inMemoryServices();
      final fake = FakeRunController();
      final tabs = TabsController(
        services,
        sessionFactory: (_) => fakeSession(fake),
      );
      final entry = await services.loadTool(_tool);
      tabs.duplicate(entry, {'input': 'abc'});
      final tab = tabs.tabs.single;
      final session = tabs.sessionFor(tab.top);
      expect(tabs.sessionFor(tab.top), same(session)); // je Frame eine
      session.runNow();
      expect(fake.state.isRunning, isTrue);

      tabs.selectId(tab.id); // Wechsel/Auswahl bricht nicht ab
      tabs.leaveTool();
      expect(fake.cancelCount, 0);

      tabs.closeTab(tab.id);
      expect(fake.disposed, isTrue);
      expect(fake.cancelCount, 1);
      tabs.dispose();
    });
  });

  group('Barrierefreiheit (U1)', () {
    testWidgets('Textskala 3.0 bei 360 dp ohne Überlauf', (tester) async {
      final fake = FakeRunController();
      final session = fakeSession(fake, mode: RunMode.manual)
        ..switchedToManual = true;
      await pumpTool(
        tester,
        _tool,
        session: session,
        size: const Size(360, 1400),
        textScale: 3.0,
      );
      await _show(tester, () {
        fake.start((_) => const RunDone(TextOutput('x')));
        fake.emit(const RunProgress(1234, total: 5678));
        fake.becomeVisible();
      });
      expect(_progress, findsOneWidget);
      expect(_cancel, findsOneWidget);
      expect(_switched, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
