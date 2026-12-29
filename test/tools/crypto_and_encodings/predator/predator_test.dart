import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/predator/logic/predator.dart';

// Expected signs: images of the symbol table predator.
void main() {
  for (final (char, sign) in [('q', 'bdgik'), ('r', 'dhk'), ('V', 'bcdfhj'), ('R', 'bcdfj')]) {
    test('Predator: $char', () {
      expect(encodePredator(char).displays.single.join(), sign);
      expect(decodePredator([sign]).chars.single, char);
    });
  }
}
