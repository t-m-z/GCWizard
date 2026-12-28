/// ROT-13: Eingabe als unveränderliche Klasse. Bewusst **ohne** Modus – die
/// Richtung wählt der Kern (T5), das Modell kennt sie nie.
library;

final class Rot13Model {
  final String input;
  const Rot13Model(this.input);
}
