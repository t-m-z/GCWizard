/// Lesen der alten Werte, ohne an falschen Formen zu scheitern.
library;

import 'dart:convert';

List<Object?> legacyList(Object? value) =>
    value is List<Object?> ? value : const [];

/// Einträge, die einzeln als JSON-Text gespeichert sind. Kaputte entfallen.
Iterable<Map<String, Object?>> legacyRecords(Object? value) sync* {
  for (final item in legacyList(value)) {
    if (legacyJson(item) case final Map<String, Object?> record) yield record;
  }
}

Object? legacyJson(Object? value) {
  if (value is! String) return null;
  try {
    return jsonDecode(value);
  } on FormatException {
    return null;
  }
}
