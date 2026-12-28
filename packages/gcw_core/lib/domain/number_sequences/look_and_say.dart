/// „Schau und sprich“: Jede Gruppe gleicher Zeichen wird zu Anzahl + Zeichen
/// (`1211` → `111221`). Gruppen über neun Zeichen werden geteilt.
library;

final _group = RegExp(r'(.)\1*');

String lookAndSay(String input) => input.replaceAllMapped(_group, (match) {
  final buffer = StringBuffer();
  for (var rest = match[0]!.length; rest > 0; rest -= 9) {
    buffer.write('${rest > 9 ? 9 : rest}${match[1]}');
  }
  return buffer.toString();
});
