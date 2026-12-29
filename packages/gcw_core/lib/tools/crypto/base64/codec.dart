/// Base64: Text → Base64 und Base64 → Text als reine Funktionen.
///
/// `decode` kann scheitern (kein gültiges Base64). Das ist ein **erwarteter**
/// Fehler und wird als `Err` gemeldet – nie als `null` oder leerer Text (Q1).
library;

import 'dart:convert';

import '../../../domain/base/base.dart' as base;
import '../../../src/output.dart';
import '../../../src/result.dart';
import 'model.dart';

Result<ToolOutput> encodeBase64(Base64Model model) =>
    Ok(TextOutput(base.encodeBase64(utf8.encode(model.input))));

/// Ein Bild kommt als Datei zurück, alles andere als Text.
Result<ToolOutput> decodeBase64(Base64Model model) =>
    base.decodedOutput(base.decodeBase64(model.input));
