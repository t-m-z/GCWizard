// ROT-5, ROT-18 und ROT-47 als Tool. Alle Fälle der alten App stehen in
// `domain/rotation_test.dart`.
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> rotate(String member, String input) async =>
      (await runOk('rotation', {'member': member, 'input': input})).copy;

  for (final (member, input, expected) in const [
    ('rot5', 'aBc123%!§', 'aBc678%!§'),
    ('rot18', 'aBc123%!§', 'nOp678%!§'),
    ('rot47', 'aBc123%!§', '2q4`abTP§'),
    ('rot47', "-V", r"\'"),
    ('rot5', '', ''),
  ]) {
    test('$member "$input"', () async {
      expect(await rotate(member, input), expected);
    });
  }

  test('zweimal ergibt wieder den Text', () async {
    const text = 'N 51° 12.345\nE 006° 07.890 Grüße!';
    final members =
        (toolEntries.firstWhere((e) => e.id == 'rotation').definition.body
                as FamilyBody)
            .members;
    for (final member in members) {
      final once = await rotate(member.id, text);
      expect(once, isNot(text));
      expect(await rotate(member.id, once!), text, reason: member.id);
    }
  });
}
