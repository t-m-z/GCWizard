/// Kennung eines Geocaches (GC-Code) und interne Nummer.
library;

import '../../src/result.dart';
import '../numeral_bases/numeral_bases.dart';

/// Ohne I, L, O, S und U.
const _alphabet = '0123456789ABCDEFGHJKMNPQRTVWXYZ';

/// `GCG000` folgt auf `GCFFFF`.
final _offset = BigInt.from(0x10000 - 16 * 31 * 31 * 31);

/// Weit über allen vergebenen Nummern.
final _maxId = BigInt.from(1000000000000000);

/// Nummer → GC-Code. Leere Eingabe bleibt leer.
Result<String> gcCodeOfId(String input) {
  input = input.trim();
  if (input.isEmpty) return const Ok('');
  final id = RegExp(r'^[0-9]+$').hasMatch(input) ? BigInt.parse(input) : null;
  if (id == null || id > _maxId) {
    return const Err(
      AppException('error_gccode_id', fields: {'field': 'input'}),
    );
  }
  final code = id < BigInt.from(0x10000)
      ? id.toRadixString(16).toUpperCase()
      : convertIntToBase('${id - _offset}', 31, outputAlphabet: _alphabet);
  return Ok('GC$code');
}

/// GC-Code, auch ohne `GC` → Nummer. Leere Eingabe bleibt leer.
Result<String> idOfGCCode(String input) {
  input = input.trim().toUpperCase();
  if (input.isEmpty) return const Ok('');
  if (input.startsWith('GC')) input = input.substring(2);
  // Bis GCFFFF hexadezimal, danach zur Basis 31.
  final hex = input.length < 4 || RegExp('^[0-9A-F]...\$').hasMatch(input);
  final valid = hex ? RegExp(r'^[0-9A-F]+$') : RegExp('^[$_alphabet]+\$');
  if (valid.hasMatch(input)) {
    final id = hex
        ? BigInt.parse(input, radix: 16)
        : BigInt.parse(convertBaseToInt(input, 31, inputAlphabet: _alphabet)) +
              _offset;
    if (id <= _maxId) return Ok('$id');
  }
  return const Err(
    AppException('error_gccode_code', fields: {'field': 'input'}),
  );
}
