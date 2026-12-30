// Töne abspielen: ein Ton zur Zeit, Knöpfe, Schieber, Ende, Fehler.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/sounds.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/fake_sound.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String name) => find.byKey(ValueKey('sound.$name'));

void main() {
  FileValue sound(int length) =>
      FileValue('ton.wav', Uint8List(length), mime: 'audio/wav');

  group('Sounds', () {
    test('ein zweiter Ton löst den ersten ab', () async {
      final port = FakeSound();
      final sounds = Sounds(port);
      await sounds.play('a', sound(1));
      port.lengths.add(const Duration(seconds: 2));
      expect(sounds.phaseOf('a'), SoundPhase.playing);
      await sounds.play('b', sound(2));
      expect(sounds.phaseOf('a'), SoundPhase.stopped);
      expect(sounds.phaseOf('b'), SoundPhase.playing);
      expect(sounds.lengthOf('b'), isNull);
      // Wer nicht dran ist, hält den anderen nicht an.
      await sounds.stop('a');
      await sounds.pause('a');
      expect(port.calls, ['play 1 audio/wav', 'play 2 audio/wav']);
    });

    test('Stopp während des Ladens gilt', () async {
      final port = FakeSound()..loading = Completer();
      final sounds = Sounds(port);
      final started = sounds.play('a', sound(1));
      expect(sounds.phaseOf('a'), SoundPhase.loading);
      await sounds.stop('a');
      port.loading!.complete();
      await started;
      expect(sounds.phaseOf('a'), SoundPhase.stopped);
      expect(port.calls.last, 'stop');
      expect(port.calls.where((call) => call == 'stop'), hasLength(2));
    });

    test('MIDI und andere Dateien sind nicht abspielbar', () {
      FileValue of(String? mime) => FileValue('x', Uint8List(1), mime: mime);
      expect(isPlayable(of('audio/mpeg')), isTrue);
      expect(isPlayable(of('audio/midi')), isFalse);
      expect(isPlayable(of('image/png')), isFalse);
      expect(isPlayable(of(null)), isFalse);
    });
  });

  group('Tonspieler', () {
    late FakeSound port;

    Future<void> open(WidgetTester tester) async {
      port = FakeSound();
      await pumpTool(
        tester,
        'waveform',
        services: inMemoryServices(
          filePicker: FakeFilePicker(sound(50)),
          sound: port,
        ),
      );
      expect(_key('play'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('field:file.pick')));
      await tester.pumpAndSettle();
      expect(port.calls, isEmpty, reason: 'beginnt nicht von selbst');
    }

    Future<void> tap(WidgetTester tester, String name) async {
      await tester.tap(_key(name));
      await tester.pumpAndSettle();
    }

    testWidgets('abspielen, anhalten, weiter, springen, Ende', (tester) async {
      await open(tester);
      expect(find.text('0:00 / –:––'), findsOneWidget);
      await tap(tester, 'play');
      port.lengths.add(const Duration(seconds: 80));
      port.positions.add(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('0:03 / 1:20'), findsOneWidget);

      await tap(tester, 'play');
      expect(find.byTooltip('Play'), findsOneWidget);
      await tap(tester, 'play');
      expect(find.byTooltip('Pause'), findsOneWidget);

      await tester.tap(_key('position'));
      await tester.pumpAndSettle();
      expect(find.text('0:40 / 1:20'), findsOneWidget);
      expect(port.calls, [
        'play 50 audio/wav',
        'pause',
        'resume',
        startsWith('seek 40'),
      ]);

      port.ends.add(null);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(tester.widget<IconButton>(_key('stop')).onPressed, isNull);
    });

    testWidgets('Fehler melden, neuer Versuch möglich', (tester) async {
      await open(tester);
      port.broken = true;
      await tap(tester, 'play');
      expect(find.textContaining('cannot play'), findsOneWidget);
      port.broken = false;
      await tap(tester, 'play');
      expect(find.textContaining('cannot play'), findsNothing);
      expect(find.byTooltip('Pause'), findsOneWidget);
    });

    testWidgets('verschwindet der Spieler, verstummt er', (tester) async {
      await open(tester);
      await tap(tester, 'play');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(port.calls.last, 'stop');
    });
  });

  testWidgets('Töne eines Skripts lassen sich anhören', (tester) async {
    final port = FakeSound();
    await pumpTool(
      tester,
      'gcwizard_script',
      services: inMemoryServices(sound: port),
    );
    await enter(tester, 'script', 'PRINT 1');
    await run(tester);
    expect(_key('play'), findsNothing);
    await enter(tester, 'script', 'BEEP');
    await run(tester);
    await tester.ensureVisible(_key('play'));
    await tester.tap(_key('play'));
    await tester.pumpAndSettle();
    expect(port.calls.single, startsWith('play '));
  });

  testWidgets('DTMF und eine MIDI-Note lassen sich anhören', (tester) async {
    for (final (id, values) in [
      ('dtmf', {'input': '12', 'mode': 'encode'}),
      ('midi', {'search': '60'}),
    ]) {
      final port = FakeSound();
      await pumpTool(
        tester,
        id,
        values: values,
        services: inMemoryServices(sound: port),
      );
      await tester.ensureVisible(_key('play'));
      await tester.tap(_key('play'));
      await tester.pumpAndSettle();
      expect(port.calls.single, endsWith('audio/wav'), reason: id);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
