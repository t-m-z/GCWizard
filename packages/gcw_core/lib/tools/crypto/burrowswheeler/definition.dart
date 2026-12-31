/// Burrows-Wheeler-Transformation: Metadaten (TOOL-002). Der Index sagt, welche
/// Zeile der Tabelle den Text enthält: als Nummer oder als Zeichen im Ergebnis.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Der Index ist eine Nummer neben dem Ergebnis.
const burrowsWheelerNumber = 'number';

/// Der Index ist ein Zeichen, das im Ergebnis steht.
const burrowsWheelerSymbol = 'symbol';

const burrowsWheelerDefinition = ToolDefinition(
  id: 'burrowswheeler',
  aliases: [ToolAlias('BurrowsWheeler_burrowswheeler')],
  titleKey: 'tool.burrowswheeler',
  descriptionKey: 'burrowswheeler.description',
  exampleKey: 'burrowswheeler.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'burrowswheeler.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'index_type',
      'burrowswheeler.index_type',
      ChoiceFieldKind([
        Choice(burrowsWheelerNumber, 'burrowswheeler.index_type.number'),
        Choice(burrowsWheelerSymbol, 'burrowswheeler.index_type.symbol'),
      ]),
      defaultValue: burrowsWheelerNumber,
    ),
    FieldSpec(
      'index',
      'burrowswheeler.index',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
      when: ShowWhen('index_type', {'number'}),
    ),
    FieldSpec(
      'symbol',
      'burrowswheeler.symbol',
      TextFieldKind(),
      defaultValue: '#',
      when: ShowWhen('index_type', {'symbol'}),
    ),
  ]),
  keywords: ['burrowswheeler.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Burrows–Wheeler transform',
      licenseType: ToolLicenseType.ccBySa4,
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Burrows%E2%80%93Wheeler_transform&oldid=1220898169',
    ),
  ],
);
