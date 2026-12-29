import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/midi/_common/logic/midi_data.dart';

void main() {
  test('MIDI keys are numbered consecutively', () {
    for (var entry in MIDI_KEYS.entries) {
      expect(entry.value.midi, entry.key.toString());
      if (entry.key >= 21) expect(entry.value.piano, (entry.key - 20).toString());
    }
  });

  test('MIDI names match the name one octave lower', () {
    for (var key = 108; key <= 127; key++) {
      var actual = MIDI_KEYS[key]!, lower = MIDI_KEYS[key - 12]!;
      String next(String name) => name.split(' ').first.replaceAllMapped(RegExp(r'\d+'), (m) => '${int.parse(m[0]!) + 1}');
      expect(actual.scientific.split(' ').first, next(lower.scientific));
      expect(actual.german, next(lower.german));
      expect(actual.latin, next(lower.latin));
      String helmholtz(String name) => name.split(' ').first;
      expect(helmholtz(actual.helmholtz), helmholtz(lower.helmholtz).split('/').map((name) => '$name′').join('/'));
    }
  });
}
