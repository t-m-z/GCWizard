/// Regulären Ausdruck auf einen Text anwenden: geprüfte Eingabe.
library;

typedef RegexModel = ({
  String input,
  String pattern,
  bool multiLine,
  bool caseSensitive,
  bool unicode,
  bool dotAll,
});
