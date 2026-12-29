/// Passwörter erzeugen: geprüfte Eingabe.
library;

typedef RandomizerPasswordModel = ({
  int count,
  int length,
  bool capitals,
  bool small,
  bool digits,
  bool space,
  String special,
  String seed,
});
