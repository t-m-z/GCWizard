/// Hex-Dump: Eingabe.
library;

import '../../../src/files.dart';

final class HexDumpModel {
  final FileValue file;

  /// `dump`, `hex` oder `text`.
  final String view;

  /// Erstes gezeigtes Byte.
  final int start;
  final int lines;

  /// Bytes je Zeile.
  final int width;

  const HexDumpModel(
    this.file, {
    this.view = 'dump',
    this.start = 0,
    this.lines = 64,
    this.width = 16,
  });
}
