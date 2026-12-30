/// Decoder des Multitools – die Rechenfunktionen (TOOL-020, EXT-028).
///
/// ID, Text und Einstellungen stehen als Daten in `members_data.dart`; hier
/// hängen nur die Funktionen an derselben ID. Gerechnet wird mit denselben
/// Funktionen aus `domain/` wie in den einzelnen Tools.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../alphabet_registry.g.dart';
import '../../../domain/bacon/bacon.dart';
import '../../../domain/base/base.dart';
import '../../../domain/bcd/bcd.dart';
import '../../../domain/braille/six_dots.dart';
import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../domain/ddr_codes/tapir.dart';
import '../../../domain/esoteric/beatnik.dart';
import '../../../domain/esoteric/brainfk.dart';
import '../../../domain/esoteric/brainfk_variants.dart';
import '../../../domain/esoteric/chef_kitchen.dart';
import '../../../domain/esoteric/chef_recipe.dart';
import '../../../domain/esoteric/cow.dart';
import '../../../domain/esoteric/deadfish.dart';
import '../../../domain/esoteric/karol.dart';
import '../../../domain/esoteric/karol_picture.dart';
import '../../../domain/esoteric/malbolge.dart';
import '../../../domain/esoteric/program.dart';
import '../../../domain/esoteric/whitespace.dart';
import '../../../domain/gc_codes/gc_code.dart';
import '../../../domain/images/cells_from_text.dart';
import '../../../domain/images/image_file.dart';
import '../../../domain/keyboards/layouts.dart';
import '../../../domain/keyboards/number_rows.dart';
import '../../../domain/letter_square/letter_square.dart';
import '../../../domain/letter_square/playfair.dart';
import '../../../domain/letter_square/polybios.dart';
import '../../../domain/numeral_bases/numeral_bases.dart';
import '../../../domain/periodic_table/periodic_table.dart';
import '../../../domain/phone_keys/phone_keys.dart';
import '../../../domain/phone_keys/phone_models.dart';
import '../../../domain/phone_keys/phone_words.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/roman_numbers/roman_numbers.dart';
import '../../../domain/rotation/echo.dart';
import '../../../domain/rotation/ragbaby.dart';
import '../../../domain/rotation/rotation.dart';
import '../../../domain/scrabble/sets.dart';
import '../../../domain/segment_display/beghilos.dart';
import '../../../domain/segment_display/segment_display.dart';
import '../../../domain/stroke_codes/wasd.dart';
import '../../../domain/substitution/kenny.dart';
import '../../../domain/substitution/pokemon.dart';
import '../../../domain/teletypewriter/codec.dart';
import '../../../domain/text/character_codes.dart';
import '../../../domain/text/enclosed_areas.dart';
import '../../../domain/text/reverse.dart';
import '../../../domain/text/text.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/coords.dart';
import '../../../src/multitool.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';

/// So viele Schritte darf ein Programm hier machen. Gewöhnlicher Text ergibt
/// manchmal ein Programm, das nie endet.
const _stepLimit = 200000;

/// ID → Funktion. Jede ID aus `multiToolMembers` braucht genau einen Eintrag.
final Map<String, Decoder> multiToolDecoders = {
  'rotation': (c) => TextOutput(rotateText(c.input, c.integer('shift'))),
  'rot5': (c) => TextOutput(rot5(c.input)),
  'rot18': (c) => TextOutput(rot18(c.input)),
  'rot47': (c) => TextOutput(rot47(c.input)),
  'reverse': (c) => TextOutput(reverseText(c.input)),
  'atbash': (c) => TextOutput(_atbash(c.input)),
  'alphabet_values': (c) => _letters(c.input, c.choice('alphabet')),
  'asciivalues': (c) =>
      _readable(textOfCharacterCodes(characterCodes(c.input))),
  'romannumbers': (c) =>
      _roman(c.input, subtract: c.choice('rule') == 'subtraction'),
  'chronogram': (c) => _chronogram(c.input),
  'vanity_multitap': (c) =>
      _readable(decodePhoneKeys(c.input, phoneModels[c.choice('model')]!).text),
  'vanity_words_search': (c) => _phoneWords(c.input, c.choice('language')),
  'numeralbases': (c) => _decimal(c.input, c.integer('from')),
  'base': (c) => _base(c.input, c.choice('base')),
  'coordinate': _coordinate,
  'vigenere': (c) => _vigenere(c, VigenereVariant.repeat),
  'playfair': (c) => TextOutput(
    playfair(c.input, playfairSquare(c.key, c.choice('merge')), decrypt: true),
  ),
  'polybios': (c) => _polybios(c.input, c.key, c.choice('merge')),
  'tapir': (c) => TextOutput(ddrDecrypt(c.input, tapirCode, c.key)),
  'echo': (c) => _text(echoCipher(c.input, c.key, decrypt: true)),
  'pokemon_code': (c) => _readable(decodePokemon(c.input)),
  'keyboard_numbers': (c) => _keyboardNumbers(c.input, c.choice('keyboard')),
  'enclosedareas': (c) => TextOutput(
    [
      for (final word in c.input.split(RegExp(r'\s+')))
        if (word.isNotEmpty)
          enclosedAreas(word, closedFour: c.choice('four') == 'closed'),
    ].join(' '),
  ),
  'gccode': (c) => _text(
    c.choice('direction') == 'to_code'
        ? gcCodeOfId(c.input)
        : idOfGCCode(c.input),
  ),
  'segmentdisplay': (c) => _readable(
    decodeSegment(c.input, switch (c.choice('segments')) {
      '14' => SegmentDisplayType.fourteen,
      '16' => SegmentDisplayType.sixteen,
      _ => SegmentDisplayType.seven,
    }).text,
  ),
  'wasd': (c) => _wasd(c.input, c.choice('keys')),
  'beghilos': (c) => _readable(
    c.choice('direction') == 'to_digits'
        ? encodeBeghilos(c.input, nineToSix: false)
        : decodeBeghilos(c.input, nineToSix: false),
  ),
  'onetimepad': (c) => _vigenere(c, VigenereVariant.once),
  'kenny': (c) =>
      TextOutput(decodeKenny(c.input, ['m', 'p', 'f'], caseSensitive: true)),
  'ragbaby': (c) => TextOutput(
    ragbaby(
      c.input,
      ragbabyAlphabet(c.key, c.choice('alphabet')),
      merge: c.choice('alphabet') == '24',
      decrypt: true,
    ),
  ),
  'binary2image': (c) => _image(c.input),
  'braille': (c) =>
      _readable(decodeSimpleBraille(_cells(c.input), digits: false)),
  'bacon': (c) => _readable(
    decodeBacon(
      c.choice('signs') == '01' ? baconFromBinary(c.input) : c.input,
      full: false,
    ),
  ),
  'bcd': (c) => TextOutput(decodeBcd(c.input, c.choice('code'))),
  'baudot': (c) => _teletypewriter(c, 'baudot'),
  'ita2': (c) => _teletypewriter(c, 'ita2'),
  'keyboard_layout': (c) => TextOutput(
    convertKeyboard(c.input, c.choice('from'), c.choice('to')).text,
  ),
  'beatnik': (c) => _program(c, (run) {
    final words = readBeatnik(c.input, scrabbleSets[c.choice('version')]!);
    return interpretBeatnik(run, [for (final word in words) word.value], c.key);
  }),
  'brainfk': (c) => _program(c, (run) {
    // `null` ist Brainf**k selbst.
    final variant = brainfkVariants[c.choice('variant')];
    return interpretBrainfk(run, variant?.toBrainfk(c.input) ?? c.input, c.key);
  }),
  'chef': _chef,
  'cow': (c) => _program(c, (run) => interpretCow(run, c.input, c.key)),
  'deadfish': _deadfish,
  'hohoho': (c) => _program(
    c,
    (run) => interpretBrainfk(
      run,
      hohohoVariant.toBrainfk(c.input.replaceAll(RegExp(r'[!\s]'), '')),
      c.key,
    ),
  ),
  'karol_robot': (c) => switch (karolPicture(runKarol(c.input).cells)) {
    Ok(:final value) => value,
    Err() => null,
  },
  'malbolge': (c) => _program(
    c,
    (run) => interpretMalbolge(run, c.input, c.key, strict: false),
  ),
  'whitespace_language': (c) => _program(
    c,
    (run) => interpretWhitespace(run, readWhitespace(c.input).code, c.key),
  ),
  'atomicnumberstotext': (c) {
    final symbols = [for (final element in periodicElements) element.symbol];
    return _readable(
      c.choice('direction') == 'to_numbers'
          ? numbersOfSymbols(c.input, symbols)
          : symbolsOfNumbers(c.input, symbols),
    );
  },
};

ToolOutput? _text(Result<String> result) => switch (result) {
  Ok(:final value) => TextOutput(value),
  Err() => null,
};

/// Ohne ein einziges erkanntes, sichtbares Zeichen passt der Code nicht.
ToolOutput? _readable(String text) =>
    text.replaceAll(RegExp(r'[□\s\x00-\x1F\x7F]'), '').isEmpty
    ? null
    : TextOutput(text);

String _atbash(String input) => String.fromCharCodes([
  for (final code in removeAccents(input).toUpperCase().codeUnits)
    code >= 0x41 && code <= 0x5A ? 0x41 + 0x5A - code : code,
]);

ToolOutput? _letters(String input, String alphabet) {
  final letters = {
    for (final MapEntry(:key, :value)
        in alphabets.firstWhere((a) => a.key == alphabet).values.entries)
      value: key,
  };
  return _readable(
    [
      for (final match in RegExp('[0-9]+').allMatches(input))
        letters[int.tryParse(match[0]!)] ?? '',
    ].join(),
  );
}

ToolOutput _roman(String input, {required bool subtract}) => TextOutput(
  [
    for (final word in input.toUpperCase().split(RegExp(r'\s+')))
      if (word.replaceAll(RegExp('[^MDCLXVI]'), '') case final numeral
          when numeral.isNotEmpty)
        readRoman(numeral, subtract: subtract),
  ].join(' '),
);

ToolOutput? _chronogram(String input) {
  final sum = input
      .toUpperCase()
      .split('')
      .fold(0, (sum, letter) => sum + (romanValues[letter] ?? 0));
  return sum == 0 ? null : TextOutput('$sum');
}

/// Ein `.` steht für eine Stelle ohne Wort.
ToolOutput? _phoneWords(String input, String language) {
  final (:found, :ambiguous) = findPhoneWords(input, language);
  final text = [
    for (final (digits: _, :word, :value) in found)
      word.isEmpty
          ? '.'
          : value.isNotEmpty && 'NESW'.contains(value)
          ? ' $value '
          : value,
    // Mehrere Wörter passen: Hier endet die Suche.
    if (ambiguous.isNotEmpty)
      ' (${[for (final word in ambiguous) word.value].join('/')})',
  ].join().trim();
  return text.replaceAll('.', '').isEmpty ? null : TextOutput(text);
}

/// Zahlen, die nicht zur Basis passen, entfallen.
ToolOutput _decimal(String input, int base) => TextOutput(
  [
    for (final word in input.split(RegExp(r'\s+')))
      if (numbersInBase(word, base, 'input') case Ok(value: final numbers))
        for (final number in numbers) convertBase(number, base, 10),
  ].join(' '),
);

ToolOutput? _base(String input, String base) {
  // Fast jeder Text ergibt irgendwelche Bytes. Nur ein Bild oder richtiges
  // UTF-8 zählt.
  ToolOutput? bytes(Result<Uint8List> decoded) => switch (decoded) {
    Ok(:final value) => switch (decodedOutput(decoded)) {
      Ok(value: final BinaryOutput image) => image,
      _ => _utf8(value),
    },
    Err() => null,
  };
  return switch (base) {
    'base16' => bytes(decodeBase16(input)),
    'base32' => bytes(decodeBase32(input)),
    'base58' => _text(decodeBase58(input)),
    'base85' => bytes(decodeBase85(input)),
    'base91' => bytes(Ok(decodeBase91(input))),
    'base122' => bytes(decodeBase122(input)),
    _ => bytes(decodeBase64(input)),
  };
}

ToolOutput? _utf8(Uint8List bytes) {
  try {
    return _readable(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
}

/// [labels] sind die Zeichen für Zeilen und Spalten, zum Beispiel `ADFGX`.
/// Mit sechs Zeichen enthält das Quadrat auch die Ziffern.
ToolOutput? _polybios(String input, String labels, String merge) {
  labels = labels.isEmpty ? '12345' : labels.toUpperCase();
  final size = labels.length;
  if (size != 5 && size != 6) return null;
  return TextOutput(
    readPolybios(input, LetterSquare(size: size, merge: merge), labels, labels),
  );
}

/// In Grad und Minuten mit drei Nachkommastellen, wie beim Geocaching üblich.
ToolOutput? _coordinate(DecoderCall call) {
  final formats = call.ctx.catalogs.coordinateFormats;
  final format = formats
      .where((format) => format.key == call.choice('format'))
      .firstOrNull;
  if (format == null) return null;
  final text = call.input.trim().replaceAll(RegExp(r'\s+'), ' ');
  final point = format.parse(text, format.options(), whole: true);
  if (point == null) return null;
  final written = formats.firstWhere((format) => format.key == 'coords_dmm');
  double rounded(double degrees) => (degrees * 60000).round() / 60000;
  return TextOutput(
    written
        .format(
          Coordinate(rounded(point.latitude), rounded(point.longitude)),
          written.options(),
        )
        .replaceAll('\n', ' '),
  );
}

ToolOutput? _vigenere(DecoderCall call, VigenereVariant variant) => _text(
  vigenereText(
    variant == VigenereVariant.once
        ? toUpperCaseWithSZ(call.input)
        : call.input,
    call.key,
    variant: variant,
    firstValue: call.integer('first_value'),
    decrypt: true,
  ),
);

ToolOutput? _keyboardNumbers(String input, String keyboard) => _readable(
  symbolsToDigits(
    input,
    numberRows.firstWhere(
      (row) => row.nameKey == 'keyboard_numbers.name_$keyboard',
    ),
  ).trim(),
);

ToolOutput? _wasd(String input, String keySet) {
  final keys = [
    for (final rune in wasdKeySets[keySet]!.runes) String.fromCharCode(rune),
  ];
  final paths = wasdWords(input, keys);
  if (paths.isEmpty) return null;
  final text = [for (final path in paths) wasdDigit(path) ?? '□'].join();
  return SceneOutput(
    [for (final path in paths) wasdScene(path)],
    name: 'wasd',
    display: text,
  );
}

List<String> _cells(String input) => [
  for (final cell in input.trim().split(RegExp(r'\s+')))
    (cell.split('')..sort()).join(),
];

ToolOutput? _image(String input) {
  final signs = codeSigns(input);
  if (signs == null) return null;
  final lines = cellsFromText(
    input,
    signs: signs,
    layout: 'lines',
    count: 1,
    invert: false,
  );
  final width = lines.first.length, height = lines.length;
  if (tooManyPixels(width, height) != null) return null;
  final file = cellsPng(
    'binary.png',
    width,
    height,
    [for (final line in lines) ...line],
    const [0xFFFFFF, 0x000000],
    scale: cellScale(width, height),
    border: 10,
  );
  return BinaryOutput(file.bytes, mime: file.mime!, name: file.name);
}

ToolOutput? _teletypewriter(DecoderCall call, String code) => _readable(
  decodeTeletypewriter(
    parseTeletypewriterCodes(
      call.input,
      binary: call.choice('base') == 'binary',
    ),
    code,
  ),
);

/// Nur Programme, die bis zum Ende laufen und etwas ausgeben.
Future<ToolOutput?> _program(
  DecoderCall call,
  Future<void> Function(ProgramRun run) body,
) async => switch (await runProgram(call.ctx, body, stepLimit: _stepLimit)) {
  Ok(value: TextOutput(:final value)) => _readable(value),
  _ => null,
};

Future<ToolOutput?> _chef(DecoderCall call) async {
  final ChefBook book;
  try {
    book = readChef(call.input);
  } on ChefSyntaxError {
    return null;
  }
  return _program(
    call,
    (run) => ChefKitchen(run, book, call.key, SeededRandom(1)).cook(),
  );
}

ToolOutput? _deadfish(DecoderCall call) => switch (runDeadfish(
  call.input,
  call.choice('variant') == 'xkcd' ? 'xdkc' : 'idso',
)) {
  Ok(value: final values) when values.isNotEmpty => TextOutput(
    values.any((value) => value < 32 || value > 255)
        ? values.join(' ')
        : String.fromCharCodes(values),
  ),
  _ => null,
};
