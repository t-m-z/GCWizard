/// Hebräische und milesische Zahlen: geprüfte Eingabe.
library;

typedef AlphabetNumberSystemsModel = ({
  String member,

  /// Nur beim Verschlüsseln.
  int? number,

  /// Nur beim Entschlüsseln.
  String? letters,
});
