/// Binärcode zu Bild: geprüfte Eingabe.
library;

/// [layout] ist `lines`, `square`, `rows` oder `columns`; [count] ist die Zahl
/// der Zeilen oder Spalten bei den letzten beiden.
typedef BinaryToImageModel = ({
  String input,
  String layout,
  int count,
  bool invert,
});
