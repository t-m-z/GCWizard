/// Zielcode der Deutschen Post: Striche und Lücken für Postleitzahl, Straße,
/// Hausnummer und Entgeltsicherung, von rechts nach links zu lesen.
library;

/// Zwei von fünf Stellen sind eine Lücke; ihre Werte (0, 1, 2, 4, 7) ergeben
/// zusammen die Ziffer, 11 steht für 0.
const _fiveBars = [
  '11100',
  '00111',
  '01011',
  '10011',
  '01101',
  '10101',
  '11001',
  '10001',
  '10110',
  '11010',
];

/// Die Werte 8, 4, 2, 1 der Lücken; die 7 hat ein eigenes Muster.
const _fourBars = [
  '1111',
  '1110',
  '1101',
  '1100',
  '1011',
  '1010',
  '1001',
  '0101',
  '0111',
  '0110',
];

enum PostcodePart { fee, house, street, postal, check }

/// Teile eines Codes in der Reihenfolge der Striche, je mit der Zahl der
/// Ziffern. 69 und 80 haben vorn eine Lücke und hinten zwei Striche mehr.
const postcodeFormats = <int, Map<PostcodePart, int>>{
  30: {PostcodePart.postal: 4, PostcodePart.check: 1},
  36: {PostcodePart.postal: 5, PostcodePart.check: 1},
  69: {
    PostcodePart.house: 3,
    PostcodePart.street: 3,
    PostcodePart.postal: 5,
    PostcodePart.check: 1,
  },
  80: {
    PostcodePart.fee: 2,
    PostcodePart.house: 3,
    PostcodePart.street: 3,
    PostcodePart.postal: 5,
    PostcodePart.check: 1,
  },
};

List<String> _table(PostcodePart part) =>
    part == PostcodePart.postal || part == PostcodePart.check
    ? _fiveBars
    : _fourBars;

/// Prüfziffer: ergänzt die Quersumme der Postleitzahl zum nächsten Zehner.
int postalCheckDigit(String postalCode) =>
    (10 - postalCode.codeUnits.fold(0, (sum, c) => sum + c - 48) % 10) % 10;

/// Schreibt den Code mit `|` für einen Strich und `.` für eine Lücke.
/// [values] hat je Teil genau so viele Ziffern, wie das Format verlangt.
String encodePostcode(int format, Map<PostcodePart, String> values) {
  final long = format > 36;
  final bits = [
    if (long) '0',
    for (final part in postcodeFormats[format]!.keys)
      for (final digit in values[part]!.split('').reversed)
        '${_table(part)[int.parse(digit)]}1',
    if (long) '11',
  ].join();
  return bits.replaceAll('0', '.').replaceAll('1', '|');
}

/// Eine gelesene Ziffer; [digit] ist `?`, wenn es das Muster nicht gibt.
typedef PostcodeDigit = ({PostcodePart part, String bars, String digit});

/// Ergebnis von [decodePostcode], [digits] in der Reihenfolge der Striche.
typedef DecodedPostcode = ({int format, List<PostcodeDigit> digits});

enum PostcodeError { character, length, end }

/// Liest einen Code. `0.-_` und Leerzeichen sind Lücken, `1Il|` Striche. Bei
/// den langen Codes darf vorn ein Strich fehlen oder zu viel sein.
(DecodedPostcode?, PostcodeError?) decodePostcode(String text) {
  var bits = text
      .replaceAll(RegExp(r'[\r\n]'), '')
      .replaceAll(RegExp('[-._ ]'), '0')
      .replaceAll(RegExp('[Il|]'), '1');
  if (RegExp('[^01]').hasMatch(bits)) return (null, PostcodeError.character);
  final format = switch (bits.length) {
    30 => 30,
    36 => 36,
    >= 68 && <= 70 => 69,
    >= 78 && <= 80 => 80,
    _ => null,
  };
  if (format == null) return (null, PostcodeError.length);
  final long = format > 36;
  if (!bits.endsWith(long ? '111' : '1')) return (null, PostcodeError.end);
  if (long) {
    // Der Code 80 hat gezählt 79 Stellen. Die Lücke ganz vorn zählt nicht mit.
    final length = format == 80 ? 78 : 68;
    bits = bits.padLeft(length, '1');
    bits = bits.substring(bits.length - length);
  }
  final digits = <PostcodeDigit>[];
  var position = 0;
  for (final MapEntry(key: part, value: count)
      in postcodeFormats[format]!.entries) {
    final table = _table(part);
    for (var i = 0; i < count; i++) {
      final pattern = bits.substring(position, position + table.first.length);
      final digit = table.indexOf(pattern);
      digits.add((
        part: part,
        bars: pattern.replaceAll('0', '.').replaceAll('1', '|'),
        digit: digit < 0 ? '?' : '$digit',
      ));
      // Nach jeder Ziffer trennt ein Strich.
      position += pattern.length + 1;
    }
  }
  return ((format: format, digits: digits), null);
}

/// Zahl eines Teils, `null`, wenn er im Code nicht vorkommt. Die Ziffern stehen
/// im Code von hinten nach vorn.
String? postcodeValue(List<PostcodeDigit> digits, PostcodePart part) {
  final value = [
    for (final d in digits.reversed)
      if (d.part == part) d.digit,
  ].join();
  return value.isEmpty ? null : value;
}
