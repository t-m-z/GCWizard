/// Zinsen und Zinseszinsen: geprüfte Eingabe.
library;

typedef CompoundInterestModel = ({
  String calculate,
  double initial,
  double finalSum,
  double rate,
  double years,
  int? periods,
});
