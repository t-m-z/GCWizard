/// Schweizer Verschlüsselungsmaschine NEMA, nach der Simulation von Walter
/// Schmid (HB9AIV).
library;

const _az = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Tasten in der Reihenfolge der Kontakte.
const _keys = 'NBVCXYLKJHGFDSAPOIUZTREWQM';

/// Verdrahtung der Umkehrwalze.
const _reflector = 'KWPNGHEFVTAZUDYCXSRJMIBQOL';

/// Walzensatz einer Ausführung. Bei Antriebswalzen steht je Stelle, ob sie die
/// Kontaktwalze daneben mitdrehen (1), bei Kontaktwalzen eine Verdrahtung. Die zwei Ringe der roten
/// Antriebswalze ganz rechts sind fest.
final class NemaModel {
  final Map<String, String> drives, contacts;
  final String redLeft, redRight;
  const NemaModel({
    required this.drives,
    required this.contacts,
    required this.redLeft,
    required this.redRight,
  });
}

const nemaModels = {
  'exer': NemaModel(
    drives: {
      '16': '11111101111111101111111110',
      '19': '11101111000111111111110111',
      '20': '11111101110101010101101111',
      '21': '10111011110111101110100100',
    },
    contacts: {
      'A': 'NSKITCOYMVWAUJDRLZXHFQEGPB',
      'B': 'KJYNTMEHLOZQBWPSXIRFAGUDVC',
      'C': 'PNFUTEDIZYAHVRWOJSGBQMKCXL',
      'D': 'WJBEYFUCMDTAZKXPIQHSVLGONR',
    },
    redLeft: '01011001000000001000000000',
    redRight: '10111111111101111111111110',
  ),
  'oper': NemaModel(
    drives: {
      '12': '01111111111100011110111111',
      '13': '11011110011011011101111110',
      '14': '00101111011111111010010101',
      '15': '10011010000010111111010111',
      '17': '01000001111000001010110110',
      '18': '11111111111110101111111011',
    },
    contacts: {
      'A': 'NSKITCOYMVWAUJDRLZXHFQEGPB',
      'B': 'KJYNTMEHLOZQBWPSXIRFAGUDVC',
      'C': 'PNFUTEDIZYAHVRWOJSGBQMKCXL',
      'D': 'WJBEYFUCMDTAZKXPIQHSVLGONR',
      'E': 'HRQTYVXMNACFUJESWLZIGDPOKB',
      'F': 'ZVGEQMUTWLNSHPOAFYIXKBDRJC',
    },
    redLeft: '01000000010000000010000011',
    redRight: '11001011001011011110011100',
  ),
};

/// Vier Paare aus Antriebs- und Kontaktwalze, zum Beispiel `16-A 19-B 20-C
/// 21-D`, jede Walze höchstens einmal. `null`, wenn etwas nicht passt.
List<String>? parseNemaWheels(String text, NemaModel model) {
  final wheels = text.toUpperCase().trim().split(RegExp(r'[\s-]+'));
  if (wheels.length != 8 || wheels.toSet().length != 8) return null;
  for (final (i, wheel) in wheels.indexed) {
    if (!(i.isEven ? model.drives : model.contacts).containsKey(wheel)) {
      return null;
    }
  }
  return wheels;
}

/// Ver- oder entschlüsselt [letters] (A bis Z). [start] sind die zehn Buchstaben
/// im Fenster; zurück kommt auch die Stellung danach.
({String text, String positions}) runNema(
  String letters,
  NemaModel model,
  List<String> wheels,
  String start,
) {
  // Stelle 0 ist die Umkehrwalze, danach wechseln sich Antriebs- (ungerade) und
  // Kontaktwalzen (gerade) ab.
  final at = [for (final letter in start.split('')) _az.indexOf(letter)];
  final drives = [for (var i = 0; i < 8; i += 2) model.drives[wheels[i]]!];
  final contacts = [for (var i = 1; i < 8; i += 2) model.contacts[wheels[i]]!];
  void turn(int wheel) => at[wheel] = (at[wheel] + 25) % 26;
  bool pushes(String ring, int wheel, [int offset = 16]) =>
      ring[(at[wheel] + offset) % 26] == '1';

  void step() {
    if (pushes(model.redLeft, 9, 17)) {
      if (pushes(drives[1], 3)) turn(2);
      turn(3);
      if (pushes(drives[3], 7)) turn(6);
      turn(7);
    }
    if (pushes(drives[0], 1)) turn(0);
    if (pushes(drives[2], 5)) turn(4);
    if (pushes(model.redRight, 9)) turn(8);
    turn(1);
    turn(5);
    turn(9);
  }

  int pass(int contact, String wiring, int wheel, {bool back = false}) {
    final entry = (contact + at[wheel]) % 26;
    final exit = back ? wiring.indexOf(_az[entry]) : _az.indexOf(wiring[entry]);
    return (exit - at[wheel]) % 26;
  }

  final text = StringBuffer();
  for (final letter in letters.split('')) {
    if (letter.isEmpty) continue;
    step();
    var contact = _keys.indexOf(letter);
    for (var i = 3; i >= 0; i--) {
      contact = pass(contact, contacts[i], 2 * i + 2);
    }
    contact = pass(contact, _reflector, 0);
    for (var i = 0; i < 4; i++) {
      contact = pass(contact, contacts[i], 2 * i + 2, back: true);
    }
    text.write(_keys[contact]);
  }
  return (text: '$text', positions: at.map((i) => _az[i]).join());
}
