/// Bild spiegeln und drehen: Eingabe.
library;

import '../../../src/files.dart';

final class ImageFlipRotateModel {
  final FileValue file;
  final bool horizontal;
  final bool vertical;

  /// Drehung im Uhrzeigersinn: 0, 90, 180 oder 270 Grad.
  final int rotate;

  const ImageFlipRotateModel(
    this.file, {
    required this.horizontal,
    required this.vertical,
    required this.rotate,
  });
}
