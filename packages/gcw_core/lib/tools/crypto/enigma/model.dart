/// Enigma: Verschlüsselungsmaschine mit Walzen: geprüfte Eingabe.
library;

typedef EnigmaModel = ({
  String input,
  List<String> rotors,
  String rings,
  String positions,
  String reflector,
  String reflectorPosition,
  String entry,
  String plugboard,
});
