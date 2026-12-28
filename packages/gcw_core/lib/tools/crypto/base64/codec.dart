/// Base64: Text → Base64 und Base64 → Text als reine Funktionen.
///
/// `decode` kann scheitern (kein gültiges Base64). Das ist ein **erwarteter**
/// Fehler und wird als `Err` gemeldet – nie als `null` oder leerer Text (Q1).
library;

import 'dart:convert';

import '../../../src/output.dart';
import '../../../src/result.dart';
import 'model.dart';

Result<ToolOutput> encodeBase64(Base64Model model) =>
    Ok(TextOutput(base64Encode(utf8.encode(model.input))));

Result<ToolOutput> decodeBase64(Base64Model model) {
  // Leerraum und Zeilenumbrüche sind in Base64 erlaubt; vor dem Dekodieren weg.
  final cleaned = model.input.replaceAll(RegExp(r'\s+'), '');
  try {
    return Ok(TextOutput(utf8.decode(base64Decode(cleaned))));
  } on FormatException {
    // Gezielt die erwartete Ausnahme fangen und in einen Fehlercode übersetzen.
    return const Err(AppException('error_base64_invalid'));
  }
}
