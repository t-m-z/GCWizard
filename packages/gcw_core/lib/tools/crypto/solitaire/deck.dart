/// Solitaire (Bruce Schneier): Ein Kartenspiel erzeugt den Schlüsselstrom.
/// https://www.schneier.com/academic/solitaire/
library;

const _jokerA = 53;
const _jokerB = 54;

/// [length] Karten (1 bis 52), nachdem [key] (Buchstabenwerte 1 bis 26) das
/// Spiel gemischt hat, und das Spiel am Ende.
({List<int> stream, List<int> deck}) solitaireStream(
  List<int> key,
  int length,
) {
  var deck = [for (var card = 1; card <= 54; card++) card];
  for (final value in key) {
    deck = _countCut(_shuffle(deck), value);
  }
  final stream = <int>[];
  while (stream.length < length) {
    deck = _shuffle(deck);
    final card = deck[_count(deck.first)];
    if (card < _jokerA) stream.add(card);
  }
  return (stream: stream, deck: deck);
}

/// Beide Joker zählen 53.
int _count(int card) => card == _jokerB ? _jokerA : card;

List<int> _shuffle(List<int> deck) {
  final moved = [...deck];
  _moveDown(moved, _jokerA, 1);
  _moveDown(moved, _jokerB, 2);
  // Die Karten über dem ersten Joker mit denen unter dem zweiten tauschen.
  final a = moved.indexOf(_jokerA);
  final b = moved.indexOf(_jokerB);
  final (first, second) = a < b ? (a, b) : (b, a);
  final cut = [
    ...moved.skip(second + 1),
    ...moved.getRange(first, second + 1),
    ...moved.take(first),
  ];
  return _countCut(cut, _count(cut.last));
}

/// Nach der letzten Karte geht es unter der ersten weiter.
void _moveDown(List<int> deck, int card, int steps) {
  final position = deck.indexOf(card);
  deck.removeAt(position);
  deck.insert((position + steps - 1) % deck.length + 1, card);
}

/// Hebt [count] Karten ab und legt sie über die unterste.
List<int> _countCut(List<int> deck, int count) => [
  ...deck.getRange(count, deck.length - 1),
  ...deck.take(count),
  deck.last,
];
