import 'package:gc_wizard/tools/crypto_and_encodings/braille/logic/braille_six_dots.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/braille/logic/fakoo.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/braille/logic/six_dots_language.dart';
import 'package:gc_wizard/tools/science_and_technology/segment_display/_common/logic/segment_display.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/_common/logic/teletypewriter.dart';
import 'package:gc_wizard/utils/collection_utils.dart';
import 'package:gc_wizard/utils/constants.dart';
// https://www.pharmabraille.com/wp-content/uploads/2014/11/World-Braille-Usage-Third-Edition-1.pdf
// - English   p. 175 ff
// - French    p. 180 ff
// - German    p. 182 ff

// https://de.wikipedia.org/wiki/Brailleschrift
// https://www.pharmabraille.com/wp-content/uploads/2015/01/system_d_blindenschrift_7620.pdf

// https://en.wikipedia.org/wiki/Braille
// https://en.wikipedia.org/wiki/English_Braille
// http://www.acb.org/tennessee/braille.html
// https://www.pharmabraille.com/wp-content/uploads/2015/11/Rules-of-Unified-English-Braille-2013.pdf

// https://fr.wikipedia.org/wiki/Braille
// https://www.pharmabraille.com/wp-content/uploads/2015/01/CBFU_edition_internationale.pdf
// https://www.rnib.org.uk/sites/default/files/using_the_braille_french_code_2007_tc20909.pdf
// https://chezdom.net/wp-content/uploads/2008/07/notation_mathematique_braille2.pdf

// http://www.braille.ch/index.html#computer

// Examples
// DEU GC1WPAE Braille https://www.geocaching.com/geocache/GC1WPAE_braille
// DEU GC1N24V Code Braille https://www.geocaching.com/geocache/GC1N24V_code-braille
// NLD GC5PZ8Z Braille https://www.geocaching.com/geocache/GC5PZ8Z_braille
// USA GC5X6C8 Braille Numbers https://www.geocaching.com/geocache/GC5X6C8_braille-numbers
// USA GC7QK85 (Braille Cube)³ https://www.geocaching.com/geocache/GC7QK85_braille-cube
// DEU GC73VZK Den findet man auch blind (reloaded) https://www.geocaching.com/geocache/GC73VZK_den-findet-man-auch-blind-reloaded
// BEL GC1AGDX Braille https://www.geocaching.com/geocache/GC1AGDX_braille#
// FRA GC4QBNA Bonus Braille 4 https://www.geocaching.com/geocache/GC4QBNA_bonus-braille-4
// FRA GC4QBHW Bonus Braille 3 https://www.geocaching.com/geocache/GC4QBHW
// FRA GC4QBHK Bonus Braille 2 https://www.geocaching.com/geocache/GC4QBHK
// FRA GC4QBHC Bonus Braille 1 https://www.geocaching.com/geocache/GC4QBHC

enum BrailleLanguage { BASIC, SIMPLE, STD, DEU, ENG, FRA, EUR, FAKOO }

const Map<BrailleLanguage, CodebookConfig> BRAILLE_LANGUAGES = {
  BrailleLanguage.SIMPLE:
      CodebookConfig(title: 'braille_language_simple', subtitle: 'braille_language_simple_description'),
  BrailleLanguage.DEU: CodebookConfig(title: 'common_language_german', subtitle: 'braille_language_german_description'),
  BrailleLanguage.ENG:
      CodebookConfig(title: 'common_language_english', subtitle: 'braille_language_english_description'),
  BrailleLanguage.FRA: CodebookConfig(title: 'common_language_french', subtitle: 'braille_language_french_description'),
  BrailleLanguage.EUR: CodebookConfig(title: 'braille_language_euro', subtitle: ''),
  BrailleLanguage.FAKOO: CodebookConfig(title: 'symboltables_fakoo_title', subtitle: 'symboltables_fakoo_description'),
};

const Map<String, List<String>> _charsToSegmentsLetters = {
  ' ': [],
  'a': ['1'],
  'b': ['1', '2'],
  'c': ['1', '4'],
  'd': ['1', '4', '5'],
  'e': ['1', '5'],
  'f': ['1', '2', '4'],
  'g': ['1', '2', '4', '5'],
  'h': ['1', '2', '5'],
  'i': ['2', '4'],
  'j': ['2', '4', '5'],
  'k': ['1', '3'],
  'l': ['1', '2', '3'],
  'm': ['1', '3', '4'],
  'n': ['1', '3', '4', '5'],
  'o': ['1', '3', '5'],
  'p': ['1', '2', '3', '4'],
  'q': ['1', '2', '3', '4', '5'],
  'r': ['1', '2', '3', '5'],
  's': ['2', '3', '4'],
  't': ['2', '3', '4', '5'],
  'u': ['1', '3', '6'],
  'v': ['1', '2', '3', '6'],
  'w': ['2', '4', '5', '6'],
  'x': ['1', '3', '4', '6'],
  'y': ['1', '3', '4', '5', '6'],
  'z': ['1', '3', '5', '6'],
};

const Map<String, List<String>> _charsToSegmentsDigits = {
  '1': ['1'],
  '2': ['1', '2'],
  '3': ['1', '4'],
  '4': ['1', '4', '5'],
  '5': ['1', '5'],
  '6': ['1', '2', '4'],
  '7': ['1', '2', '4', '5'],
  '8': ['1', '2', '5'],
  '9': ['2', '4'],
  '0': ['2', '4', '5'],
};

const Map<String, List<String>> _charsToSegmentsEUR = {
  // http://fakoo.de/braille/computerbraille-text.html
  'NUL': ['3', '4', '5', '7', '8'],
  'SOH': ['1', '7', '8'],
  'STX': ['1', '2', '7', '8'],
  'ETX': ['1', '4', '7', '8'],
  'EOT': ['1', '4', '5', '7', '8'],
  'ENQ': ['1', '5', '7', '8'],
  'ACK': ['1', '2', '4', '7', '8'],
  'BEL': ['1', '2', '4', '5', '7', '8'],
  'BS': ['1', '2', '5', '7', '8'],
  'HT': ['2', '4', '7', '8'],
  'LF': ['2', '4', '5', '7', '8'],
  'VT': ['1', '3', '7', '8'],
  'FF': ['1', '2', '3', '7', '8'],
  'CR': ['1', '3', '4', '7', '8'],
  'SO': ['1', '3', '4', '5', '7', '8'],
  'SI': ['1', '3', '5', '7', '8'],
  'DLE': ['1', '2', '3', '4', '7', '8'],
  'DC1': ['1', '2', '3', '4', '5', '7', '8'],
  'DC2': ['1', '2', '3', '5', '7', '8'],
  'DC3': ['2', '3', '4', '7', '8'],
  'DC4': ['2', '3', '4', '5', '7', '8'],
  'NAK': ['1', '3', '6', '7', '8'],
  'SYN': ['1', '2', '3', '6', '7', '8'],
  'ETB': ['2', '4', '5', '6', '7', '8'],
  'CAN': ['1', '3', '4', '6', '7', '8'],
  'EM': ['1', '3', '4', '5', '6', '7', '8'],
  'SUB': ['1', '3', '5', '6', '7', '8'],
  'ESC': ['1', '2', '3', '5', '6', '7', '8'],
  'FS': ['3', '4', '7', '8'],
  'GS': ['2', '3', '4', '5', '6', '7', '8'],
  'RS': ['2', '3', '4', '6', '7', '8'],
  'US': ['4', '5', '6', '7', '8'],
  ' ': ['0'],
  '!': ['5'],
  '"': ['4'],
  '#': ['3', '4', '5', '6'],
  '\$': ['4', '6'],
  '%': ['1', '2', '3', '4', '5', '6'],
  '&': ['1', '2', '3', '4', '6'],
  "'": ['6'],
  '(': ['2', '3', '6'],
  ')': ['3', '5', '6'],
  '*': ['3', '5'],
  '+': ['2', '3', '5'],
  ',': ['2'],
  '-': ['3', '6'],
  '.': ['3'],
  '/': ['2', '5', '6'],
  '0': ['3', '4', '6'],
  '1': ['1', '6'],
  '2': ['1', '2', '6'],
  '3': ['1', '4', '6'],
  '4': ['1', '4', '5', '6'],
  '5': ['1', '5', '6'],
  '6': ['1', '2', '4', '6'],
  '7': ['1', '2', '4', '5', '6'],
  '8': ['1', '2', '5', '6'],
  '9': ['2', '4', '6'],
  ':': ['2', '5'],
  ';': ['2', '3'],
  '<': ['5', '6'],
  '=': ['2', '3', '5', '6'],
  '>': ['4', '5'],
  '?': ['2', '6'],
  '@': ['3', '4', '5', '7'],
  'A': ['1', '7'],
  'B': ['1', '2', '7'],
  'C': ['1', '4', '7'],
  'D': ['1', '4', '5', '7'],
  'E': ['1', '5', '7'],
  'F': ['1', '2', '4', '7'],
  'G': ['1', '2', '4', '5', '7'],
  'H': ['1', '2', '5', '7'],
  'I': ['2', '4', '7'],
  'J': ['2', '4', '5', '7'],
  'K': ['1', '3', '7'],
  'L': ['1', '2', '3', '7'],
  'M': ['1', '3', '4', '7'],
  'N': ['1', '3', '4', '5', '7'],
  'O': ['1', '3', '5', '7'],
  'P': ['1', '2', '3', '4', '7'],
  'Q': ['1', '2', '3', '4', '5', '7'],
  'R': ['1', '2', '3', '5', '7'],
  'S': ['2', '3', '4', '7'],
  'T': ['2', '3', '4', '5', '7'],
  'U': ['1', '3', '6', '7'],
  'V': ['1', '2', '3', '6', '7'],
  'W': ['2', '4', '5', '6', '7'],
  'X': ['1', '3', '4', '6', '7'],
  'Y': ['1', '3', '4', '5', '6', '7'],
  'Z': ['1', '3', '5', '6', '7'],
  '[': ['1', '2', '3', '5', '6', '7'],
  '\\': ['3', '4', '7'],
  ']': ['2', '3', '4', '5', '6', '7'],
  '^': ['2', '3', '4', '6', '7'],
  '_': ['4', '5', '6', '7'],
  '`': ['3', '4', '5'],
  'a': ['1'],
  'b': ['1', '2'],
  'c': ['1', '4'],
  'd': ['1', '4', '5'],
  'e': ['1', '5'],
  'f': ['1', '2', '4'],
  'g': ['1', '2', '4', '5'],
  'h': ['1', '2', '5'],
  'i': ['2', '4'],
  'j': ['2', '4', '5'],
  'k': ['1', '3'],
  'l': ['1', '2', '3'],
  'm': ['1', '3', '4'],
  'n': ['1', '3', '4', '5'],
  'o': ['1', '3', '5'],
  'p': ['1', '2', '3', '4'],
  'q': ['1', '2', '3', '4', '5'],
  'r': ['1', '2', '3', '5'],
  's': ['2', '3', '4'],
  't': ['2', '3', '4', '5'],
  'u': ['1', '3', '6'],
  'v': ['1', '2', '3', '6'],
  'w': ['2', '4', '5', '6'],
  'x': ['1', '3', '4', '6'],
  'y': ['1', '3', '4', '5', '6'],
  'z': ['1', '3', '5', '6'],
  '{': ['1', '2', '3', '5', '6'],
  '|': ['3', '4'],
  '}': ['2', '3', '4', '5', '6'],
  '~': ['2', '3', '4', '6'],
  'DEL': ['4', '5', '6'],
  '€': ['4', '5', '7'],
  'HOP': ['8'],
  '‚': ['3', '6', '7', '8'],
  'ƒ': ['7', '8'],
  '„': ['1', '2', '3', '4', '5', '6', '7'],
  '…': ['1', '2', '3', '4', '5', '6', '8'],
  '†': ['1', '2', '4', '8'],
  '‡': ['1', '2', '4', '5', '8'],
  'ˆ': ['3', '7', '8'],
  '‰': ['2', '4', '8'],
  'Š': ['6', '7', '8'],
  '‹': ['2', '7'],
  'Œ': ['2', '3', '7'],
  'RI': ['2', '5', '7'],
  'Ž': ['1', '2', '5', '6', '7'],
  'SS3': ['1', '2', '4', '6', '7'],
  'DCS': ['1', '2', '4', '6', '7', '8'],
  '‘': ['2', '3', '5', '6', '7'],
  '’': ['2', '3', '6', '7'],
  '“': ['1', '3', '8'],
  '”': ['1', '2', '3', '8'],
  '•': ['2', '7', '8'],
  '–': ['2', '3', '7', '8'],
  '—': ['1', '3', '5', '6', '8'],
  'SOS': ['2', '5', '7', '8'],
  '™': ['1', '2', '4', '5', '6', '7', '8'],
  'š': ['2', '6', '7', '8'],
  '›': ['1', '2', '3', '4', '5', '8'],
  'œ': ['6', '7'],
  'OSC': ['1', '2', '4', '5', '6', '7'],
  'ž': ['2', '3', '5', '6', '7', '8'],
  'Ÿ': ['1', '2', '3', '4', '5', '6', '7', '8'],
  ' ': ['7'],
  '¡': ['3', '6', '7'],
  '¢': ['5', '8'],
  '£': ['4', '6', '7'],
  '¤': ['4', '6', '7', '8'],
  '¥': ['4', '6', '8'],
  '¦': ['1', '5', '8'],
  '§': ['3', '5', '7'],
  '¨': ['4', '8'],
  '©': ['1', '2', '3', '4', '6', '8'],
  'ª': ['1', '2', '5', '8'],
  '«': ['5', '6', '7', '8'],
  '¬': ['2', '5', '6', '7', '8'],
  //'': [],
  '®': ['1', '2', '3', '5', '8'],
  '¯': ['4', '5', '8'],
  '°': ['4', '5', '6', '8'],
  '±': ['2', '3', '5', '7', '8'],
  '²': ['1', '2', '8'],
  '³': ['1', '4', '8'],
  '´': ['5', '6', '8'],
  'µ': ['1', '3', '4', '8'],
  '¶': ['1', '4', '5', '8'],
  '·': ['3', '7'],
  '¸': ['6', '8'],
  '¹': ['1', '8'],
  'º': ['2', '4', '5', '8'],
  '»': ['4', '5', '7', '8'],
  '¼': ['1', '3', '6', '8'],
  '½': ['1', '2', '3', '6', '8'],
  '¾': ['1', '3', '4', '6', '8'],
  '¿': ['3', '8'],
  'À': ['2', '3', '6', '7', '8'],
  'Á': ['2', '8'],
  'Â': ['1', '6', '7'],
  'Ã': ['3', '4', '6', '7'],
  'Ä': ['5', '6', '7'],
  'Å': ['3', '4', '5', '6', '7'],
  'Æ': ['4', '7'],
  'Ç': ['1', '2', '3', '4', '6', '7'],
  'È': ['3', '5', '7', '8'],
  'É': ['2', '3', '8'],
  'Ê': ['1', '2', '6', '7'],
  'Ë': ['2', '3', '5', '8'],
  'Ì': ['5', '7'],
  'Í': ['2', '5', '8'],
  'Î': ['1', '4', '6', '7'],
  'Ï': ['2', '3', '5', '6', '8'],
  'Ð': ['3', '5', '6', '7'],
  'Ñ': ['2', '5', '6', '7'],
  'Ò': ['5', '7', '8'],
  'Ó': ['2', '5', '6', '8'],
  'Ô': ['1', '4', '5', '6', '7'],
  'Õ': ['2', '6', '7'],
  'Ö': ['3', '5', '8'],
  '×': ['2', '3', '4', '8'],
  'Ø': ['2', '4', '6', '7'],
  'Ù': ['3', '5', '6', '7', '8'],
  'Ú': ['2', '6', '8'],
  'Û': ['1', '5', '6', '7'],
  'Ü': ['2', '3', '6', '8'],
  'Ý': ['3', '5', '6', '8'],
  'Þ': ['2', '3', '5', '7'],
  'ß': ['3', '4', '5', '6', '8'],
  'à': ['1', '2', '3', '5', '6', '8'],
  'á': ['1', '6', '8'],
  'â': ['1', '6', '7', '8'],
  'ã': ['3', '4', '6', '7', '8'],
  'ä': ['3', '4', '5', '8'],
  'å': ['3', '4', '5', '6', '7', '8'],
  'æ': ['4', '7', '8'],
  'ç': ['1', '2', '3', '4', '6', '7', '8'],
  'è': ['2', '3', '4', '6', '8'],
  'é': ['1', '2', '6', '8'],
  'ê': ['1', '2', '6', '7', '8'],
  'ë': ['1', '2', '4', '6', '8'],
  'ì': ['3', '4', '8'],
  'í': ['1', '4', '6', '8'],
  'î': ['1', '4', '6', '7', '8'],
  'ï': ['1', '2', '4', '5', '6', '8'],
  'ð': ['2', '3', '4', '5', '8'],
  'ñ': ['1', '3', '4', '5', '8'],
  'ò': ['3', '4', '6', '8'],
  'ó': ['1', '4', '5', '6', '8'],
  'ô': ['1', '4', '5', '6', '7', '8'],
  'õ': ['1', '3', '5', '8'],
  'ö': ['2', '4', '6', '8'],
  '÷': ['1', '2', '5', '6', '7', '8'],
  'ø': ['2', '4', '6', '7', '8'],
  'ù': ['2', '3', '4', '5', '6', '8'],
  'ú': ['1', '5', '6', '8'],
  'û': ['1', '5', '6', '7', '8'],
  'ü': ['1', '2', '5', '6', '8'],
  'ý': ['2', '4', '5', '6', '8'],
  'þ': ['1', '2', '3', '4', '8'],
  'ÿ': ['1', '3', '4', '5', '6', '8'],
};

const Map<String, String> _LetterToDigit = {
  'a': '1',
  'b': '2',
  'c': '3',
  'd': '4',
  'e': '5',
  'f': '6',
  'g': '7',
  'h': '8',
  'i': '9',
  'j': '0',
};

Segments _encodeBrailleSIMPLE(String input) {
  List<String> inputs = input.split('');
  var result = Segments.Empty();

  Map<String, List<String>> _charsToSegments = <String, List<String>>{};
  _charsToSegments.addAll(_charsToSegmentsLetters);
  _charsToSegments.addAll(_charsToSegmentsDigits);

  for (int i = 0; i < inputs.length; i++) {
    if (_charsToSegments[inputs[i].toLowerCase()] != null) {
      result.addSegment(_charsToSegments[inputs[i].toLowerCase()]);
    }
  }
  return result;
}

Segments _encodeSixDots(String input, SixDotsLanguage language) =>
    Segments(displays: encodeSixDots(input, language).map((cell) => cell.split('')).toList());

Segments _encodeBrailleEUR(String input) {
  List<String> inputs = input.split('');
  var result = Segments.Empty();

  for (int i = 0; i < inputs.length; i++) {
    if (_charsToSegmentsEUR[inputs[i]] != null) result.addSegment(_charsToSegmentsEUR[inputs[i]]);
  }
  return result;
}

Segments encodeBraille(String input, BrailleLanguage language) {
  switch (language) {
    case BrailleLanguage.SIMPLE:
      return _encodeBrailleSIMPLE(input);
    case BrailleLanguage.DEU:
      return _encodeSixDots(input, germanBraille);
    case BrailleLanguage.ENG:
      return _encodeSixDots(input, englishBraille);
    case BrailleLanguage.FRA:
      return _encodeSixDots(input, frenchBraille);
    case BrailleLanguage.EUR:
      return _encodeBrailleEUR(input);
    case BrailleLanguage.FAKOO:
      return encodeFakoo(input);
    default:
      return Segments.Empty();
  }
}

SegmentsChars _decodeBrailleBASIC(List<String> inputs, bool letters) {
  var displays = <List<String>>[];
  var _segmentsToCharsBASICBraille = switchMapKeyValue(_charsToSegmentsLetters);

  List<String> text = inputs.map((input) {
    var char = '';
    var charH = '';
    var display = <String>[];
    input.split('').forEach((element) {
      display.add(element);
    });

    if (_segmentsToCharsBASICBraille
            .map((key, value) => MapEntry(key.join(), value.toString()))[input.split('').join()] ==
        null) {
      char += UNKNOWN_ELEMENT;
    } else {
      charH = _segmentsToCharsBASICBraille
              .map((key, value) => MapEntry(key.join(), value.toString()))[input.split('').join()] ??
          '';
      if (letters) {
        char += charH;
      } else // digits
      if (_LetterToDigit[charH] == null) {
        char += UNKNOWN_ELEMENT;
      } else if (_LetterToDigit[charH] == null) {
        char += UNKNOWN_ELEMENT;
      } else {
        char += (_LetterToDigit[charH] ?? UNKNOWN_ELEMENT);
      }
    }

    displays.add(display);

    return char;
  }).toList();

  return SegmentsChars(displays: displays, chars: text);
}

SegmentsChars _sixDotsChars(List<String> inputs, String text) =>
    SegmentsChars(displays: inputs.map((input) => input.split('')).toList(), chars: text.split(''));

SegmentsChars _decodeBrailleEUR(List<String> inputs) {
  var displays = <List<String>>[];
  List<String> text = inputs.map((input) {
    if (input == '') input = '0';
    var display = <String>[];
    var char = '';

    input.split('').forEach((element) {
      display.add(element);
    });

    if (switchMapKeyValue(_charsToSegmentsEUR)
            .map((key, value) => MapEntry(key.join(), value.toString()))[input.split('').join()] ==
        null) {
      char += UNKNOWN_ELEMENT;
    } else {
      char += (switchMapKeyValue(_charsToSegmentsEUR)
                  .map((key, value) => MapEntry(key.join(), value.toString()))[input.split('').join()] ?? '');
    }
    displays.add(display);

    return char;
  }).toList();
  return SegmentsChars(displays: displays, chars: text);
}

List<String> _sanitizeDecodeInput(List<String> input, BrailleLanguage language) {
  RegExp pattern;
  switch (language) {
    case BrailleLanguage.EUR:
      pattern = RegExp(r'[^1-8]');
    case BrailleLanguage.FAKOO:
      pattern = RegExp(r'[^1-9]');
    default:
      pattern = RegExp(r'[^1-6]');
  }

  return input.map((code) {
    var chars = code.replaceAll(pattern, '').split('').toList();
    chars.sort();
    return chars.join();
  }).toList();
}

SegmentsChars decodeBraille(List<String>? input, BrailleLanguage language, bool letters) {
  if (input == null || input.isEmpty) return SegmentsChars(displays: [], chars: []);

  input = _sanitizeDecodeInput(input, language);

  switch (language) {
    case BrailleLanguage.BASIC:
      return _decodeBrailleBASIC(input, letters);
    case BrailleLanguage.SIMPLE:
      return _sixDotsChars(input, decodeMixedBraille(input).toUpperCase());
    case BrailleLanguage.DEU:
      return _sixDotsChars(input, decodeSixDots(input, germanBraille));
    case BrailleLanguage.ENG:
      return _sixDotsChars(input, decodeSixDots(input, englishBraille));
    case BrailleLanguage.FRA:
      return _sixDotsChars(input, decodeSixDots(input, frenchBraille));
    case BrailleLanguage.EUR:
      return _decodeBrailleEUR(input);
    case BrailleLanguage.FAKOO:
      return decodeFakoo(input);
    default:
      return SegmentsChars(displays: [], chars: []);
  }
}
