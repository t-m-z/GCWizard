/// Löcher in Buchstaben und Ziffern zählen.
library;

import 'text.dart';

int enclosedAreas(String text, {required bool closedFour}) =>
    text.split('').fold(0, (sum, char) => sum + _areas(char, closedFour));

/// Buchstaben mit einem Akzent, der hier fehlt, zählen wie ohne ihn.
int _areas(String char, bool closedFour) {
  if (char == '4') return closedFour ? 1 : 0;
  if (_two.contains(char)) return 2;
  if (_one.contains(char)) return 1;
  if (_none.contains(char)) return 0;
  final plain = stripDiacritics(char);
  return plain == char
      ? 0
      : plain.split('').fold(0, (sum, c) => sum + _areas(c, closedFour));
}

const _none = '¤º';

/// Das kleine g hat nur in manchen Schriften zwei.
const _one =
    '069Œ'
    'ADOPQRÄÁÀĄÂÃÆĂĎÐÖÓÔÒÕŔŘŮÞabde'
    'gopqäáąâàãăðďđêęéëèöóôòõůþ#°§@';
const _two = '8BÅØåæø%&';
