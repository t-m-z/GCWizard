/// Zahlen einer Folge als Tabelle: Position und Zahl.
library;

import '../../src/output.dart';
import '../../src/sequence_family.dart';

TableOutput sequenceTable(List<SequenceItem> items) => TableOutput(
  const ['numbersequence.position', 'numbersequence.number'],
  [
    for (final item in items) ['${item.position}', '${item.value}'],
  ],
);
