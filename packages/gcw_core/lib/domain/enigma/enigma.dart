/// Verschlüsselungsmaschine Enigma.
library;

import 'wheels.dart';

const _az = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Eine eingesetzte Walze mit Ringstellung und Walzenstellung (A = 0).
final class _Placed {
  final EnigmaWheel wheel;
  final int ring;
  int position;
  _Placed(this.wheel, this.ring, this.position);

  bool get atTurnover => wheel.turnovers.contains(_az[position]);

  void step() => position = (position + 1) % 26;

  /// Weg eines Kontakts durch die Walze, [back] von links nach rechts.
  int pass(int contact, {bool back = false}) {
    final shift = position - ring;
    final entry = _az[(contact + shift) % 26];
    final exit = back
        ? wheel.wiring.indexOf(entry)
        : _az.indexOf(wheel.wiring[_az.indexOf(entry)]);
    return (exit - shift) % 26;
  }
}

/// Einstellung der Maschine. Alle Listen und Texte von links nach rechts.
final class EnigmaMachine {
  EnigmaMachine({
    required List<EnigmaWheel> rotors,
    required String rings,
    required String positions,
    required String? entryWheel,
    required EnigmaWheel? reflector,
    String reflectorPosition = 'A',
    this.plugboard = const {},
  }) : _entry = entryWheel ?? _az,
       _reflector = reflector == null
           ? null
           : _Placed(reflector, 0, _az.indexOf(reflectorPosition)),
       _rotors = [
         for (final (i, rotor) in rotors.indexed)
           _Placed(rotor, _az.indexOf(rings[i]), _az.indexOf(positions[i])),
       ].reversed.toList();

  /// Beide Richtungen eines Kabels stehen darin.
  final Map<String, String> plugboard;
  final String _entry;
  final _Placed? _reflector;

  /// Von rechts nach links, in der Reihenfolge des Stroms.
  final List<_Placed> _rotors;

  String get positions =>
      _rotors.reversed.map((rotor) => _az[rotor.position]).join();

  String get reflectorPosition =>
      _reflector == null ? '' : _az[_reflector.position];

  void _step() {
    final moving = [
      for (final rotor in _rotors)
        if (rotor.wheel.drive != EnigmaDrive.fixed) rotor,
    ];
    if (moving.isEmpty) return;
    if (moving.every((rotor) => rotor.wheel.drive == EnigmaDrive.gears)) {
      for (final wheel in [...moving, ?_reflector]) {
        final carry = wheel != _reflector && wheel.atTurnover;
        wheel.step();
        if (!carry) return;
      }
      return;
    }
    // Eine Klinke dreht die Walze zu ihrer Rechten mit, wenn sie in deren Kerbe
    // greift. Links der letzten Walze sitzt keine Klinke mehr: Ihre Kerbe wirkt
    // nicht.
    final step = [
      for (var i = 0; i < moving.length; i++)
        i == 0 ||
            moving[i - 1].atTurnover ||
            (i < moving.length - 1 && moving[i].atTurnover),
    ];
    for (final (i, rotor) in moving.indexed) {
      if (step[i]) rotor.step();
    }
  }

  /// Verschlüsselt oder entschlüsselt Großbuchstaben A bis Z.
  String run(String letters) {
    final out = StringBuffer();
    for (final letter in letters.split('')) {
      if (letter.isEmpty) continue;
      _step();
      var contact = _entry.indexOf(plugboard[letter] ?? letter);
      for (final rotor in _rotors) {
        contact = rotor.pass(contact);
      }
      if (_reflector == null) {
        // Ohne Umkehrwalze kommt der Strom links heraus.
        out.write(_az[contact]);
        continue;
      }
      contact = _reflector.pass(contact);
      for (final rotor in _rotors.reversed) {
        contact = rotor.pass(contact, back: true);
      }
      final lit = _entry[contact];
      out.write(plugboard[lit] ?? lit);
    }
    return '$out';
  }
}
