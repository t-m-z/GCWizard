/// Base-Kodierungen: Bytes als druckbare Zeichen.
///
/// Text wird als UTF-8 kodiert. Beim Dekodieren darf Leerraum in der Eingabe
/// stehen; ein falsches Zeichen oder eine unmögliche Länge ist ein Fehler.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../src/output.dart';
import '../../src/result.dart';
import '../files/file_type.dart';

const _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _lower = 'abcdefghijklmnopqrstuvwxyz';

/// Alphabete mit einer Zweierpotenz an Zeichen (RFC 4648).
const _base16 = '0123456789abcdef';
const _base32 = '${_upper}234567';
const _base64 = '$_upper${_lower}0123456789+/';

/// Alphabet der alten App (Flickr): Kleinbuchstaben zuerst, ohne 0, O, I und l.
const _base58 = '123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ';

/// http://base91.sourceforge.net/
const _base91 =
    '$_upper${_lower}0123456789'
    r'!#$%&()*+,./:;<=>?@[]^_`{|}~"';

/// Diese Werte schreibt Base122 nie als einzelnes Zeichen.
/// https://github.com/kevinAlbs/Base122
const _base122Illegal = [0, 10, 13, 34, 38, 92];

/// Kennung für „nur noch dieser eine Block“ statt eines Index oben.
const _base122Shortened = 7;

final _whitespace = RegExp(r'\s+');

AppException _badCharacter(String character) => AppException(
  'error_base_character',
  fields: {'field': 'input', 'character': character},
);

const _badLength = AppException(
  'error_base_length',
  fields: {'field': 'input'},
);

/// Dekodierte Bytes als Ergebnis: eine Datei, wenn sich ihr Typ erkennen lässt,
/// sonst Text. Viele Rätsel verwenden noch Latin-1; was kein UTF-8 ist, wird
/// deshalb so gelesen.
Result<ToolOutput> decodedOutput(Result<Uint8List> decoded) =>
    switch (decoded) {
      Err(:final error) => Err(error),
      Ok(:final value) => Ok(_fileOrText(value)),
    };

ToolOutput _fileOrText(Uint8List bytes) {
  final type = fileTypeOf(bytes);
  // Einige Kennungen sind nur zwei Zeichen lang, zum Beispiel „MZ“. Ohne
  // Steuerzeichen ist es dann ein Text in Latin-1.
  final known = switch (type.extension) {
    'txt' || 'bin' => false,
    'pdf' => true,
    _ => bytes.any(_isControl),
  };
  if (known) {
    return BinaryOutput(
      bytes,
      mime: type.mime,
      name: 'decoded.${type.extension}',
    );
  }
  try {
    return TextOutput(utf8.decode(bytes));
  } on FormatException {
    return TextOutput(latin1.decode(bytes));
  }
}

bool _isControl(int byte) =>
    byte < 9 || byte > 13 && byte < 32 || byte >= 127 && byte < 160;

String encodeBase16(List<int> bytes) => _toDigits(bytes, _base16, 4);
String encodeBase32(List<int> bytes) => _pad(_toDigits(bytes, _base32, 5), 8);
String encodeBase64(List<int> bytes) => _pad(_toDigits(bytes, _base64, 6), 4);

Result<Uint8List> decodeBase16(String input) =>
    _fromDigits(input.toLowerCase(), _base16, 4);

Result<Uint8List> decodeBase32(String input) =>
    _fromDigits(_unpad(input.toUpperCase()), _base32, 5);

/// Nimmt auch die Schreibweise für Adressen an (`-` und `_`).
Result<Uint8List> decodeBase64(String input) => _fromDigits(
  _unpad(input).replaceAll('-', '+').replaceAll('_', '/'),
  _base64,
  6,
);

String _pad(String digits, int block) =>
    digits.padRight((digits.length + block - 1) ~/ block * block, '=');

/// Füllzeichen am Ende dürfen auch fehlen oder überzählig sein.
String _unpad(String input) =>
    input.replaceAll(_whitespace, '').replaceFirst(RegExp(r'=+$'), '');

/// Schreibt [bytes] in Gruppen zu [width] Bit.
String _toDigits(List<int> bytes, String alphabet, int width) {
  final out = StringBuffer();
  var bits = 0;
  var count = 0;
  for (final byte in bytes) {
    bits = bits << 8 | byte;
    count += 8;
    while (count >= width) {
      count -= width;
      out.write(alphabet[bits >> count]);
      bits &= (1 << count) - 1;
    }
  }
  if (count > 0) out.write(alphabet[bits << (width - count)]);
  return out.toString();
}

Result<Uint8List> _fromDigits(String input, String alphabet, int width) {
  final out = BytesBuilder();
  var bits = 0;
  var count = 0;
  for (final rune in input.replaceAll(_whitespace, '').runes) {
    final character = String.fromCharCode(rune);
    final digit = alphabet.indexOf(character);
    if (digit < 0) return Err(_badCharacter(character));
    bits = bits << width | digit;
    count += width;
    if (count >= 8) {
      count -= 8;
      out.addByte(bits >> count);
      bits &= (1 << count) - 1;
    }
  }
  // Ein ganzes Zeichen zu viel: Es kann keinen Rest eines Bytes darstellen.
  return count >= width ? const Err(_badLength) : Ok(out.takeBytes());
}

/// Base58 schreibt wie in der alten App **Zahlen**, keinen Text.
Result<String> encodeBase58(String input) {
  final text = input.replaceAll(_whitespace, '');
  if (text.isEmpty) return const Ok('');
  if (!RegExp(r'^\d+$').hasMatch(text)) {
    return const Err(
      AppException('error_base_number', fields: {'field': 'input'}),
    );
  }
  final base = BigInt.from(_base58.length);
  var rest = BigInt.parse(text);
  final digits = <String>[];
  do {
    digits.add(_base58[(rest % base).toInt()]);
    rest ~/= base;
  } while (rest > BigInt.zero);
  return Ok(digits.reversed.join());
}

Result<String> decodeBase58(String input) {
  final text = input.replaceAll(_whitespace, '');
  if (text.isEmpty) return const Ok('');
  final base = BigInt.from(_base58.length);
  var number = BigInt.zero;
  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    final digit = _base58.indexOf(character);
    if (digit < 0) return Err(_badCharacter(character));
    number = number * base + BigInt.from(digit);
  }
  return Ok('$number');
}

/// Base85 nach Adobe (ASCII85): vier Bytes als fünf Zeichen ab `!`, vier
/// Nullbytes kurz als `z`, eingefasst in `<~` und `~>`.
String encodeBase85(List<int> bytes) {
  if (bytes.isEmpty) return '';
  final out = StringBuffer('<~');
  for (var start = 0; start < bytes.length; start += 4) {
    final length = (bytes.length - start).clamp(0, 4);
    var value = 0;
    for (var i = 0; i < 4; i++) {
      value = value * 256 + (i < length ? bytes[start + i] : 0);
    }
    if (value == 0 && length == 4) {
      out.write('z');
      continue;
    }
    final digits = List.filled(5, 0);
    for (var i = 4; i >= 0; i--) {
      digits[i] = 33 + value % 85;
      value ~/= 85;
    }
    // Aus n Bytes am Ende werden n + 1 Zeichen.
    out.write(String.fromCharCodes(digits.take(length + 1)));
  }
  return '$out~>';
}

Result<Uint8List> decodeBase85(String input) {
  var text = input.replaceAll(_whitespace, '');
  if (text.startsWith('<~')) text = text.substring(2);
  if (text.endsWith('~>')) text = text.substring(0, text.length - 2);
  final out = BytesBuilder();
  final group = <int>[];

  /// Schreibt die Gruppe; `false`, wenn sie größer als vier Bytes ist.
  bool flush() {
    final length = group.length;
    var value = 0;
    for (var i = 0; i < 5; i++) {
      value = value * 85 + (i < length ? group[i] : 84);
    }
    if (value > 0xFFFFFFFF) return false;
    for (var i = 0; i < length - 1; i++) {
      out.addByte(value >> (24 - 8 * i) & 0xFF);
    }
    group.clear();
    return true;
  }

  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    if (character == 'z' && group.isEmpty) {
      out.add(const [0, 0, 0, 0]);
      continue;
    }
    if (rune < 33 || rune > 117) return Err(_badCharacter(character));
    group.add(rune - 33);
    if (group.length == 5 && !flush()) return Err(_badCharacter(character));
  }
  if (group.length == 1 || group.isNotEmpty && !flush()) {
    return const Err(_badLength);
  }
  return Ok(out.takeBytes());
}

/// Base91 nach Joachim Henke: 13 oder 14 Bit als zwei Zeichen.
String encodeBase91(List<int> bytes) {
  final out = StringBuffer();
  void write(int value) =>
      out.write('${_base91[value % 91]}${_base91[value ~/ 91]}');
  var bits = 0;
  var count = 0;
  for (final byte in bytes) {
    bits |= byte << count;
    count += 8;
    if (count > 13) {
      // Kleine Werte haben noch Platz für ein 14. Bit.
      final width = bits & 8191 > 88 ? 13 : 14;
      write(bits & (1 << width) - 1);
      bits >>= width;
      count -= width;
    }
  }
  if (count > 7 || bits > 90) {
    write(bits);
  } else if (count > 0) {
    out.write(_base91[bits]);
  }
  return out.toString();
}

/// Überspringt wie das Original alle Zeichen, die nicht zum Alphabet gehören.
Uint8List decodeBase91(String input) {
  final out = BytesBuilder();
  var bits = 0;
  var count = 0;
  int? first;
  for (final character in input.split('')) {
    final digit = _base91.indexOf(character);
    if (digit < 0) continue;
    if (first == null) {
      first = digit;
      continue;
    }
    final value = first + digit * 91;
    first = null;
    bits |= value << count;
    count += value & 8191 > 88 ? 13 : 14;
    do {
      out.addByte(bits & 0xFF);
      bits >>= 8;
      count -= 8;
    } while (count > 7);
  }
  if (first != null) out.addByte((bits | first << count) & 0xFF);
  return out.takeBytes();
}

/// Base122: 7 Bit je Zeichen. Trifft ein Block einen der verbotenen Werte, steht
/// dieser zusammen mit dem nächsten Block in einem Zeichen aus zwei Bytes
/// (`110iii1x 10xxxxxx`, i = Index des verbotenen Werts).
String encodeBase122(List<int> bytes) {
  final blocks = <int>[];
  var bits = 0;
  var count = 0;
  for (final byte in bytes) {
    bits = bits << 8 | byte;
    count += 8;
    while (count >= 7) {
      count -= 7;
      blocks.add(bits >> count);
      bits &= (1 << count) - 1;
    }
  }
  if (count > 0) blocks.add(bits << (7 - count));

  final out = StringBuffer();
  for (var i = 0; i < blocks.length; i++) {
    final illegal = _base122Illegal.indexOf(blocks[i]);
    if (illegal < 0) {
      out.writeCharCode(blocks[i]);
    } else if (i + 1 < blocks.length) {
      out.writeCharCode(illegal << 8 | 0x80 | blocks[++i]);
    } else {
      out.writeCharCode(_base122Shortened << 8 | 0x80 | blocks[i]);
    }
  }
  return out.toString();
}

Result<Uint8List> decodeBase122(String input) {
  final out = BytesBuilder();
  var bits = 0;
  var count = 0;
  void push(int block) {
    bits = bits << 7 | block;
    count += 7;
    if (count >= 8) {
      count -= 8;
      out.addByte(bits >> count);
      bits &= (1 << count) - 1;
    }
  }

  for (final rune in input.runes) {
    // Zeilenumbrüche kommen in Base122 nie vor, nur beim Einfügen.
    if (rune == 10 || rune == 13) continue;
    if (rune < 0x80) {
      if (_base122Illegal.contains(rune)) {
        return Err(_badCharacter(String.fromCharCode(rune)));
      }
      push(rune);
      continue;
    }
    final index = rune >> 8;
    if (rune & 0x80 == 0 ||
        index > _base122Shortened ||
        index == _base122Illegal.length) {
      return Err(_badCharacter(String.fromCharCode(rune)));
    }
    if (index != _base122Shortened) push(_base122Illegal[index]);
    push(rune & 0x7F);
  }
  return Ok(out.takeBytes());
}
