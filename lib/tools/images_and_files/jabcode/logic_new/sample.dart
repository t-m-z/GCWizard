part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int crossAreaWidth = 14;
const int sampleAreaWidth = crossAreaWidth ~/ 2 - 2;
const int sampleAreaHeight = 20;

/// `jab_bitmap* sampleSymbol(jab_bitmap* bitmap, jab_perspective_transform* pt, jab_vector2d side_size)`
/// Gibt `null` zurück, wenn eine abgetastete Koordinate außerhalb des
/// Toleranzbereichs liegt (entspricht `return NULL` im Original).
JabBitmap? sampleSymbol(JabBitmap bitmap, JabPerspectiveTransform pt, JabVector2d sideSize) {
  final mtxBytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final mtxBytesPerRow = sideSize.x * mtxBytesPerPixel;
  final matrix = JabBitmap(
    width: sideSize.x,
    height: sideSize.y,
    channelCount: bitmap.channelCount,
    bitsPerChannel: bitmap.bitsPerChannel,
    bitsPerPixel: bitmap.bitsPerChannel * bitmap.channelCount,
  );

  final bmpBytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bmpBytesPerRow = bitmap.width * bmpBytesPerPixel;

  final points = List<JabPoint>.generate(sideSize.x, (_) => JabPoint(0, 0));
  for (int i = 0; i < sideSize.y; i++) {
    for (int j = 0; j < sideSize.x; j++) {
      points[j].x = j + 0.5;
      points[j].y = i + 0.5;
    }
    warpPoints(pt, points, sideSize.x);
    for (int j = 0; j < sideSize.x; j++) {
      int mappedX = points[j].x.toInt();
      int mappedY = points[j].y.toInt();
      if (mappedX < 0 || mappedX > bitmap.width - 1) {
        if (mappedX == -1) {
          mappedX = 0;
        } else if (mappedX == bitmap.width) {
          mappedX = bitmap.width - 1;
        } else {
          return null;
        }
      }
      if (mappedY < 0 || mappedY > bitmap.height - 1) {
        if (mappedY == -1) {
          mappedY = 0;
        } else if (mappedY == bitmap.height) {
          mappedY = bitmap.height - 1;
        } else {
          return null;
        }
      }
      for (int c = 0; c < matrix.channelCount; c++) {
        double sum = 0;
        for (int dx = -1; dx <= 1; dx++) {
          for (int dy = -1; dy <= 1; dy++) {
            int px = mappedX + dx;
            int py = mappedY + dy;
            if (px < 0 || px > bitmap.width - 1) px = mappedX;
            if (py < 0 || py > bitmap.height - 1) py = mappedY;
            sum += bitmap.pixel[py * bmpBytesPerRow + px * bmpBytesPerPixel + c];
          }
        }
        final ave = (sum / 9.0 + 0.5).toInt() & 0xFF;
        matrix.pixel[i * mtxBytesPerRow + j * mtxBytesPerPixel + c] = ave;
      }
    }
  }
  return matrix;
}

/// `jab_bitmap* sampleCrossArea(jab_bitmap* bitmap, jab_perspective_transform* pt)`
JabBitmap? sampleCrossArea(JabBitmap bitmap, JabPerspectiveTransform pt) {
  final mtxBytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final mtxBytesPerRow = sampleAreaWidth * mtxBytesPerPixel;
  final matrix = JabBitmap(
    width: sampleAreaWidth,
    height: sampleAreaHeight,
    channelCount: bitmap.channelCount,
    bitsPerChannel: bitmap.bitsPerChannel,
    bitsPerPixel: bitmap.bitsPerChannel * bitmap.channelCount,
  );

  final bmpBytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bmpBytesPerRow = bitmap.width * bmpBytesPerPixel;

  final points = List<JabPoint>.generate(sampleAreaWidth, (_) => JabPoint(0, 0));
  for (int i = 0; i < sampleAreaHeight; i++) {
    for (int j = 0; j < sampleAreaWidth; j++) {
      points[j].x = j + crossAreaWidth / 2 + 0.5;
      points[j].y = i + 0.5;
    }
    warpPoints(pt, points, sampleAreaWidth);
    for (int j = 0; j < sampleAreaWidth; j++) {
      int mappedX = points[j].x.toInt();
      int mappedY = points[j].y.toInt();
      if (mappedX < 0 || mappedX > bitmap.width - 1) {
        if (mappedX == -1) {
          mappedX = 0;
        } else if (mappedX == bitmap.width) {
          mappedX = bitmap.width - 1;
        } else {
          return null;
        }
      }
      if (mappedY < 0 || mappedY > bitmap.height - 1) {
        if (mappedY == -1) {
          mappedY = 0;
        } else if (mappedY == bitmap.height) {
          mappedY = bitmap.height - 1;
        } else {
          return null;
        }
      }
      for (int c = 0; c < matrix.channelCount; c++) {
        double sum = 0;
        for (int dx = -1; dx <= 1; dx++) {
          for (int dy = -1; dy <= 1; dy++) {
            int px = mappedX + dx;
            int py = mappedY + dy;
            if (px < 0 || px > bitmap.width - 1) px = mappedX;
            if (py < 0 || py > bitmap.height - 1) py = mappedY;
            sum += bitmap.pixel[py * bmpBytesPerRow + px * bmpBytesPerPixel + c];
          }
        }
        final ave = (sum / 9.0 + 0.5).toInt() & 0xFF;
        matrix.pixel[i * mtxBytesPerRow + j * mtxBytesPerPixel + c] = ave;
      }
    }
  }
  return matrix;
}
