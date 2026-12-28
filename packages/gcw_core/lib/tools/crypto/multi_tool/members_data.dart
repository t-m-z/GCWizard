/// Decoder des Multitools als **reine Daten** (ID und Textschlüssel).
///
/// Warum eine eigene Datei? `definition.dart` landet im Startbundle und darf
/// keine Logik importieren (TOOL-002, ADR-0026). Die Rechenfunktionen stehen
/// in `members.dart` und werden erst mit dem Tool-Modul geladen. Ein Test hält
/// beide Seiten deckungsgleich (EXT-037): Fehlt eine Seite, ist er rot.
library;

import '../../../src/fields.dart';

/// Ein neuer Decoder beginnt **hier** mit einer Zeile und bekommt dann seine
/// Funktion in `members.dart` (T4: „Multitool-Eintrag per Einzeiler“).
const List<Choice> multiToolMembers = [
  Choice('rot13', 'member.mt_rot13'),
  Choice('atbash', 'member.mt_atbash'),
];
