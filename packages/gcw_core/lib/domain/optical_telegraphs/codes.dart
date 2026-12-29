/// Codes der Telegrafen von Pasley, Popham und Steinheil und des
/// Winkeralphabets.
///
/// Übernommen aus der alten App. Nach den Bildern der Symboltabellen berichtigt:
/// `N` bei Pasley und `7` bei Steinheil.
library;

import 'display_code.dart';

/// Pasley, 1807: zwei Arme mit den Stellungen `1` bis `7`.
/// Fred B. Wrixon, Geheimsprachen, Könemann, ISBN 978-3-8331-2562-1, Seite 450.
const _pasley = [
  (' ', ''),
  ('A', '7'),
  ('B', '1'),
  ('C', '2'),
  ('D', '3'),
  ('E', '4'),
  ('F', '5'),
  ('G', '6'),
  ('H', '1 7'),
  ('I', '2 7'),
  ('J', '3 5'),
  ('K', '3 7'),
  ('L', '4 7'),
  ('M', '5 7'),
  ('N', '6 7'),
  ('O', '1 2'),
  ('P', '1 3'),
  ('Q', '1 4'),
  ('R', '1 5'),
  ('S', '1 6'),
  ('T', '2 3'),
  ('U', '2 4'),
  ('V', '3 6'),
  ('W', '4 5'),
  ('X', '4 6'),
  ('Y', '2 5'),
  ('Z', '5 6'),
];
final pasleyCode = DisplayCode(_pasley);

/// Danach gelten Ziffern: `A` bis `I` sind 1 bis 9, `J` ist 0.
const pasleyDigitsFollow = ['2', '6'];

/// Danach gelten wieder Buchstaben.
const pasleyLettersFollow = ['3', '4'];

/// Popham, 1816: oberer Arm `1` bis `6`, unterer Arm `a` bis `f`.
/// Fred B. Wrixon, Geheimsprachen, Könemann, ISBN 978-3-8331-2562-1, Seite 450.
const _popham = [
  (' ', ''),
  ('1', '1'),
  ('2', '2'),
  ('3', '3'),
  ('4', '4'),
  ('5', '5'),
  ('6', '6'),
  ('7', '1 a'),
  ('8', '1 b'),
  ('9', '1 c'),
  ('0', '1 d'),
  ('A', 'a'),
  ('B', 'b'),
  ('C', 'c'),
  ('D', 'd'),
  ('E', 'e'),
  ('F', 'f'),
  ('G', '1 e'),
  ('H', '1 f'),
  ('I', '2 a'),
  ('J', '2 b'),
  ('K', '2 c'),
  ('L', '2 d'),
  ('M', '2 e'),
  ('N', '2 f'),
  ('O', '3 a'),
  ('P', '3 b'),
  ('Q', '3 c'),
  ('R', '3 d'),
  ('S', '3 e'),
  ('T', '3 f'),
  ('U', '4 a'),
  ('V', '4 b'),
  ('W', '4 c'),
  ('X', '4 d'),
  ('Y', '4 e'),
  ('Z', '4 f'),
];
final pophamCode = DisplayCode(_popham);

/// Steinheil, 1837: Punkte in zwei Reihen, oben `a` bis `d`, unten `e` bis `h`.
/// <https://archive.org/details/telegraphmanualc00shafrich/page/302/mode/2up>,
/// Seite 178.
const _steinheil = [
  ('A', 'b e g'),
  ('B', 'b c e h'),
  ('C', 'c e f'),
  ('CH', 'e f g h'),
  ('D', 'a f'),
  ('E', 'e'),
  ('F', 'b c e'),
  ('G', 'a b g'),
  ('H', 'a b c d'),
  ('I', 'a'),
  ('J', 'a'),
  ('K', 'c e f'),
  ('L', 'a f g'),
  ('M', 'a b c'),
  ('N', 'a b'),
  ('O', 'e f g'),
  ('P', 'a d f g'),
  ('R', 'e f'),
  ('S', 'c d e f'),
  ('SCH', 'b d e g'),
  ('T', 'b e'),
  ('U', 'a c f'),
  ('V', 'a c f'),
  ('W', 'a c f h'),
  ('Z', 'a b g h'),
  ('0', 'e f g'),
  ('1', 'b c d e'),
  ('2', 'a c d f'),
  ('3', 'a b d g'),
  ('4', 'a b c h'),
  ('5', 'a f g h'),
  ('6', 'b e g h'),
  ('7', 'c e f h'),
  ('8', 'd e f g'),
  ('9', 'a b g'),
];

/// Dieselben Zeichen, um eine bis drei Stellen nach rechts gerückt. Nur beim Lesen.
const _steinheilShifted = [
  ('A', 'c f h'),
  ('C', 'd f g'),
  ('D', 'b g'),
  ('E', 'f'),
  ('F', 'c d f'),
  ('G', 'b c h'),
  ('I', 'b'),
  ('J', 'b'),
  ('K', 'd f g'),
  ('L', 'b g h'),
  ('M', 'b c d'),
  ('N', 'b c'),
  ('O', 'f g h'),
  ('R', 'f g'),
  ('T', 'c f'),
  ('U', 'b d g'),
  ('V', 'b d g'),
  ('0', 'f g h'),
  ('9', 'b c h'),
  ('D', 'c h'),
  ('E', 'g'),
  ('I', 'c'),
  ('J', 'c'),
  ('N', 'c d'),
  ('R', 'g h'),
  ('T', 'd g'),
  ('E', 'h'),
  ('I', 'd'),
  ('J', 'd'),
];
final steinheilCode = DisplayCode(_steinheil, readOnly: _steinheilShifted);

/// Winkeralphabet: Flagge links im Bild `l1` bis `l5`, rechts `r1` bis `r5`, jeweils
/// von oben nach unten.
const _semaphore = [
  ('A', 'l4 r5'),
  ('B', 'l3 r5'),
  ('C', 'l2 r5'),
  ('D', 'l1 r5'),
  ('E', 'l5 r2'),
  ('F', 'l5 r3'),
  ('G', 'l5 r4'),
  ('H', 'l3 l4'),
  ('I', 'l2 l4'),
  ('J', 'l1 r3'),
  ('K', 'l4 r1'),
  ('L', 'l4 r2'),
  ('M', 'l4 r3'),
  ('N', 'l4 r4'),
  ('O', 'l2 l3'),
  ('P', 'l3 r1'),
  ('Q', 'l3 r2'),
  ('R', 'l3 r3'),
  ('S', 'l3 r4'),
  ('T', 'l2 r1'),
  ('U', 'l2 r2'),
  ('V', 'l1 r4'),
  ('W', 'r2 r3'),
  ('X', 'r2 r4'),
  ('Y', 'l2 r3'),
  ('Z', 'r3 r4'),
];
final semaphoreCode = DisplayCode(_semaphore);

/// Danach gelten Ziffern: `A` bis `I` sind 1 bis 9, `K` ist 0.
const semaphoreDigitsFollow = ['l1', 'r2'];

/// Danach gelten Buchstaben; unter Buchstaben ist es das `J`.
const semaphoreLettersFollow = ['l1', 'r3'];
const semaphoreRest = ['l5', 'r5'];
const semaphoreCancel = ['l2', 'r4'];
const semaphoreError = ['l2', 'l4', 'r2', 'r4'];
