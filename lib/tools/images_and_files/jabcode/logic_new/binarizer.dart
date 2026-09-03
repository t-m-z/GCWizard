part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int blockSizePower = 5;
const int blockSize = 1 << blockSizePower; // 32
const int blockSizeMask = blockSize - 1;
const int minimumDimension = blockSize * 5;

int _cap(int val, int min, int max) => val < min ? min : (val > max ? max : val);

/// `jab_boolean isBiTrimodal(jab_float hist[], jab_int32 channel)`
bool _isBiTrimodal(Float64List hist, int channel) {
  final modalNumber = channel == 1 ? 3 : 2;
  int count = 0;
  for (int i = 1; i < 255; i++) {
    if (hist[i - 1] < hist[i] && hist[i + 1] < hist[i]) {
      count++;
      if (count > modalNumber) return false;
    }
  }
  return count == modalNumber;
}

/// `jab_int32 getMinimumThreshold(jab_int32 hist[], jab_int32 channel)`
int _getMinimumThreshold(List<int> hist, int channel) {
  final histC = Float64List(256);
  final histS = Float64List(256);
  for (int i = 0; i < 256; i++) {
    histC[i] = hist[i].toDouble();
    histS[i] = hist[i].toDouble();
  }

  int iter = 0;
  while (!_isBiTrimodal(histS, channel)) {
    histS[0] = (histC[0] + histC[0] + histC[1]) / 3;
    for (int i = 1; i < 255; i++) {
      histS[i] = (histC[i - 1] + histC[i] + histC[i + 1]) / 3;
    }
    histS[255] = (histC[254] + histC[255] + histC[255]) / 3;
    histC.setAll(0, histS);
    iter++;
    if (iter >= 1000) return -1;
  }

  final peakNumber = channel == 1 ? 2 : 1;
  int peakFound = 0;
  for (int i = 1; i < 255; i++) {
    if (histS[i - 1] < histS[i] && histS[i + 1] < histS[i]) peakFound++;
    if (peakFound == peakNumber && histS[i - 1] >= histS[i] && histS[i + 1] >= histS[i]) {
      return i - 1;
    }
  }
  return -1;
}

/// `jab_bitmap* binarizerHist(jab_bitmap* bitmap, jab_int32 channel)`
_JabBitmap? _binarizerHist(_JabBitmap bitmap, int channel) {
  final binary = _JabBitmap(
    width: bitmap.width,
    height: bitmap.height,
    bitsPerChannel: 8,
    bitsPerPixel: 8,
    channelCount: 1,
  );
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;

  final hist = List<int>.filled(256, 0);
  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    if (channel > 0) {
      final r = bitmap.pixel[i * bytesPerPixel];
      final g = bitmap.pixel[i * bytesPerPixel + 1];
      final b = bitmap.pixel[i * bytesPerPixel + 2];

      final mean = (r + g + b) / 3.0;
      final pr = r / mean;
      final pg = g / mean;
      final pb = b / mean;

      if (channel == 1) {
        if ((r > 200 && g > 200 && b > 200) ||
            (r < 50 && g < 50 && b < 50) ||
            (r > 200 && g > 200)) {
          continue;
        }
        if ((pr < 1.25 && pr > 0.8) && (pg < 1.25 && pg > 0.8) && (pb < 1.25 && pb > 0.8)) {
          continue;
        }
        if (pb < 0.5 && (pr / pg < 1.25 && pr / pg > 0.8)) {
          continue;
        }
      } else if (channel == 2) {
        if ((r > 200 && g > 200 && b > 200) || (r < 50 && g < 50 && b < 50)) {
          continue;
        }
        if ((pr < 1.25 && pr > 0.8) && (pg < 1.25 && pg > 0.8) && (pb < 1.25 && pb > 0.8)) {
          continue;
        }
      }
    }
    hist[bitmap.pixel[i * bytesPerPixel + channel]]++;
  }

  final ths = _getMinimumThreshold(hist, channel);

  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    binary.pixel[i] = bitmap.pixel[i * bytesPerPixel + channel] > ths ? 255 : 0;
  }
  return binary;
}

/// `jab_bitmap* binarizerHard(jab_bitmap* bitmap, jab_int32 channel, jab_int32 threshold)`
_JabBitmap _binarizerHard(_JabBitmap bitmap, int channel, int threshold) {
  final binary = _JabBitmap(
    width: bitmap.width,
    height: bitmap.height,
    bitsPerChannel: 8,
    bitsPerPixel: 8,
    channelCount: 1,
  );
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    binary.pixel[i] = bitmap.pixel[i * bytesPerPixel + channel] > threshold ? 255 : 0;
  }
  return binary;
}

/// `void getBinaryBitmap(...)`
void _getBinaryBitmap(_JabBitmap bitmap, int channel, int subWidth, int subHeight,
    Uint8List blackPoints, _JabBitmap binary) {
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  for (int y = 0; y < subHeight; y++) {
    int yoffset = y << blockSizePower;
    final maxYoffset = bitmap.height - blockSize;
    if (yoffset > maxYoffset) yoffset = maxYoffset;

    for (int x = 0; x < subWidth; x++) {
      int xoffset = x << blockSizePower;
      final maxXoffset = bitmap.width - blockSize;
      if (xoffset > maxXoffset) xoffset = maxXoffset;

      final left = _cap(x, 2, subWidth - 3);
      final top = _cap(y, 2, subHeight - 3);
      int sum = 0;
      for (int z = -2; z <= 2; z++) {
        final rowOffset = (top + z) * subWidth;
        sum += blackPoints[rowOffset + left - 2] +
            blackPoints[rowOffset + left - 1] +
            blackPoints[rowOffset + left] +
            blackPoints[rowOffset + left + 1] +
            blackPoints[rowOffset + left + 2];
      }
      final average = sum ~/ 25;

      for (int yy = 0; yy < blockSize; yy++) {
        for (int xx = 0; xx < blockSize; xx++) {
          final offset = (yoffset + yy) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
          if (bitmap.pixel[offset + channel] > average) {
            binary.pixel[(yoffset + yy) * binary.width + (xoffset + xx)] = 255;
          }
        }
      }
    }
  }
}

/// `void calculateBlackPoints(...)`
void _calculateBlackPoints(
    _JabBitmap bitmap, int channel, int subWidth, int subHeight, Uint8List blackPoints) {
  const minDynamicRange = 24;
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  for (int y = 0; y < subHeight; y++) {
    int yoffset = y << blockSizePower;
    final maxYoffset = bitmap.height - blockSize;
    if (yoffset > maxYoffset) yoffset = maxYoffset;

    for (int x = 0; x < subWidth; x++) {
      int xoffset = x << blockSizePower;
      final maxXoffset = bitmap.width - blockSize;
      if (xoffset > maxXoffset) xoffset = maxXoffset;

      int sum = 0;
      int min = 0xFF;
      int max = 0;
      for (int yy = 0; yy < blockSize; yy++) {
        for (int xx = 0; xx < blockSize; xx++) {
          final offset = (yoffset + yy) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
          final pixel = bitmap.pixel[offset + channel];
          sum += pixel;
          if (pixel < min) min = pixel;
          if (pixel > max) max = pixel;
        }
        if (max - min > minDynamicRange) {
          for (int yy2 = yy + 1; yy2 < blockSize; yy2++) {
            for (int xx = 0; xx < blockSize; xx++) {
              final offset = (yoffset + yy2) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
              sum += bitmap.pixel[offset + channel];
            }
          }
          break;
        }
      }

      int average = sum >> (blockSizePower * 2);
      if (max - min <= minDynamicRange) {
        average = min ~/ 2;
        if (y > 0 && x > 0) {
          final averageNeighborBlackpoint = (blackPoints[(y - 1) * subWidth + x] +
                  (2 * blackPoints[y * subWidth + x - 1]) +
                  blackPoints[(y - 1) * subWidth + x - 1]) ~/
              4;
          if (min < averageNeighborBlackpoint) {
            average = averageNeighborBlackpoint;
          }
        }
      }
      blackPoints[y * subWidth + x] = average & 0xFF;
    }
  }
}

/// `void filterBinary(jab_bitmap* binary)`
void _filterBinary(_JabBitmap binary) {
  final width = binary.width;
  final height = binary.height;
  const filterSize = 5;
  const halfSize = (filterSize - 1) ~/ 2;

  var tmp = Uint8List.fromList(binary.pixel);
  for (int i = halfSize; i < height - halfSize; i++) {
    for (int j = halfSize; j < width - halfSize; j++) {
      int sum = tmp[i * width + j] > 0 ? 1 : 0;
      for (int k = 1; k <= halfSize; k++) {
        sum += tmp[i * width + (j - k)] > 0 ? 1 : 0;
        sum += tmp[i * width + (j + k)] > 0 ? 1 : 0;
      }
      binary.pixel[i * width + j] = sum > halfSize ? 255 : 0;
    }
  }

  tmp = Uint8List.fromList(binary.pixel);
  for (int i = halfSize; i < height - halfSize; i++) {
    for (int j = halfSize; j < width - halfSize; j++) {
      int sum = tmp[i * width + j] > 0 ? 1 : 0;
      for (int k = 1; k <= halfSize; k++) {
        sum += tmp[(i - k) * width + j] > 0 ? 1 : 0;
        sum += tmp[(i + k) * width + j] > 0 ? 1 : 0;
      }
      binary.pixel[i * width + j] = sum > halfSize ? 255 : 0;
    }
  }
}

/// `jab_bitmap* binarizer(jab_bitmap* bitmap, jab_int32 channel)`
_JabBitmap? _binarizer(_JabBitmap bitmap, int channel) {
  if (bitmap.width >= minimumDimension && bitmap.height >= minimumDimension) {
    int subWidth = bitmap.width >> blockSizePower;
    if ((subWidth & blockSizeMask) != 0) subWidth++;
    int subHeight = bitmap.height >> blockSizePower;
    if ((subHeight & blockSizeMask) != 0) subHeight++;

    final blackPoints = Uint8List(subWidth * subHeight);
    _calculateBlackPoints(bitmap, channel, subWidth, subHeight, blackPoints);

    final binary = _JabBitmap(
      width: bitmap.width,
      height: bitmap.height,
      bitsPerChannel: 8,
      bitsPerPixel: 8,
      channelCount: 1,
    );
    _getBinaryBitmap(bitmap, channel, subWidth, subHeight, blackPoints, binary);
    _filterBinary(binary);
    return binary;
  } else {
    return _binarizerHist(bitmap, channel);
  }
}

/// `void getHistogram(jab_bitmap* bitmap, jab_int32 channel, jab_int32 hist[256])`
void _getHistogram(_JabBitmap bitmap, int channel, List<int> hist) {
  for (int i = 0; i < 256; i++) {
    hist[i] = 0;
  }
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    hist[bitmap.pixel[i * bytesPerPixel + channel]]++;
  }
}

/// `void getHistMaxMin(...)` – [maxMin] ist `[max, min]` als Out-Array.
void _getHistMaxMin(List<int> hist, List<int> maxMin, int ths) {
  int min = 0;
  for (int i = 0; i < 256; i++) {
    if (hist[i] > ths) {
      min = i;
      break;
    }
  }
  int max = 255;
  for (int i = 255; i >= 0; i--) {
    if (hist[i] > ths) {
      max = i;
      break;
    }
  }
  maxMin[0] = max;
  maxMin[1] = min;
}

/// `void balanceRGB(jab_bitmap* bitmap)`
void _balanceRGB(_JabBitmap bitmap) {
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  final histR = List<int>.filled(256, 0);
  final histG = List<int>.filled(256, 0);
  final histB = List<int>.filled(256, 0);
  _getHistogram(bitmap, 0, histR);
  _getHistogram(bitmap, 1, histG);
  _getHistogram(bitmap, 2, histB);

  const countThs = 20;
  final maxMinR = [0, 0], maxMinG = [0, 0], maxMinB = [0, 0];
  _getHistMaxMin(histR, maxMinR, countThs);
  _getHistMaxMin(histG, maxMinG, countThs);
  _getHistMaxMin(histB, maxMinB, countThs);
  final maxR = maxMinR[0], minR = maxMinR[1];
  final maxG = maxMinG[0], minG = maxMinG[1];
  final maxB = maxMinB[0], minB = maxMinB[1];

  for (int i = 0; i < bitmap.height; i++) {
    for (int j = 0; j < bitmap.width; j++) {
      final offset = i * bytesPerRow + j * bytesPerPixel;
      if (bitmap.pixel[offset + 0] < minR) {
        bitmap.pixel[offset + 0] = 0;
      } else if (bitmap.pixel[offset + 0] > maxR) {
        bitmap.pixel[offset + 0] = 255;
      } else {
        bitmap.pixel[offset + 0] =
            ((bitmap.pixel[offset + 0] - minR) / (maxR - minR) * 255.0).toInt() & 0xFF;
      }
      if (bitmap.pixel[offset + 1] < minG) {
        bitmap.pixel[offset + 1] = 0;
      } else if (bitmap.pixel[offset + 1] > maxG) {
        bitmap.pixel[offset + 1] = 255;
      } else {
        bitmap.pixel[offset + 1] =
            ((bitmap.pixel[offset + 1] - minG) / (maxG - minG) * 255.0).toInt() & 0xFF;
      }
      if (bitmap.pixel[offset + 2] < minB) {
        bitmap.pixel[offset + 2] = 0;
      } else if (bitmap.pixel[offset + 2] > maxB) {
        bitmap.pixel[offset + 2] = 255;
      } else {
        bitmap.pixel[offset + 2] =
            ((bitmap.pixel[offset + 2] - minB) / (maxB - minB) * 255.0).toInt() & 0xFF;
      }
    }
  }
}

/// `void getAveVar(jab_byte* rgb, jab_double* ave, jab_double* var)`
/// Rückgabe `[ave, var]`.
({double Ave, double Var}) _getAveVar(List<int> rgb) {
  final ave = (rgb[0] + rgb[1] + rgb[2]) / 3;
  double sum = 0.0;
  for (int i = 0; i < 3; i++) {
    sum += (rgb[i] - ave) * (rgb[i] - ave);
  }
  final vr = sum / 3;
  return (Ave: ave, Var: vr);
}

/// `void getMinMax(...)` – Rückgabe `[min, mid, max, indexMin, indexMid, indexMax]`.
({int Min, int Middle, int Max, int IndexMin, int IndexMiddle, int IndexMax}) _getMinMax(List<int> rgb) {
  int indexMin = 0, indexMid = 1, indexMax = 2;
  if (rgb[indexMin] > rgb[indexMax]) {
    final t = indexMin;
    indexMin = indexMax;
    indexMax = t;
  }
  if (rgb[indexMin] > rgb[indexMid]) {
    final t = indexMin;
    indexMin = indexMid;
    indexMid = t;
  }
  if (rgb[indexMid] > rgb[indexMax]) {
    final t = indexMid;
    indexMid = indexMax;
    indexMax = t;
  }
  return (Min: rgb[indexMin], Middle: rgb[indexMid], Max:rgb[indexMax],
    IndexMin: indexMin, IndexMiddle: indexMid, IndexMax: indexMax);
}

/// `jab_boolean binarizerRGB(jab_bitmap* bitmap, jab_bitmap* rgb[3], jab_float* blk_ths)`
/// Gibt die 3 binarisierten Kanal-Bitmaps zurück (`null` bei Fehler).
/// [blkThs] entspricht dem optionalen `jab_float* blk_ths` (3 Werte) – bei
/// `null` wird die block-weise Mittelwertberechnung wie im Original genutzt.
List<_JabBitmap>? _binarizerRGB(_JabBitmap bitmap, List<double>? blkThs) {
  final rgb = List<_JabBitmap>.generate(
    3,
    (_) => _JabBitmap(
      width: bitmap.width,
      height: bitmap.height,
      bitsPerChannel: 8,
      bitsPerPixel: 8,
      channelCount: 1,
    ),
  );

  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  final maxBlockSize = max(bitmap.width, bitmap.height) ~/ 2;
  final blockNumX = (bitmap.width % maxBlockSize) != 0
      ? (bitmap.width ~/ maxBlockSize) + 1
      : (bitmap.width ~/ maxBlockSize);
  final blockNumY = (bitmap.height % maxBlockSize) != 0
      ? (bitmap.height ~/ maxBlockSize) + 1
      : (bitmap.height ~/ maxBlockSize);
  final blockSizeX = bitmap.width ~/ blockNumX;
  final blockSizeY = bitmap.height ~/ blockNumY;

  final pixelAve =
      List.generate(blockNumX * blockNumY, (_) => List<double>.filled(3, 0));

  if (blkThs == null) {
    for (int i = 0; i < blockNumY; i++) {
      for (int j = 0; j < blockNumX; j++) {
        final blockIndex = i * blockNumX + j;
        final sx = j * blockSizeX;
        final ex = (j == blockNumX - 1) ? bitmap.width : (sx + blockSizeX);
        final sy = i * blockSizeY;
        final ey = (i == blockNumY - 1) ? bitmap.height : (sy + blockSizeY);
        int counter = 0;
        for (int y = sy; y < ey; y++) {
          for (int x = sx; x < ex; x++) {
            final offset = y * bytesPerRow + x * bytesPerPixel;
            pixelAve[blockIndex][0] += bitmap.pixel[offset + 0];
            pixelAve[blockIndex][1] += bitmap.pixel[offset + 1];
            pixelAve[blockIndex][2] += bitmap.pixel[offset + 2];
            counter++;
          }
        }
        pixelAve[blockIndex][0] /= counter;
        pixelAve[blockIndex][1] /= counter;
        pixelAve[blockIndex][2] /= counter;
      }
    }
  }

  const thsStd = 0.08;
  final rgbThs = [0.0, 0.0, 0.0];
  for (int i = 0; i < bitmap.height; i++) {
    for (int j = 0; j < bitmap.width; j++) {
      final offset = i * bytesPerRow + j * bytesPerPixel;
      if (blkThs == null) {
        final int blockIndex = min(i ~/ blockSizeY, blockNumY - 1) * blockNumX + min(j ~/ blockSizeX, blockNumX - 1);
        rgbThs[0] = pixelAve[blockIndex][0];
        rgbThs[1] = pixelAve[blockIndex][1];
        rgbThs[2] = pixelAve[blockIndex][2];
      } else {
        rgbThs[0] = blkThs[0];
        rgbThs[1] = blkThs[1];
        rgbThs[2] = blkThs[2];
      }

      if (bitmap.pixel[offset + 0] < rgbThs[0] &&
          bitmap.pixel[offset + 1] < rgbThs[1] &&
          bitmap.pixel[offset + 2] < rgbThs[2]) {
        rgb[0].pixel[i * bitmap.width + j] = 0;
        rgb[1].pixel[i * bitmap.width + j] = 0;
        rgb[2].pixel[i * bitmap.width + j] = 0;
        continue;
      }

      final pix = [bitmap.pixel[offset], bitmap.pixel[offset + 1], bitmap.pixel[offset + 2]];
      final aveVar = _getAveVar(pix);
      final std = sqrt(aveVar.Var);
      final minMidMax = _getMinMax(pix);
      final max = minMidMax.Max;
      final indexMin = minMidMax.IndexMin, indexMid = minMidMax.IndexMiddle, indexMax = minMidMax.IndexMax;
      final stdNorm = std / max;

      if (stdNorm < thsStd &&
          (bitmap.pixel[offset + 0] > rgbThs[0] &&
              bitmap.pixel[offset + 1] > rgbThs[1] &&
              bitmap.pixel[offset + 2] > rgbThs[2])) {
        rgb[0].pixel[i * bitmap.width + j] = 255;
        rgb[1].pixel[i * bitmap.width + j] = 255;
        rgb[2].pixel[i * bitmap.width + j] = 255;
      } else {
        rgb[indexMax].pixel[i * bitmap.width + j] = 255;
        rgb[indexMin].pixel[i * bitmap.width + j] = 0;
        final r1 = bitmap.pixel[offset + indexMid] / bitmap.pixel[offset + indexMin];
        final r2 = bitmap.pixel[offset + indexMax] / bitmap.pixel[offset + indexMid];
        rgb[indexMid].pixel[i * bitmap.width + j] = r1 > r2 ? 255 : 0;
      }
    }
  }

  _filterBinary(rgb[0]);
  _filterBinary(rgb[1]);
  _filterBinary(rgb[2]);
  return rgb;
}