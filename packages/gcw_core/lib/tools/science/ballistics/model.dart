/// Schiefer Wurf: geprüfte Eingabe.
library;

typedef BallisticsModel = ({
  String given,
  String drag,
  double angle,
  double coefficient,
  Map<String, ({double value, String unit})> measures,
});
