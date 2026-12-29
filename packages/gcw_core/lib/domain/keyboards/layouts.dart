/// Tastaturbelegungen, Zeichen für Zeichen nach der Lage der Tasten (ARC-027).
library;

/// Eine Belegung: vier Reihen von oben nach unten, ohne und mit Umschalttaste.
/// Ein Leerzeichen steht für eine Taste, die es nicht gibt oder die nichts
/// schreibt. Die vierte Reihe beginnt mit der Taste neben der linken
/// Umschalttaste, die nur europäische Tastaturen haben.
final class KeyboardLayout {
  final List<String> plain;
  final List<String> shifted;

  /// Zeichen mit AltGr, je mit der Taste (Reihe · 100 + Nummer). Nur belegt, wo
  /// die alte App sie kannte.
  final Map<String, int> altGr;
  const KeyboardLayout(this.plain, this.shifted, {this.altGr = const {}});

  /// Zeichen je Taste und Ebene.
  Map<(int, int), String> get keys => {
    for (final (level, rows) in [plain, shifted].indexed)
      for (final (row, characters) in rows.indexed)
        for (var i = 0; i < characters.length; i++)
          if (characters[i] != ' ')
            // Nur die erste Reihe hat eine Taste vor der 1.
            (row * 100 + 100 + i + (row == 0 ? 0 : 1), level): characters[i],
    for (final MapEntry(key: character, value: key) in altGr.entries)
      (key, 2): character,
  };
}

const keyboardLayouts = <String, KeyboardLayout>{
  'qwerty_us_int': KeyboardLayout(
    ['`1234567890-=', 'qwertyuiop[]', 'asdfghjkl;\'\\', ' zxcvbnm,./'],
    ['~!@#\$%^&*()_+', 'QWERTYUIOP{}', 'ASDFGHJKL:"|', ' ZXCVBNM<>?'],
  ),
  'qwertz_t1': KeyboardLayout(
    ['^1234567890ß´', 'qwertzuiopü+', 'asdfghjklöä#', '<yxcvbnm,.-'],
    ['°!"§\$%&/()=?`', 'QWERTZUIOPÜ*', 'ASDFGHJKLÖÄ\'', '>YXCVBNM;:_'],
    altGr: {
      '²': 102,
      '³': 103,
      '{': 107,
      '[': 108,
      ']': 109,
      '}': 110,
      '\\': 111,
      '@': 201,
      '€': 203,
      '~': 212,
      '|': 401,
      'µ': 408,
    },
  ),
  'fra_azerty': KeyboardLayout(
    ['@àéèê()‘’«»\'^', 'azertyuiop-+', 'qsdfghjklm/*', '<wxcvbn.,:;'],
    ['#1234567890"¨', 'AZERTYUIOP–±', 'QSDFGHJKLM\\½', '>WXCVBN?!…='],
  ),
  'dvorak': KeyboardLayout(
    ['`1234567890[]', '\',.pyfgcrl/=', 'aoeuidhtns-\\', ' ;qjkxbmwvz'],
    ['~!@#\$%^&*(){}', '"<>PYFGCRL?+', 'AOEUIDHTNS_|', ' :QJKXBMWVZ'],
  ),
  'dvorak_i1': KeyboardLayout(
    ['^1234567890+<', 'ä,.pyfgcrlq\\', 'aoeuidhtnsß-', ' öüjkxbmwvz'],
    ['°!"§\$%&/()=*>', 'Ä;:PYFGCRLQ/', 'AOEUIDHTNS?_', ' ÖÜJKXBMWVZ'],
  ),
  'dvorak_i2': KeyboardLayout(
    ['^1234567890+<', 'öüäpyfgcrlq\\', 'aoeuidhtnsß-', ' .,jkxbmwvz'],
    ['°!"§\$%&/()=*>', 'ÖÜÄPYFGCRLQ/', 'AOEUIDHTNS?_', ' :;JKXBMWVZ'],
  ),
  'dvorak_i3': KeyboardLayout(
    ['^1234567890+<', 'äöüpyfgcrlq\\', 'aoeuidhtnsß-', ' .,jkxbmwvz'],
    ['°!"§\$%&/()=*>', 'ÄÖÜPYFGCRLQ/', 'AOEUIDHTNS?_', ' :;JKXBMWVZ'],
  ),
  'dvorak_ii': KeyboardLayout(
    ['^1234567890+<', 'ü,.pyfgctz?/', 'aoeiuhdrnsl-', 'äöqjkxbmwv#'],
    ['°!"§\$%&/()=*>', 'Ü;:PYFGCTZß\\', 'AOEIUHDRNSL_', 'ÄÖQJKXBMWV\''],
    altGr: {
      '²': 102,
      '³': 103,
      '|': 105,
      '{': 107,
      '[': 108,
      ']': 109,
      '}': 110,
      '~': 111,
      '`': 112,
      '´': 212,
      '€': 303,
      '@': 403,
      'µ': 408,
    },
  ),
  'ristome': KeyboardLayout(
    ['^1234567890-´', 'qprocbtdwjö+', 'zlaniuehsfy#', '<xvgmkäüß,.'],
    ['°!"§\$%&/()=_`', 'QPROCBTDWJÖ*', 'ZLANIUEHSFY\'', '>XVGMKÄÜ?;:'],
  ),
  'neo': KeyboardLayout(
    ['^1234567890-`', 'xvlcwkhgfqß´', 'uiaeosnrtdy', ' üöäpzbm,.j'],
    ['ˇ°§ℓ»«\$€„“”—¸', 'XVLCWKHGFQẞ˜', 'UIAEOSNRTDY', ' ÜÖÄPZBM–•J'],
  ),
  'bone': KeyboardLayout(
    ['^1234567890-`', 'jduaxphlmwß´', 'ctieobnrsgq', ' fvüäöyz,.k'],
    ['ˇ°§ℓ»«\$€„“”—¸', 'JDUAXPHLMWẞ˜', 'CTIEOBNRSGQ', ' FVÜÄÖYZ–•K'],
  ),
  'colemak': KeyboardLayout(
    ['`1234567890-=', 'qwfpgjluy;[]', 'arstdhneio\'\\', ' zxcvbkm,./'],
    ['~!@#\$%^&*()_+', 'QWFPGJLUY:{}', 'ARSTDHNEIO"|', ' ZXCVBKM<>?'],
  ),
  'fra_bepo': KeyboardLayout(
    ['\$"«»()@+-/*=%', 'bépoè^vdljzw', 'auie,ctsrnmç', 'êàyx.k\'qghf'],
    ['#1234567890°`', 'BÉPOÈ!VDLJZW', 'AUIE;CTSRNMÇ', 'ÊÀYX:K?QGHF'],
  ),
};

/// Ergebnis von [convertKeyboard]: der Text und die Zeichen, die es auf einer
/// der beiden Tastaturen nicht gibt.
typedef ConvertedText = ({String text, String missing});

/// Was auf der Tastatur [to] steht, wenn man dieselben Tasten drückt wie für
/// [text] auf der Tastatur [from].
ConvertedText convertKeyboard(String text, String from, String to) {
  final target = keyboardLayouts[to]!.keys;
  final source = <String, List<(int, int)>>{};
  for (final MapEntry(:key, :value) in keyboardLayouts[from]!.keys.entries) {
    (source[value] ??= []).add(key);
  }
  final result = StringBuffer();
  final missing = <String>{};
  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    if (' \n\r\t'.contains(character)) {
      result.write(character);
      continue;
    }
    // Manche Zeichen liegen auf zwei Tasten: die erste, die drüben belegt ist.
    final converted = [
      for (final key in source[character] ?? const <(int, int)>[]) ?target[key],
    ].firstOrNull;
    if (converted == null) {
      missing.add(character);
    } else {
      result.write(converted);
    }
  }
  return (text: result.toString(), missing: missing.join(' '));
}
