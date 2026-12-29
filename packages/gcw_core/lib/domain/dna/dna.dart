/// Aminosäuren und ihre Codons, der Standardcode (ARC-027).
library;

import '../../src/output.dart';

typedef AminoAcid = ({
  String nameKey,

  /// Abkürzung mit einem und mit drei Buchstaben.
  String letter,
  String symbol,

  /// Das erste Codon steht beim Verschlüsseln.
  List<String> codons,
});

const aminoStop = '<STOP>';
const aminoStart = '<START>';

const stopCodons = ['UAA', 'UAG', 'UGA'];

const List<AminoAcid> aminoAcids = [
  (
    nameKey: 'dna.phenylalanine',
    letter: 'F',
    symbol: 'Phe',
    codons: ['UUC', 'UUU'],
  ),
  (
    nameKey: 'dna.leucine',
    letter: 'L',
    symbol: 'Leu',
    codons: ['UUA', 'UUG', 'CUU', 'CUC', 'CUA', 'CUG'],
  ),
  (
    nameKey: 'dna.serine',
    letter: 'S',
    symbol: 'Ser',
    codons: ['UCU', 'UCC', 'UCA', 'UCG', 'AGU', 'AGC'],
  ),
  (nameKey: 'dna.tyrosine', letter: 'Y', symbol: 'Tyr', codons: ['UAC', 'UAU']),
  (nameKey: 'dna.cysteine', letter: 'C', symbol: 'Cys', codons: ['UGU', 'UGC']),
  (nameKey: 'dna.tryptophan', letter: 'W', symbol: 'Trp', codons: ['UGG']),
  (
    nameKey: 'dna.proline',
    letter: 'P',
    symbol: 'Pro',
    codons: ['CCA', 'CCG', 'CCC', 'CCU'],
  ),
  (
    nameKey: 'dna.histidine',
    letter: 'H',
    symbol: 'His',
    codons: ['CAU', 'CAC'],
  ),
  (
    nameKey: 'dna.glutamine',
    letter: 'Q',
    symbol: 'Gln',
    codons: ['CAA', 'CAG'],
  ),
  (
    nameKey: 'dna.arginine',
    letter: 'R',
    symbol: 'Arg',
    codons: ['CGA', 'CGC', 'CGG', 'CGU', 'AGG', 'AGA'],
  ),
  (
    nameKey: 'dna.isoleucine',
    letter: 'I',
    symbol: 'Ile',
    codons: ['AUU', 'AUC', 'AUA'],
  ),
  (nameKey: 'dna.methionine', letter: 'M', symbol: 'Met', codons: ['AUG']),
  (
    nameKey: 'dna.threonine',
    letter: 'T',
    symbol: 'Thr',
    codons: ['ACU', 'ACA', 'ACC', 'ACG'],
  ),
  (
    nameKey: 'dna.asparagine',
    letter: 'N',
    symbol: 'Asn',
    codons: ['AAU', 'AAC'],
  ),
  (nameKey: 'dna.lysine', letter: 'K', symbol: 'Lys', codons: ['AAA', 'AAG']),
  (
    nameKey: 'dna.valine',
    letter: 'V',
    symbol: 'Val',
    codons: ['GUA', 'GUC', 'GUU', 'GUG'],
  ),
  (
    nameKey: 'dna.alanine',
    letter: 'A',
    symbol: 'Ala',
    codons: ['GCU', 'GCG', 'GCC', 'GCA'],
  ),
  (
    nameKey: 'dna.asparticacid',
    letter: 'D',
    symbol: 'Asp',
    codons: ['GAU', 'GAC'],
  ),
  (
    nameKey: 'dna.glutamicacid',
    letter: 'E',
    symbol: 'Glu',
    codons: ['GAA', 'GAG'],
  ),
  (
    nameKey: 'dna.glycine',
    letter: 'G',
    symbol: 'Gly',
    codons: ['GGU', 'GGG', 'GGA', 'GGC'],
  ),
];

final _byLetter = {for (final acid in aminoAcids) acid.letter: acid};
final _bySymbol = {
  for (final acid in aminoAcids) acid.symbol.toUpperCase(): acid.letter,
};
final _byCodon = {
  for (final acid in aminoAcids)
    for (final codon in acid.codons) codon: acid.letter,
  for (final codon in stopCodons) codon: aminoStop,
};

/// [text] mit einem Kürzel je Buchstabe. `unknown` sind die Buchstaben, für die
/// es keine Aminosäure gibt; im Ergebnis fehlen sie.
({String text, Set<String> unknown}) writeAminoAcids(
  String text,
  String Function(AminoAcid acid) write,
) {
  final out = StringBuffer();
  final unknown = <String>{};
  for (final char in text.toUpperCase().split('')) {
    if (_byLetter[char] case final acid?) {
      out.write(write(acid));
    } else if (char.trim().isNotEmpty) {
      unknown.add(char);
    }
  }
  return (text: '$out', unknown: unknown);
}

/// Liest Codons aus DNA oder mRNA. T und U gelten gleich, andere Zeichen
/// zählen nicht. Reste unter drei Basen fallen weg.
String readCodons(String input) {
  final bases = input
      .toUpperCase()
      .replaceAll('T', 'U')
      .replaceAll(RegExp('[^AUCG]'), '');
  return [
    for (var i = 0; i + 3 <= bases.length; i += 3)
      _byCodon[bases.substring(i, i + 3)]!,
  ].join();
}

/// Liest Kürzel mit drei Buchstaben. Was dazwischen steht, zählt nicht.
String readAminoSymbols(String input) {
  final text = input.toUpperCase();
  final out = StringBuffer();
  for (var i = 0; i + 3 <= text.length;) {
    final letter = _bySymbol[text.substring(i, i + 3)];
    if (letter != null) out.write(letter);
    i += letter == null ? 1 : 3;
  }
  return '$out';
}

/// Ausgabe zu [writeAminoAcids].
ToolOutput aminoAcidsOutput(({String text, Set<String> unknown}) result) =>
    result.unknown.isEmpty
    ? TextOutput(result.text)
    : SectionsOutput([
        (labelKey: 'result', output: TextOutput(result.text)),
        (labelKey: 'dna.unknown', output: TextOutput(result.unknown.join(' '))),
      ]);

/// Ausgabe eines gelesenen Texts: Methionin ist zugleich das Startsignal.
ToolOutput aminoTextOutput(String text) => text.contains('M')
    ? SectionsOutput([
        (labelKey: 'result', output: TextOutput(text)),
        (
          labelKey: 'dna.start_variant',
          output: TextOutput(text.replaceAll('M', aminoStart)),
        ),
      ])
    : TextOutput(text);
