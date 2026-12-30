/// Verschlüsselungen, Codes und Hashes im Skript.
library;

import 'dart:convert';

import '../../src/result.dart';
import '../bacon/bacon.dart';
import '../base/base.dart';
import '../bcd/bcd.dart';
import '../ciphers/abaddon.dart';
import '../ciphers/atbash.dart';
import '../ciphers/ave_maria.dart';
import '../crosstotals/crosstotals.dart';
import '../gc_codes/gc_code.dart';
import '../hashes/hashes.dart';
import '../letter_square/bifid.dart';
import '../letter_square/letter_square.dart';
import '../letter_square/trifid.dart';
import '../morse/morse.dart';
import '../roman_numbers/roman_numbers.dart';
import '../rotation/rotation.dart';
import '../text/character_counts.dart';
import '../text/enclosed_areas.dart';
import 'state.dart';
import 'values.dart';

ScriptFunction _text(String Function(String text) apply) =>
    (arguments: 1, call: (_, args) => limited(apply(toText(args[0]))));

/// Der zweite Wert ist 0 zum Entschlüsseln und 1 zum Verschlüsseln.
ScriptFunction _cipher(
  String Function(String text) decode,
  String Function(String text) encode,
) => (
  arguments: 2,
  call: (_, args) {
    final text = toText(args[0]);
    return limited(_isEncode(args[1]) ? encode(text) : decode(text));
  },
);

bool _isEncode(Object mode) => switch (toInteger(mode)) {
  0 => false,
  1 => true,
  _ => throw ScriptError.argument,
};

String _value(Result<String> result) => switch (result) {
  Ok(:final value) => value,
  Err() => throw ScriptError.encoded,
};

String _bytes(Result<List<int>> result) => switch (result) {
  Ok(:final value) => utf8.decode(value, allowMalformed: true),
  Err() => throw ScriptError.encoded,
};

final scriptCodeFunctions = <String, ScriptFunction>{
  'ABADDON': _cipher(decodeAbaddon, encodeAbaddon),
  'AVEMARIA': _cipher(decodeAveMaria, encodeAveMaria),
  'BACON': _cipher(
    (text) => decodeBacon(text, full: false),
    (text) => encodeBacon(text, full: false),
  ),
  // 0 schreibt mit dem hebräischen Alphabet, alles andere mit A bis Z.
  'ATBASH': (
    arguments: 2,
    call: (_, args) =>
        atbash(toText(args[0]), historic: toInteger(args[1]) == 0),
  ),
  'ROT5': _text(rot5),
  // Die alte App verschob bei ROT13 und ROT18 die Buchstaben nur um 5.
  'ROT13': _text(rot13),
  'ROT18': _text(rot18),
  'ROT47': _text(rot47),
  'ROTX': (
    arguments: 2,
    call: (_, args) {
      final key = toReal(args[1]);
      if (key.abs() > 1e9) throw ScriptError.range;
      return rotateText(toText(args[0]), key.round());
    },
  ),
  'MORSE': (
    arguments: 3,
    call: (_, args) {
      final text = toText(args[0]), encode = _isEncode(args[1]);
      final code = switch (toInteger(args[2])) {
        0 => MorseCode.itu,
        10 => MorseCode.patent1838,
        11 => MorseCode.vail1844,
        2 => MorseCode.gerke,
        3 => MorseCode.steinheil,
        _ => throw ScriptError.argument,
      };
      if (!encode) return decodeMorse(text, code).text;
      // Skripte zählen und zerlegen den Text: gewöhnliche Leerzeichen, und die
      // oberen Punkte von Steinheil als Strich.
      return limited(
        encodeMorse(text, code)
            .replaceAll('\u2003', ' ')
            .replaceAll('·', '-')
            .replaceAll('\u2060', ''),
      );
    },
  ),
  'BCD': (
    arguments: 3,
    call: (_, args) {
      final encode = _isEncode(args[1]), member = _bcd[toInteger(args[2])];
      if (member == null) throw ScriptError.argument;
      if (encode) {
        final text = args[0] is int ? '${args[0]}' : toText(args[0]);
        if (!RegExp(r'^[+-]?\d+$').hasMatch(text)) throw ScriptError.type;
        return limited(encodeBcd(text, member));
      }
      final text = toText(args[0]);
      if (!RegExp(r'^[01 ]*$').hasMatch(text)) throw ScriptError.type;
      return decodeBcd(text, member);
    },
  ),
  'BASE': (
    arguments: 3,
    call: (_, args) {
      final base = toInteger(args[0]), decode = toReal(args[1]) == 0;
      final text = '${args[2]}';
      if (text.length > 100000) throw ScriptError.tooLarge;
      final bytes = utf8.encode(text);
      return switch (base) {
        16 when decode => _bytes(decodeBase16(text)),
        16 => encodeBase16(bytes),
        32 when decode => _bytes(decodeBase32(text)),
        32 => encodeBase32(bytes),
        58 when text.length > 2000 => throw ScriptError.tooLarge,
        58 => _value(decode ? decodeBase58(text) : encodeBase58(text)),
        64 when decode => _bytes(decodeBase64(text)),
        64 => encodeBase64(bytes),
        85 when decode => _bytes(decodeBase85(text)),
        85 => encodeBase85(bytes),
        91 when decode => _bytes(Ok(decodeBase91(text))),
        91 => encodeBase91(bytes),
        122 when decode => _bytes(decodeBase122(text)),
        122 => encodeBase122(bytes),
        _ => throw ScriptError.base,
      };
    },
  ),
  // Text, Größe des Quadrats (5 oder 6), Richtung, Reihenfolge, eigenes
  // Alphabet, ersetzter Buchstabe.
  'BIFID': (
    arguments: 6,
    call: (_, args) {
      final text = toText(args[0]), size = toInteger(args[1]);
      final encode = toInteger(args[2]) != 0,
          order = _order[toInteger(args[3])];
      final alphabet = toText(args[4]);
      final merge = const {
        1: 'j_i',
        2: 'c_k',
        3: 'w_vv',
        4: 'no_q',
      }[toInteger(args[5])];
      if (order == null || merge == null || (size != 5 && size != 6)) {
        throw ScriptError.argument;
      }
      final square = LetterSquare(
        size: size,
        key: toInteger(args[3]) == 0 ? alphabet : '',
        order: order,
        merge: merge,
      );
      return bifid(text, square, decrypt: !encode);
    },
  ),
  // Text, Blocklänge, Richtung, Reihenfolge, eigenes Alphabet.
  'TRIFID': (
    arguments: 5,
    call: (_, args) {
      final text = toText(args[0]), block = toInteger(args[1]);
      final encode = toInteger(args[2]) != 0, order = toInteger(args[3]);
      final alphabet = toText(args[4]);
      if (order < 0 || order > 2 || block < 1) throw ScriptError.argument;
      final letters = trifidLetters(
        order == 0 ? alphabet : '',
        reverse: order == 2,
      );
      if (letters == null) throw ScriptError.argument;
      return trifid(text, letters, block, decrypt: !encode);
    },
  ),
  'GCCODE': (
    arguments: 2,
    call: (_, args) {
      if (_isEncode(args[1])) {
        return _value(
          gcCodeOfId(args[0] is int ? '${args[0]}' : toText(args[0])),
        );
      }
      return readNumber(_value(idOfGCCode(toText(args[0]))))!;
    },
  ),
  // Text, nur Ziffern (1) oder alles, die 4 zählt als geschlossen (1).
  'ENCLOSEDAREAS': (
    arguments: 3,
    call: (_, args) {
      final text = toText(args[0]);
      final onlyDigits = toInteger(args[1]) == 1;
      final closedFour = toInteger(args[2]) == 1;
      return [
        for (final part in text.split(RegExp(onlyDigits ? '[^0-9]+' : r'\s+')))
          if (part.isNotEmpty) enclosedAreas(part, closedFour: closedFour),
      ].join(' ');
    },
  ),
  'BWW': (
    arguments: 3,
    call: (_, args) {
      final values = _letterValues(toText(args[0]), toReal(args[1]).round());
      return switch (toReal(args[2]).round()) {
        0 => sum(values).toInt(),
        1 => crossSumOf(sum(values)).toInt(),
        2 => crossSumIteratedOf(sum(values)).toInt(),
        _ => throw ScriptError.argument,
      };
    },
  ),
  'DECTOROMAN': (
    arguments: 1,
    call: (_, args) {
      final number = toInteger(args[0]);
      if (number < 1 || number > 1000000) throw ScriptError.range;
      return writeRoman(number, subtract: true);
    },
  ),
  'ROMANTODEC': (
    arguments: 1,
    call: (_, args) {
      final text = toText(args[0]);
      return text.isEmpty ? 0 : readRoman(text, subtract: true);
    },
  ),
  // Der erste Eintrag nennt die Zahl der Wörter und Zeichen, dann folgt jeder
  // Buchstabe mit seiner Anzahl.
  'TEXTANALYSIS': (
    arguments: 3,
    call: (_, args) {
      final list = toList(args[0]), text = toText(args[1]);
      final counts = countCharacters(
        toInteger(args[2]) == 1
            ? text
            : text.toUpperCase().replaceAll('ß', 'ẞ'),
      );
      list.items = [
        ScriptList([text.split(' ').length, text.length]),
        for (final letter in counts.keys.toList()..sort())
          if (characterGroup(letter) == CharacterGroup.letters)
            ScriptList([letter, counts[letter]!]),
      ];
      return '';
    },
  ),
  // Verfahren, Länge in Bit, HMAC (1) oder nicht (0), Schlüssel, Text.
  'HASH': (
    arguments: 5,
    call: (_, args) {
      final type = toText(args[0]).toUpperCase(), bits = toInteger(args[1]);
      final keyed = toInteger(args[2]) != 0;
      final key = toText(args[3]), text = '${args[4]}';
      final name = switch (type) {
        'MD2' || 'MD4' || 'MD5' || 'SHA1' => type.toLowerCase(),
        'SHA' => 'sha$bits',
        'SHA3' => 'sha3_$bits',
        'BLAKE2B' => 'blake2b$bits',
        'KECCAK' => 'keccak$bits',
        'RIPEMD' => 'ripemd$bits',
        'TIGER' => 'tiger192',
        'WHIRLPOOL' => 'whirlpool512',
        _ => throw ScriptError.hash,
      };
      if (!hashNames.contains(name) || name == 'sha1' && type != 'SHA1') {
        throw ScriptError.hashBits;
      }
      return keyed && hmacNames.contains(name)
          ? hmacText(name, text, key)
          : hashText(name, text);
    },
  ),
};

const _order = {0: 'az09', 1: 'az09', 2: 'za90', 3: '90za', 4: '09az'};

const _bcd = {
  0: 'original',
  1: 'aiken',
  2: 'stibitz',
  3: 'gray',
  4: 'glixon',
  5: 'obrien',
  6: 'petherick',
  7: 'tompkins',
  8: 'libawcraig',
  9: 'grayexcess',
  10: 'two_of_five',
  11: 'one_of_ten',
  12: 'two_of_five_postnet',
  13: 'two_of_five_planet',
  14: 'hamming',
  15: 'biquinary',
};

/// Werte der Buchstaben. [alphabet]: 0 nur A bis Z, 1 die Umlaute zählen ab 27,
/// 2 und 3 als AE, OE, UE und SS.
List<int> _letterValues(String text, int alphabet) {
  const umlauts = {
    'Ä': [1, 5],
    'Ö': [15, 5],
    'Ü': [21, 5],
    'ß': [19, 19],
  };
  if (alphabet < 0 || alphabet > 3) throw ScriptError.argument;
  return [
    for (final letter in text.split(''))
      if (letter == 'ß' ? letter : letter.toUpperCase() case final upper)
        if (upper.length == 1 &&
            upper.compareTo('A') >= 0 &&
            upper.compareTo('Z') <= 0)
          upper.codeUnitAt(0) - 0x40
        else if (alphabet == 1 && umlauts.containsKey(upper))
          27 + umlauts.keys.toList().indexOf(upper)
        else if (alphabet > 1)
          ...?umlauts[upper],
  ];
}
