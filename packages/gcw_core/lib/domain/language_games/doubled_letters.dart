/// Spielsprachen, die Buchstaben verdoppeln und dazwischen Silben setzen:
/// Hühnersprache (`a` → `ahadefa`), Löffelsprache (`a` → `alewa`) und
/// Räubersprache (`b` → `bob`).
library;

import '../substitution/substitution.dart';

/// Vokale der Hühner- und Löffelsprache, auch aus zwei Buchstaben.
const vowelSounds = [
  'a', 'e', 'i', 'o', 'u', 'ä', 'ö', 'ü', //
  'au', 'ei', 'ie', 'eu', 'äu',
];

/// Ersetzt in [text] jeden Laut aus [sounds] durch das Ergebnis von [double].
/// Das Ergebnis ist kleingeschrieben.
String doubleSounds(
  String text,
  List<String> sounds,
  String Function(String sound) double,
) => substitution(text.toLowerCase(), {
  for (final sound in sounds) sound: double(sound),
});

/// Kehrt [doubleSounds] um.
String undoubleSounds(
  String text,
  List<String> sounds,
  String Function(String sound) double,
) => text.toLowerCase().replaceAllMapped(
  RegExp(sounds.map(double).join('|')),
  (match) => sounds.firstWhere((sound) => double(sound) == match[0]),
);
