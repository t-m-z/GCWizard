/// Namen der 128 MIDI-Noten in fünf Schreibweisen, in beide Richtungen.
library;

import 'dart:math';

import '../../../../domain/music/piano_keys.dart';

enum NoteNaming { frequency, helmholtz, scientific, german, italian }

String noteName(int note, NoteNaming naming) {
  final key = midiKeys[note];
  return switch (naming) {
    NoteNaming.frequency => _frequency(key.frequency),
    NoteNaming.helmholtz => key.helmholtz,
    NoteNaming.scientific => key.scientific,
    NoteNaming.german => key.german,
    NoteNaming.italian => key.italian,
  };
}

/// Sieben Ziffern, aber höchstens fünf Nachkommastellen.
String _frequency(double value) =>
    value < 10 ? value.toStringAsFixed(5) : value.toStringAsPrecision(7);

/// Die Nummer der Note, `null`, wenn es sie nicht gibt.
int? noteNumber(String name, NoteNaming naming) {
  if (naming == NoteNaming.frequency) {
    final value = double.tryParse(name.replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    // Die nächste Taste, damit auch gerundete Frequenzen gehen.
    final note = (69 + 12 * log(value / 440) / ln2).round();
    return note >= 0 && note < 128 ? note : null;
  }
  return _numbers[naming]![_plain(name, naming)];
}

final _numbers = {
  for (final naming in NoteNaming.values)
    if (naming != NoteNaming.frequency)
      naming: {
        for (var note = 0; note < 128; note++)
          for (final name in {
            noteName(note, naming),
            ...noteName(note, naming).split('/'),
          })
            _plain(name, naming): note,
      },
};

/// Einheitliche Schreibweise zum Vergleichen: `F#4` statt `F♯4`.
String _plain(String name, NoteNaming naming) {
  final text = name
      .replaceAll('♯', '#')
      .replaceAll('♭', 'b')
      .replaceAll(RegExp("['’´`]"), '′')
      .replaceAll(',', '͵');
  return switch (naming) {
    // Hier unterscheidet groß und klein keine Oktave.
    NoteNaming.scientific => text.toLowerCase(),
    // Auch `Do3#` mit dem Vorzeichen hinter der Oktave.
    NoteNaming.italian => text.toLowerCase().replaceAllMapped(
      RegExp(r'(-?\d+)([#b])'),
      (match) => '${match[2]}${match[1]}',
    ),
    // Auch `c′′` statt `c2`.
    NoteNaming.german => text.replaceAllMapped(
      RegExp('′+'),
      (match) => '${match[0]!.length}',
    ),
    _ => text,
  };
}
