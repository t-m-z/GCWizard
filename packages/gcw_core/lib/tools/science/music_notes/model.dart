/// Noten: geprüfte Eingabe.
library;

import 'logic/notes.dart';

typedef MusicNotesModel = ({
  Clef clef,

  /// Ein bloßes `B` meint den Ton zwischen A und H.
  bool german,

  /// Namen oder Noten, je nach Richtung.
  String input,
});
