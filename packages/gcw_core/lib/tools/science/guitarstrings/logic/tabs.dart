/// Gitarrentabulaturen lesen und schreiben, sechs Saiten in Standardstimmung.
library;

/// Ein gegriffener Ton: [string] 1 (hohes E) bis 6 (tiefes E), [fret] ab 0.
typedef Fret = ({int string, int fret});

/// Halbtöne über C der leeren Saiten 1 bis 6: E, H, G, D, A, E.
const _open = [4, 11, 7, 2, 9, 4];
const lastFret = 12;

/// So viele Töne passen auf dem Handy nebeneinander.
const _tonesPerBlock = 6;

/// Ton als Halbtöne über C, 0 bis 11.
int toneOf(Fret fret) => (_open[fret.string - 1] + fret.fret) % 12;

/// Alle Stellen bis zum [lastFret]. Bund, die den Ton [tone] ergeben.
List<Fret> fretsOf(int tone) => [
  for (var string = 1; string <= 6; string++)
    for (var fret = 0; fret <= lastFret; fret++)
      if (toneOf((string: string, fret: fret)) == tone)
        (string: string, fret: fret),
];

/// Die Töne als Tabulatur: eine Zeile je Saite, nach [_tonesPerBlock] Tönen
/// ein neuer Block.
String writeTabs(List<Fret> frets) => [
  for (var i = 0; i < frets.length; i += _tonesPerBlock)
    [
      for (var string = 1; string <= 6; string++)
        '${'EBGDAE'[string - 1]}|-${[for (final f in frets.skip(i).take(_tonesPerBlock)) (f.string == string ? '${f.fret}' : '').padRight(3, '-')].join()}',
    ].join('\n'),
].join('\n\n');

/// Liest eine Tabulatur mit sechs Zeilen je Block oder einzelne Griffe wie
/// `6-3 5-2` (Saite, Bund). `null`, wenn beides nicht passt.
List<Fret>? readTabs(String text) {
  final lines = [
    for (final line in text.split('\n'))
      if (RegExp(r'^\s*[A-Ha-h]?\s*(\|[-\d|\s]*-|[-\d\s]*--)[-\d|\s]*$')
          .hasMatch(line))
        line.trimRight(),
  ];
  if (lines.isNotEmpty)
    return lines.length % 6 == 0 ? _readBlocks(lines) : null;
  final parts = text.trim().split(RegExp(r'[\s,;]+'));
  final frets = <Fret>[];
  for (final part in parts) {
    final match = RegExp(r'^([1-6])[-:/.](\d{1,2})$').firstMatch(part);
    if (match == null || int.parse(match[2]!) > _highestFret) return null;
    frets.add((string: int.parse(match[1]!), fret: int.parse(match[2]!)));
  }
  return frets;
}

/// Mehr Bünde hat keine übliche Gitarre.
const _highestFret = 24;

List<Fret>? _readBlocks(List<String> lines) {
  final frets = <Fret>[];
  for (var i = 0; i < lines.length; i += 6) {
    final block =
        [
          for (final (row, line) in lines.skip(i).take(6).indexed)
            for (final match in RegExp(r'\d+').allMatches(line))
              (
                column: match.start,
                string: row + 1,
                fret: int.parse(match[0]!),
              ),
        ]..sort(
          (a, b) =>
              a.column != b.column ? a.column - b.column : b.string - a.string,
        );
    for (final (column: _, :string, :fret) in block) {
      if (fret > _highestFret) return null;
      frets.add((string: string, fret: fret));
    }
  }
  return frets.isEmpty ? null : frets;
}
