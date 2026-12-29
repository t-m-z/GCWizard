/// Papierformate: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Breite und Höhe in mm (ISO 216, ISO 269, DIN 476).
const _din = <String, List<(String, double, double)>>{
  'a': [
    ('A0', 841, 1189),
    ('A1', 594, 841),
    ('A2', 420, 594),
    ('A3', 297, 420),
    ('A4', 210, 297),
    ('A5', 148, 210),
    ('A6', 105, 148),
    ('A7', 74, 105),
    ('A8', 52, 74),
    ('A9', 37, 52),
    ('A10', 26, 37),
  ],
  'b': [
    ('B0', 1000, 1414),
    ('B1', 707, 1000),
    ('B2', 500, 707),
    ('B3', 353, 500),
    ('B4', 250, 353),
    ('B5', 176, 250),
    ('B6', 125, 176),
    ('B7', 88, 125),
    ('B8', 62, 88),
    ('B9', 44, 62),
    ('B10', 31, 44),
  ],
  'c': [
    ('C0', 917, 1297),
    ('C1', 648, 917),
    ('C2', 458, 648),
    ('C3', 324, 458),
    ('C4', 229, 324),
    ('C5', 162, 229),
    ('C6', 114, 162),
    ('C7', 81, 114),
    ('C8', 57, 81),
    ('C9', 40, 57),
    ('C10', 28, 40),
  ],
  'd': [
    ('D0', 771, 1090),
    ('D1', 545, 771),
    ('D2', 385, 545),
    ('D3', 272, 385),
    ('D4', 192, 272),
    ('D5', 136, 192),
    ('D6', 96, 136),
    ('D7', 68, 96),
    ('D8', 48, 68),
    ('D9', 34, 48),
    ('D10', 24, 34),
  ],
};

/// Breite und Höhe in Zoll, https://en.wikipedia.org/wiki/Paper_size
const _us = <String, List<(String, double, double)>>{
  'us': [
    ('Tabloid', 11, 17),
    ('Ledger', 17, 11),
    ('Legal', 8.5, 14),
    ('Letter', 8.5, 11),
    ('Junior Legal', 8, 5),
    ('Junior', 5, 8),
    ('Half Letter', 5.5, 8.5),
  ],
  'ansi': [
    ('ANSI E', 34, 44),
    ('ANSI D', 22, 34),
    ('ANSI C', 17, 22),
    ('ANSI B', 11, 17),
    ('ANSI A', 8.5, 11),
  ],
  'arch': [
    ('Arch E', 36, 48),
    ('Arch E1', 30, 42),
    ('Arch D', 24, 36),
    ('Arch C', 18, 24),
    ('Arch B', 12, 18),
    ('Arch A', 9, 12),
  ],
};

/// Gleicht Rundungsfehler aus, damit 0,3535 zu 0,354 wird und nicht zu 0,353.
const _up = 1 + 1e-12;

/// Name, Breite und Höhe in mm.
Iterable<(String, double, double)> paperSizes(String series) =>
    _din[series] ??
    [
      for (final (name, width, height) in _us[series]!)
        (name, width * 25.4, height * 25.4),
    ];

final class PaperFormatTool extends CalcTool<PaperFormatModel> {
  const PaperFormatTool();

  @override
  ToolDefinition get definition => paperFormatDefinition;

  @override
  PaperFormatModel create(FieldValues values) =>
      (series: values.choice('series'), unit: values.choice('unit'));

  @override
  Result<ToolOutput> run(PaperFormatModel model, RunContext ctx) {
    // Millimeter je Längeneinheit und je Seite der Flächeneinheit.
    final (length, areaSide) = switch (model.unit) {
      'millimeter' => (1.0, 10.0),
      'meter' => (1000.0, 1000.0),
      _ => (25.4, 25.4),
    };
    String text(double value) => decimalText(value, 3);
    return Ok(
      TableOutput(
        // Die Einheit steht im Spaltenkopf, sonst brechen die Zellen um.
        [
          'paperformat.name',
          'paperformat.size_${model.unit}',
          'paperformat.area_${model.unit}',
        ],
        [
          for (final (name, width, height) in paperSizes(model.series))
            [
              name,
              '${text(width / length)} × ${text(height / length)}',
              decimalText(
                width * height / areaSide / areaSide * _up,
                model.unit == 'millimeter' ? 2 : 3,
              ),
            ],
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(PaperFormatTool());
