/// Blutalkohol: geprüfte Eingabe.
library;

import '../../../domain/alcohol/alcohol.dart';

typedef BloodAlcoholContentModel = ({
  double volume,
  String volumeUnit,
  double abv,
  Drinker drinker,
  double weight,
  String weightUnit,
  double height,
  String heightUnit,
  int age,
});
