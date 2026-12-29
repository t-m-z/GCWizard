/// Buchchiffre: Text als Stellen in einem Buch: geprüfte Eingabe.
library;

typedef BookCipherModel = ({
  String input,
  String book,
  List<String> parts,
  bool firstLetter,
  int? seed,
  Set<String> counted,
  String ignore,
});
