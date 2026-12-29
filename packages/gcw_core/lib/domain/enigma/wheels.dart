/// Verdrahtung der Enigma-Walzen. Geprüft mit
/// https://cryptomuseum.com/crypto/enigma/wiring.htm (29.12.2026).
library;

/// Wie eine Walze weitergeschaltet wird.
enum EnigmaDrive {
  /// Klinken und Sperrräder: Die mittlere Walze macht den Doppelschritt.
  pawls,

  /// Zahnräder (Modell G): kein Doppelschritt, die Umkehrwalze dreht mit.
  gears,

  /// Griechische Walzen der M4 drehen sich nie.
  fixed,
}

final class EnigmaWheel {
  /// Ausgang der Kontakte A bis Z, von der Eintrittswalze aus gesehen.
  final String wiring;

  /// Buchstaben im Fenster, bei denen die nächste Walze mitgenommen wird.
  final String turnovers;
  final EnigmaDrive drive;

  const EnigmaWheel(
    this.wiring, [
    this.turnovers = '',
    this.drive = EnigmaDrive.pawls,
  ]);
}

const enigmaRotors = {
  'i': EnigmaWheel('EKMFLGDQVZNTOWYHXUSPAIBRCJ', 'Q'),
  'ii': EnigmaWheel('AJDKSIRUXBLHWTMCQGZNPYFVOE', 'E'),
  'iii': EnigmaWheel('BDFHJLCPRTXVZNYEIWGAKMUSQO', 'V'),
  'iv': EnigmaWheel('ESOVPZJAYQUIRHXLNFTGKDCMWB', 'J'),
  'v': EnigmaWheel('VZBRGITYUPSDNHLXAWMJQOFECK', 'Z'),
  'vi': EnigmaWheel('JPGVOUMFYQBENHZRDKASXLICTW', 'MZ'),
  'vii': EnigmaWheel('NZJHGRCXMYSWBOUFAIVLPEKQDT', 'MZ'),
  'viii': EnigmaWheel('FKQHTLXOCBJSPDZRAMEWNIUYGV', 'MZ'),
  'beta': EnigmaWheel('LEYJVCNIXWPBQMDRTAKZGFUHOS', '', EnigmaDrive.fixed),
  'gamma': EnigmaWheel('FSOKANUERHMBTIYCWLQPZXVGJD', '', EnigmaDrive.fixed),
  'k_i': EnigmaWheel('LPGSZMHAEOQKVXRFYBUTNICJDW', 'Y'),
  'k_ii': EnigmaWheel('SLVGBTFXJQOHEWIRZYAMKPCNDU', 'E'),
  'k_iii': EnigmaWheel('CJGDPSHKTURAWZXFMYNQOBVLIE', 'N'),
  'swiss_i': EnigmaWheel('PEZUOHXSCVFMTBGLRINQJWAYDK', 'Y'),
  'swiss_ii': EnigmaWheel('ZOUESYDKFWPCIQXHMVBLGNJRAT', 'E'),
  'swiss_iii': EnigmaWheel('EHRVXGAOBQUSIMZFLYNWKTPDJC', 'N'),
  'railway_i': EnigmaWheel('JGDQOXUSCAMIFRVTPNEWKBLZYH', 'N'),
  'railway_ii': EnigmaWheel('NTZPSFBOKMWRCJDIVLAEYUXHGQ', 'E'),
  'railway_iii': EnigmaWheel('JVIUBHTCDYAKEQZPOSGXNRMWFL', 'Y'),
  't_i': EnigmaWheel('KPTYUELOCVGRFQDANJMBSWHZXI', 'EKQWZ'),
  't_ii': EnigmaWheel('UPHZLWEQMTDJXCAKSOIGVBYFNR', 'FLRWZ'),
  't_iii': EnigmaWheel('QUDLYRFEKONVZAXWHMGPJBSICT', 'EKQWZ'),
  't_iv': EnigmaWheel('CIWTBKXNRESPFLYDAGVHQUOJZM', 'FLRWZ'),
  't_v': EnigmaWheel('UAXGISNJBVERDYLFZWTPCKOHMQ', 'CFKRY'),
  't_vi': EnigmaWheel('XFUZGALVHCNYSEWQTDMRBKPIOJ', 'EIMQX'),
  't_vii': EnigmaWheel('BJVFTXPLNAYOZIKWGDQERUCHSM', 'CFKRY'),
  't_viii': EnigmaWheel('YMTPNZHWKODAJXELUQVGCBISFR', 'EIMQX'),
  'g_i': EnigmaWheel(
    'DMTWSILRUYQNKFEJCAZBPGXOHV',
    'ABCEFGIKLOPQSUVWZ',
    EnigmaDrive.gears,
  ),
  'g_ii': EnigmaWheel(
    'HQZGPJTMOBLNCIFDYAWVEUSRKX',
    'ACDFGHKMNQSTVYZ',
    EnigmaDrive.gears,
  ),
  'g_iii': EnigmaWheel(
    'UQNTLSZFMREHDPXKIBVYGJCWOA',
    'AEFHKMNRUWX',
    EnigmaDrive.gears,
  ),
  'g260_i': EnigmaWheel(
    'RCSPBLKQAUMHWYTIFZVGOJNEXD',
    'ABCEFGIKLOPQSUVWZ',
    EnigmaDrive.gears,
  ),
  'g260_ii': EnigmaWheel(
    'WCMIBVPJXAROSGNDLZKEYHUFQT',
    'ACDFGHKMNQSTVYZ',
    EnigmaDrive.gears,
  ),
  'g260_iii': EnigmaWheel(
    'FVDHZELSQMAXOKYIWPGCBUJTNR',
    'AEFHKMNRUWX',
    EnigmaDrive.gears,
  ),
};

const enigmaReflectors = {
  'a': EnigmaWheel('EJMZALYXVBWFCRQUONTSPIKHGD'),
  'b': EnigmaWheel('YRUHQSLDPXNGOKMIEBFZCWVJAT'),
  'c': EnigmaWheel('FVPJIAOYEDRZXWGCTKUQSBNMHL'),
  'b_thin': EnigmaWheel('ENKQAUYWJICOPBLMDXZVFTHRGS'),
  'c_thin': EnigmaWheel('RDOBJNTKVEHMLFCWZAXGYIPSUQ'),
  'k': EnigmaWheel('IMETCGFRAYSQBZXWLHKDVUPOJN'),
  'railway': EnigmaWheel('QYHOGNECVPUZTFDJAXWMKISRBL'),
  't': EnigmaWheel('GEKPBTAUMOCNILJDXZYFHWVQSR'),
  'g': EnigmaWheel('RULQMZJSYGOCETKWDAHNBXPVIF'),
};

/// Eintrittswalzen: An Kontakt A liegt die Taste des ersten Buchstabens, an B
/// die des zweiten. Die Walzen der anderen Listen sind andersherum notiert.
const enigmaEntryWheels = {
  'qwertzu': 'QWERTZUIOASDFGHJKPYXCVBNML',
  't': 'KZROUQHYAIGBLWVSTDXFPNMCJE',
};
