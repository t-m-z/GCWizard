// Umschreibungen für Formeln aus Listings.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  String rewrite(String label, String text) =>
      formulaRewrites.singleWhere((r) => r.label == label).apply(text);

  void check(String label, Map<String, String> cases) => test(label, () {
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(rewrite(label, key), value, reason: key);
      expect(rewrite(label, value), value, reason: 'noch einmal: $key');
    }
  });

  check('( ) → [ ]', {
    '': '',
    'N 52° (A).(B*(C+1))': 'N 52° [A].[B*(C+1)]',
    '[A*(B+1)] (C)': '[A*(B+1)] [C]',
    'A) (B': 'A) [B',
    '(max(A, B)) max (A, (B))': '[max(A, B)] max (A, (B))',
    '(bww("A(B") + 1) (C)': '[bww("A(B") + 1] [C]',
    "N 52° 12.(A)' E 13° 4.(B)'": "N 52° 12.[A]' E 13° 4.[B]'",
  });

  check('{ } → [ ]', {
    'N 52° {A}.{B*{C}}': 'N 52° [A].[B*{C}]',
    '(A) {B}': '(A) [B]',
    '[{1}+A]': '[{1}+A]',
  });

  check('x → *', {
    'AxB X 2': 'A*B * 2',
    'max(A, B) x 2': 'max(A, B) * 2',
    'bww("XY") x 2': 'bww("XY") * 2',
  });
}
