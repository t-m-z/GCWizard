/// Mitglieder der Familie „Zahlenfolgen“ als **reine Daten** (ID, Textschlüssel).
///
/// `definition.dart` liest nur diese Datei und bleibt damit logikfrei
/// (TOOL-002, ADR-0026). Die Rechenfunktionen stehen in `members.dart`; ein Test
/// hält beide Seiten gleich (EXT-037). Eine neue Folge beginnt hier mit einer
/// Zeile.
library;

import '../../../src/fields.dart';

const List<Choice> numberSequenceMembers = [
  Choice('natural_numbers', 'member.natural_numbers'),
  Choice('fibonacci', 'member.fibonacci'),
  Choice('primes', 'member.primes'),
];
