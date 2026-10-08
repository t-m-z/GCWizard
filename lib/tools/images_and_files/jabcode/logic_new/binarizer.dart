part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int _blockSizePower = 5;
const int _blockSize = 1 << _blockSizePower; // 32
const int _blockSizeMask = _blockSize - 1;
const int _minimumDimension = _blockSize * 5;

int _cap(int val, int min, int max) => val < min ? min : (val > max ? max : val);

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

_JabBitmap _binarizerHist(_JabBitmap bitmap, int channel) {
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

  return _binarizerHard(bitmap, channel, _getMinimumThreshold(hist, channel));
}

_JabBitmap _binarizerHard(_JabBitmap bitmap, int channel, int threshold) {
  final binary = _JabBitmap.gray(bitmap.width, bitmap.height);
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    binary.pixel[i] = bitmap.pixel[i * bytesPerPixel + channel] > threshold ? 255 : 0;
  }
  return binary;
}

_JabBitmap _getBinaryBitmap(
    _JabBitmap bitmap, int channel, int subWidth, int subHeight, Uint8List blackPoints) {
  final binary = _JabBitmap.gray(bitmap.width, bitmap.height);
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  for (int y = 0; y < subHeight; y++) {
    int yoffset = y << _blockSizePower;
    final maxYoffset = bitmap.height - _blockSize;
    if (yoffset > maxYoffset) yoffset = maxYoffset;

    for (int x = 0; x < subWidth; x++) {
      int xoffset = x << _blockSizePower;
      final maxXoffset = bitmap.width - _blockSize;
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

      for (int yy = 0; yy < _blockSize; yy++) {
        for (int xx = 0; xx < _blockSize; xx++) {
          final offset = (yoffset + yy) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
          if (bitmap.pixel[offset + channel] > average) {
            binary.pixel[(yoffset + yy) * binary.width + (xoffset + xx)] = 255;
          }
        }
      }
    }
  }
  return binary;
}

Uint8List _calculateBlackPoints(_JabBitmap bitmap, int channel, int subWidth, int subHeight) {
  const minDynamicRange = 24;
  final blackPoints = Uint8List(subWidth * subHeight);
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  for (int y = 0; y < subHeight; y++) {
    int yoffset = y << _blockSizePower;
    final maxYoffset = bitmap.height - _blockSize;
    if (yoffset > maxYoffset) yoffset = maxYoffset;

    for (int x = 0; x < subWidth; x++) {
      int xoffset = x << _blockSizePower;
      final maxXoffset = bitmap.width - _blockSize;
      if (xoffset > maxXoffset) xoffset = maxXoffset;

      int sum = 0;
      int min = 0xFF;
      int max = 0;
      for (int yy = 0; yy < _blockSize; yy++) {
        for (int xx = 0; xx < _blockSize; xx++) {
          final offset = (yoffset + yy) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
          final pixel = bitmap.pixel[offset + channel];
          sum += pixel;
          if (pixel < min) min = pixel;
          if (pixel > max) max = pixel;
        }
        if (max - min > minDynamicRange) {
          for (int yy2 = yy + 1; yy2 < _blockSize; yy2++) {
            for (int xx = 0; xx < _blockSize; xx++) {
              final offset = (yoffset + yy2) * bytesPerRow + (xoffset + xx) * bytesPerPixel;
              sum += bitmap.pixel[offset + channel];
            }
          }
          break;
        }
      }

      int average = sum >> (_blockSizePower * 2);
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
  return blackPoints;
}

_JabBitmap _filterBinary(_JabBitmap binary) {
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
  return binary;
}

_JabBitmap _binarizer(_JabBitmap bitmap, int channel) {
  if (bitmap.width < _minimumDimension || bitmap.height < _minimumDimension) {
    return _binarizerHist(bitmap, channel);
  }

  int subWidth = bitmap.width >> _blockSizePower;
  if ((subWidth & _blockSizeMask) != 0) subWidth++;
  int subHeight = bitmap.height >> _blockSizePower;
  if ((subHeight & _blockSizeMask) != 0) subHeight++;

  final blackPoints = _calculateBlackPoints(bitmap, channel, subWidth, subHeight);
  return _filterBinary(_getBinaryBitmap(bitmap, channel, subWidth, subHeight, blackPoints));
}

List<int> _getHistogram(_JabBitmap bitmap, int channel) {
  final hist = List<int>.filled(256, 0);
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  for (int i = 0; i < bitmap.width * bitmap.height; i++) {
    hist[bitmap.pixel[i * bytesPerPixel + channel]]++;
  }
  return hist;
}

({int Max, int Min}) _getHistMaxMin(List<int> hist, int ths) {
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

  return (Max: max, Min: min);
}

void _balanceRGB(_JabBitmap bitmap) {
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;

  const countThs = 20;
  final ranges = List.generate(3, (channel) => _getHistMaxMin(_getHistogram(bitmap, channel), countThs));

  for (int offset = 0; offset < bitmap.width * bitmap.height * bytesPerPixel; offset += bytesPerPixel) {
    for (int channel = 0; channel < 3; channel++) {
      final value = bitmap.pixel[offset + channel];
      final range = ranges[channel];
      bitmap.pixel[offset + channel] = value < range.Min
          ? 0
          : value > range.Max
              ? 255
              : ((value - range.Min) / (range.Max - range.Min) * 255.0).toInt() & 0xFF;
    }
  }
}

({double Ave, double Var}) _getAveVar(List<int> rgb) {
  final ave = (rgb[0] + rgb[1] + rgb[2]) / 3;
  double sum = 0.0;
  for (int i = 0; i < 3; i++) {
    sum += (rgb[i] - ave) * (rgb[i] - ave);
  }
  return (Ave: ave, Var: sum / 3);
}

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

/// Mittelwert je Farbkanal für jeden der `blockNumX * blockNumY` Blöcke.
List<List<double>> _calculateBlockAverages(
    _JabBitmap bitmap, int blockNumX, int blockNumY, int blockSizeX, int blockSizeY) {
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;
  final averages = List.generate(blockNumX * blockNumY, (_) => List<double>.filled(3, 0));

  for (int i = 0; i < blockNumY; i++) {
    for (int j = 0; j < blockNumX; j++) {
      final average = averages[i * blockNumX + j];
      final sx = j * blockSizeX;
      final ex = (j == blockNumX - 1) ? bitmap.width : (sx + blockSizeX);
      final sy = i * blockSizeY;
      final ey = (i == blockNumY - 1) ? bitmap.height : (sy + blockSizeY);
      for (int y = sy; y < ey; y++) {
        for (int x = sx; x < ex; x++) {
          for (int channel = 0; channel < 3; channel++) {
            average[channel] += bitmap.pixel[y * bytesPerRow + x * bytesPerPixel + channel];
          }
        }
      }
      final counter = (ey - sy) * (ex - sx);
      for (int channel = 0; channel < 3; channel++) {
        average[channel] /= counter;
      }
    }
  }
  return averages;
}

List<_JabBitmap> _binarizerRGB(_JabBitmap bitmap, List<double>? blkThs) {
  final rgb = List.generate(3, (_) => _JabBitmap.gray(bitmap.width, bitmap.height));

  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  final bytesPerRow = bitmap.width * bytesPerPixel;

  final maxBlockSize = max(bitmap.width, bitmap.height) ~/ 2;
  final blockNumX = _ceilDiv(bitmap.width, maxBlockSize);
  final blockNumY = _ceilDiv(bitmap.height, maxBlockSize);
  final blockSizeX = bitmap.width ~/ blockNumX;
  final blockSizeY = bitmap.height ~/ blockNumY;

  final pixelAve =
      blkThs == null ? _calculateBlockAverages(bitmap, blockNumX, blockNumY, blockSizeX, blockSizeY) : null;

  const thsStd = 0.08;
  for (int i = 0; i < bitmap.height; i++) {
    for (int j = 0; j < bitmap.width; j++) {
      final offset = i * bytesPerRow + j * bytesPerPixel;
      final rgbThs = blkThs ??
          pixelAve![min(i ~/ blockSizeY, blockNumY - 1) * blockNumX + min(j ~/ blockSizeX, blockNumX - 1)];

      final pix = [bitmap.pixel[offset], bitmap.pixel[offset + 1], bitmap.pixel[offset + 2]];
      final pixelIndex = i * bitmap.width + j;

      if (pix[0] < rgbThs[0] && pix[1] < rgbThs[1] && pix[2] < rgbThs[2]) {
        for (final channel in rgb) {
          channel.pixel[pixelIndex] = 0;
        }
        continue;
      }

      final minMidMax = _getMinMax(pix);
      final stdNorm = sqrt(_getAveVar(pix).Var) / minMidMax.Max;

      if (stdNorm < thsStd && pix[0] > rgbThs[0] && pix[1] > rgbThs[1] && pix[2] > rgbThs[2]) {
        for (final channel in rgb) {
          channel.pixel[pixelIndex] = 255;
        }
      } else {
        rgb[minMidMax.IndexMax].pixel[pixelIndex] = 255;
        rgb[minMidMax.IndexMin].pixel[pixelIndex] = 0;
        final r1 = pix[minMidMax.IndexMiddle] / pix[minMidMax.IndexMin];
        final r2 = pix[minMidMax.IndexMax] / pix[minMidMax.IndexMiddle];
        rgb[minMidMax.IndexMiddle].pixel[pixelIndex] = r1 > r2 ? 255 : 0;
      }
    }
  }

  return rgb.map(_filterBinary).toList();
}
