/// Tasten mit ihren Namen und Frequenzen, gleichstufig gestimmt mit
/// a′ = 440 Hz (ARC-027).
library;

import 'dart:math' as math;

import 'notes.dart';

/// Eine Taste. [position] zählt wie beim üblichen Klavier mit 88 Tasten von 1
/// (Subkontra-A) an; tiefere Tasten haben 0 und negative Zahlen.
final class PianoKey {
  final int position;
  const PianoKey(this.position);

  int get _tone => (position + 8) % 12;

  /// 0 für die Subkontra- bis 8 für die fünfgestrichene Oktave.
  int get octave => ((position + 8) / 12).floor();

  bool get isWhite => const {0, 2, 4, 5, 7, 9, 11}.contains(_tone);

  double get frequency => 440 * math.pow(2, (position - 49) / 12).toDouble();

  /// Die zusätzlichen Tasten sind nach den 88 gezählt: 89 bis 97 links, 98 bis
  /// 108 rechts. Dahinter steht dann die [position].
  String get number => switch (position) {
    < 1 => '${position + 97} ($position)',
    > 88 => '${position + 9} ($position)',
    _ => '$position',
  };

  /// Nummer für MIDI, wenn der Ton [middleC] (C3, C4 oder C5) die 60 hat;
  /// `null` außerhalb von 0 bis 127.
  int? midi(int middleC) {
    final value = position + 20 + (4 - middleC) * 12;
    return value >= 0 && value <= 127 ? value : null;
  }

  String get scientific => _named(scientificNotes, (note) => '$note$octave');
  String get italian => _named(italianNotes, (note) => '$note${octave - 1}');
  String get german => _named(
    germanNotes,
    (note) => switch (octave) {
      < 2 => '$note${2 - octave}',
      2 => note,
      3 => note.toLowerCase(),
      _ => '${note.toLowerCase()}${octave - 3}',
    },
  );
  String get helmholtz => _named(
    scientificNotes,
    (note) => octave < 3
        ? note + '͵' * (2 - octave)
        : note[0].toLowerCase() + note.substring(1) + '′' * (octave - 3),
  );

  /// Englischer Beiname mancher C.
  String? get nickname => const {
    0: 'Double Pedal C',
    1: 'Pedal C',
    2: 'Deep C',
    4: 'Middle C',
    5: 'Tenor C',
    6: 'Soprano C (High C)',
    7: 'Double High C',
    8: 'Eighth octave',
  }[_tone == 0 ? octave : null];

  String _named(List<String> notes, String Function(String note) name) =>
      notes[_tone].split('/').map(name).join('/');
}

/// Die 108 Tasten eines großen Klaviers von der tiefsten zur höchsten.
final pianoKeys = [for (var i = -8; i <= 99; i++) PianoKey(i)];

/// Die Töne mit den MIDI-Nummern 0 bis 127 (Zählung mit C4 = 60).
final midiKeys = [for (var i = 0; i <= 127; i++) PianoKey(i - 20)];
