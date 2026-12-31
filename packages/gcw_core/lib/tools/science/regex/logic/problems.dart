/// Warum ein regulärer Ausdruck ungültig ist, als Textschlüssel.
library;

/// Meldungen von `RegExp` (App und Chrome) → Fehlerschlüssel.
const _problems = {
  'Unterminated group': 'error_regex_open_group',
  "Unmatched ')'": 'error_regex_closed_group',
  'Unterminated character class': 'error_regex_open_class',
  'Nothing to repeat': 'error_regex_nothing_to_repeat',
  'Invalid quantifier': 'error_regex_nothing_to_repeat',
  'numbers out of order in {} quantifier': 'error_regex_count_order',
  'Range out of order in character class': 'error_regex_range_order',
  r'\ at end of pattern': 'error_regex_trailing_backslash',
  'Invalid group': 'error_regex_group',
  'Invalid capture group name': 'error_regex_group_name',
  'Duplicate capture group name': 'error_regex_duplicate_name',
  'Invalid named capture referenced': 'error_regex_unknown_name',
  'Invalid named reference': 'error_regex_unknown_name',
  'Lone quantifier brackets': 'error_regex_lone_bracket',
  'Invalid escape': 'error_regex_escape',
  'Invalid Unicode escape': 'error_regex_escape',
  'Invalid property name': 'error_regex_property',
};

/// Schlüssel zur Meldung [message] über den Ausdruck [pattern]; `null`, wenn
/// sie unbekannt ist. Firefox und Safari melden Fehler mit eigenen Worten.
String? regexProblem(String message, String pattern) {
  // Im Browser steht der Ausdruck mit in der Meldung.
  final reason = message.replaceFirst(pattern, '');
  for (final MapEntry(key: text, value: code) in _problems.entries) {
    if (reason.contains(text)) return code;
  }
  return null;
}
