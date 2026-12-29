part of 'package:gc_wizard/tools/crypto_and_encodings/numeral_words/_common/logic/numeral_words.dart';

OutputConvertToNumber _decodeNavi(String element) {
  int? number = _readNaviWord(_foldNumeralWord(element).trim().replaceAll(RegExp(r'\s+'), ' '));
  if (number == null) {
    return OutputConvertToNumber(number: 0, numbersystem: '', title: '', error: 'numeralwords_converter_error_navi');
  }
  return OutputConvertToNumber(
      number: number,
      numbersystem: number.toRadixString(8),
      title: 'common_numeralbase_octenary',
      error: '');
}

int? _readNaviWord(String text) {
  int single = _naviWords.indexWhere((word) => _foldNumeralWord(word) == text);
  return single >= 0 ? single : _readNavi(text);
}

const _naviWords = [
  'kew',
  "'aw",
  'mune',
  'pxey',
  'tsìng',
  'mrr',
  'pukap',
  'kinä',
];
const _naviPrefixes = ['', '', 'me', 'pxe', 'tsì', 'mrr', 'pu', 'ki'];
const _naviEndings = ['', 'aw', 'mun', 'pey', 'sìng', 'mrr', 'fu', 'hin'];

/// Das `m` und das `l` am Ende eines Teils fallen vor Konsonanten weg.
final _naviNumber = () {
  final prefix = '(${_naviPrefixes.skip(2).map(_foldNumeralWord).join('|')})?';
  final ending = _naviEndings.skip(1).map(_foldNumeralWord).join('|');
  return RegExp(
    '^(?:$prefix(zazam?))?(?:$prefix(vozam?))?'
    '(?:$prefix(zam?))?(?:$prefix(vol?))?($ending)?\$',
  );
}();

int? _readNavi(String text) {
  final match = _naviNumber.firstMatch(text);
  if (match == null || text.isEmpty) return null;
  // Endungen wie „fu“ sind allein keine Zahl.
  if ([2, 4, 6, 8].every((group) => match[group] == null)) return null;
  // „za“ und „vo“ allein auch nicht.
  if (RegExp(r'(^|[^z])(za|vo|zaza|voza)$').hasMatch(text)) return null;
  var number = 0;
  for (var i = 1; i <= 7; i += 2) {
    final digit = match[i + 1] == null
        ? 0
        : match[i] == null
        ? 1
        : _naviPrefixes.indexWhere((p) => _foldNumeralWord(p) == match[i]);
    number = number * 8 + digit;
  }
  final ending = match[9] == null
      ? 0
      : _naviEndings.indexWhere((e) => _foldNumeralWord(e) == match[9]);
  return number * 8 + ending;
}


OutputConvertToNumeralWord _encodeNavi(int currentNumber) {
  String numeralWord = '';
  String octal = '';
  if (0 <= currentNumber && currentNumber <= 7) {
    switch (currentNumber) {
      case 0:
        numeralWord = 'kew';
        break;
      case 1:
        numeralWord = "'aw";
        break;
      case 2:
        numeralWord = 'mune';
        break;
      case 3:
        numeralWord = 'pxey';
        break;
      case 4:
        numeralWord = 'tsìng';
        break;
      case 5:
        numeralWord = 'mrr';
        break;
      case 6:
        numeralWord = 'pukap';
        break;
      case 7:
        numeralWord = 'kinä';
        break;
    }
  } else {
    octal = convertBase(currentNumber.toString(), 10, 8);
    while (octal.length < 5) {
      octal = '0' + octal;
    }
    switch (octal[0]) {
      //  4096
      case '0':
        numeralWord = '';
        break;
      case '1':
        numeralWord = 'zazam';
        break;
      case '2':
        numeralWord = 'mezazam';
        break;
      case '3':
        numeralWord = 'pxezazam';
        break;
      case '4':
        numeralWord = 'tsìzazam';
        break;
      case '5':
        numeralWord = 'mrrzazam';
        break;
      case '6':
        numeralWord = 'puzazam';
        break;
      case '7':
        numeralWord = 'kizazam';
        break;
    }
    switch (octal[1]) {
      // 512
      case '0':
        numeralWord = numeralWord + '';
        break;
      case '1':
        numeralWord = numeralWord + 'vozam';
        break;
      case '2':
        numeralWord = numeralWord + 'mevozam';
        break;
      case '3':
        numeralWord = numeralWord + 'pxevozam';
        break;
      case '4':
        numeralWord = numeralWord + 'tsìvozam';
        break;
      case '5':
        numeralWord = numeralWord + 'mrrvozam';
        break;
      case '6':
        numeralWord = numeralWord + 'puvozam';
        break;
      case '7':
        numeralWord = numeralWord + 'kivozam';
        break;
    }
    switch (octal[2]) {
      // 64
      case '0':
        numeralWord = numeralWord + '';
        break;
      case '1':
        numeralWord = numeralWord + 'zam';
        break;
      case '2':
        numeralWord = numeralWord + 'mezam';
        break;
      case '3':
        numeralWord = numeralWord + 'pxezam';
        break;
      case '4':
        numeralWord = numeralWord + 'tsìzam';
        break;
      case '5':
        numeralWord = numeralWord + 'mrrzam';
        break;
      case '6':
        numeralWord = numeralWord + 'puzam';
        break;
      case '7':
        numeralWord = numeralWord + 'kizam';
        break;
    }
    if (octal[4] == '0') {
      switch (octal[3]) {
        // 8
        case '0':
          numeralWord = numeralWord + '';
          break;
        case '1':
          numeralWord = numeralWord + 'vol';
          break;
        case '2':
          numeralWord = numeralWord + 'mevol';
          break;
        case '3':
          numeralWord = numeralWord + 'pxevol';
          break;
        case '4':
          numeralWord = numeralWord + 'tsìvol';
          break;
        case '5':
          numeralWord = numeralWord + 'mrrvol';
          break;
        case '6':
          numeralWord = numeralWord + 'puvol';
          break;
        case '7':
          numeralWord = numeralWord + 'kivol';
          break;
      }
    } else {
      switch (octal[3]) {
        // 8
        case '0':
          numeralWord = numeralWord + '';
          break;
        case '1':
          numeralWord = numeralWord + 'vo';
          break;
        case '2':
          numeralWord = numeralWord + 'mevo';
          break;
        case '3':
          numeralWord = numeralWord + 'pxevo';
          break;
        case '4':
          numeralWord = numeralWord + 'tsìvo';
          break;
        case '5':
          numeralWord = numeralWord + 'mrrvo';
          break;
        case '6':
          numeralWord = numeralWord + 'puvo';
          break;
        case '7':
          numeralWord = numeralWord + 'kivo';
          break;
      }
    }
    switch (octal[4]) {
      // 1
      case '0':
        numeralWord = numeralWord + '';
        break;
      case '1':
        numeralWord = numeralWord + 'aw';
        break;
      case '2':
        numeralWord = numeralWord + 'mun';
        break;
      case '3':
        numeralWord = numeralWord + 'pey';
        break;
      case '4':
        numeralWord = numeralWord + 'sìng';
        break;
      case '5':
        numeralWord = numeralWord + 'mrr';
        break;
      case '6':
        numeralWord = numeralWord + 'fu';
        break;
      case '7':
        numeralWord = numeralWord + 'hin';
        break;
    }
  }
  // normalize - Hinweis: Das m von zam fällt weg, wenn der Rest mit einem Konsonant beginnt.
  numeralWord = numeralWord
      .replaceAll('zamk', 'zak')
      .replaceAll('zamp', 'zap')
      .replaceAll('zams', 'zas')
      .replaceAll('zamt', 'zat')
      .replaceAll('zamv', 'zav')
      .replaceAll('zamm', 'zam');

  // normalize - inweis: Das l von vol fällt weg, wenn der Rest mit einem Konsonant beginnt.
  numeralWord = numeralWord
      .replaceAll('volk', 'vok')
      .replaceAll('volp', 'vop')
      .replaceAll('volt', 'vot')
      .replaceAll('volm', 'vom')
      .replaceAll('voaw', 'volaw');

  return OutputConvertToNumeralWord(
      numeralWord: numeralWord,
      targetNumberSystem: convertBase(currentNumber.toString(), 10, 8),
      title: 'common_numeralbase_octenary',
      errorMessage: '');
}

bool _isNavi(String element) {
  element = element
  //.replaceAll('zam', 'zamm')
      .replaceAll('zak', 'zamk')
      .replaceAll('zap', 'zamp')
      .replaceAll('zamr', 'zammr')
      .replaceAll('zas', 'zams')
      .replaceAll('zat', 'zamt')
      .replaceAll('zav', 'zamv')
      .replaceAll('zamu', 'zammu')
      .replaceAll('zame', 'zamme');
  if (element.endsWith('mm')) {
    element = element.substring(0, element.length - 1);
  }
  element = element
      .replaceAll('vok', 'volk')
      .replaceAll('vom', 'volm')
      .replaceAll('vop', 'volp')
      .replaceAll('vot', 'volt')
      .replaceAll('voz', 'volz')
      .replaceAll('volaw', 'volaw');

  element = element
      .replaceAll('mezazam', '')
      .replaceAll('pxezazam', '')
      .replaceAll('tsizazam', '')
      .replaceAll('mrrzazam', '')
      .replaceAll('puzazam', '')
      .replaceAll('kizazam', '')
      .replaceAll('zazam', '')
      .replaceAll('mevozam', '')
      .replaceAll('pxevozam', '')
      .replaceAll('tsivozam', '')
      .replaceAll('mrrvozam', '')
      .replaceAll('puvozam', '')
      .replaceAll('kivozam', '')
      .replaceAll('vozam', '')
      .replaceAll('mezam', '')
      .replaceAll('pxezam', '')
      .replaceAll('tsizam', '')
      .replaceAll('mrrzam', '')
      .replaceAll('puzam', '')
      .replaceAll('kizam', '')
      .replaceAll('zam', '')
      .replaceAll('mevol', '')
      .replaceAll('pxevol', '')
      .replaceAll('tsivol', '')
      .replaceAll('mrrvol', '')
      .replaceAll('puvol', '')
      .replaceAll('kivol', '')
      .replaceAll('vol', '')
      .replaceAll('mevo', '')
      .replaceAll('pxevo', '')
      .replaceAll('tsivo', '')
      .replaceAll('mrrvo', '')
      .replaceAll('puvo', '')
      .replaceAll('kivo', '')
      .replaceAll('vo', '')
      .replaceAll('kew', '')
      .replaceAll('aw', '')
      .replaceAll('mune', '')
      .replaceAll('mun', '')
      .replaceAll('mrr', '')
      .replaceAll('peysing', '')
      .replaceAll('pxey', '')
      .replaceAll('pey', '')
      .replaceAll('fu', '')
      .replaceAll('hin', '')
      .replaceAll('tsing', '')
      .replaceAll('pukap', '')
      .replaceAll('kinae', '')
      .replaceAll('sing', '')
      .replaceAll('za', '')
      .replaceAll('ki', '');
  return (element.isEmpty);
}