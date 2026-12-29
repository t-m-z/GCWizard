/// Lochstreifen der Fernschreiber: geprüfte Eingabe.
library;

/// [input] ist Text oder Lochstreifen, je nach Richtung.
typedef PunchtapeModel = ({
  String code,
  String input,
  bool mirrored,
  bool decimal,
  bool figures,
});
