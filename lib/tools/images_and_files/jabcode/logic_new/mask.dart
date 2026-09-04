part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int _w1 = 100;
const int _w2 = 3;
const int _w3 = 3;

/// `jab_int32 applyRule1(...)`
int _applyRule1(List<int> matrix, int width, int height, int colorNumber) {
  int fp0c1, fp0c2, fp1c1, fp1c2, fp2c1, fp2c2, fp3c1, fp3c2;
  if (colorNumber == 2) {
    fp0c1 = 0; fp0c2 = 1;
    fp1c1 = 1; fp1c2 = 0;
    fp2c1 = 1; fp2c2 = 0;
    fp3c1 = 1; fp3c2 = 0;
  } else if (colorNumber == 4) {
    fp0c1 = 0; fp0c2 = 3;
    fp1c1 = 1; fp1c2 = 2;
    fp2c1 = 2; fp2c2 = 1;
    fp3c1 = 3; fp3c2 = 0;
  } else {
    fp0c1 = _fp0CoreColor; fp0c2 = 7 - _fp0CoreColor;
    fp1c1 = _fp1CoreColor; fp1c2 = 7 - _fp1CoreColor;
    fp2c1 = _fp2CoreColor; fp2c2 = 7 - _fp2CoreColor;
    fp3c1 = _fp3CoreColor; fp3c2 = 7 - _fp3CoreColor;
  }

  int score = 0;
  for (int i = 0; i < height; i++) {
    for (int j = 0; j < width; j++) {
      if (j >= 2 && j <= width - 3 && i >= 2 && i <= height - 3) {
        if (matrix[i * width + j - 2] == fp0c1 &&
            matrix[i * width + j - 1] == fp0c2 &&
            matrix[i * width + j] == fp0c1 &&
            matrix[i * width + j + 1] == fp0c2 &&
            matrix[i * width + j + 2] == fp0c1 &&
            matrix[(i - 2) * width + j] == fp0c1 &&
            matrix[(i - 1) * width + j] == fp0c2 &&
            matrix[i * width + j] == fp0c1 &&
            matrix[(i + 1) * width + j] == fp0c2 &&
            matrix[(i + 2) * width + j] == fp0c1) {
          score++;
        } else if (matrix[i * width + j - 2] == fp1c1 &&
            matrix[i * width + j - 1] == fp1c2 &&
            matrix[i * width + j] == fp1c1 &&
            matrix[i * width + j + 1] == fp1c2 &&
            matrix[i * width + j + 2] == fp1c1 &&
            matrix[(i - 2) * width + j] == fp1c1 &&
            matrix[(i - 1) * width + j] == fp1c2 &&
            matrix[i * width + j] == fp1c1 &&
            matrix[(i + 1) * width + j] == fp1c2 &&
            matrix[(i + 2) * width + j] == fp1c1) {
          score++;
        } else if (matrix[i * width + j - 2] == fp2c1 &&
            matrix[i * width + j - 1] == fp2c2 &&
            matrix[i * width + j] == fp2c1 &&
            matrix[i * width + j + 1] == fp2c2 &&
            matrix[i * width + j + 2] == fp2c1 &&
            matrix[(i - 2) * width + j] == fp2c1 &&
            matrix[(i - 1) * width + j] == fp2c2 &&
            matrix[i * width + j] == fp2c1 &&
            matrix[(i + 1) * width + j] == fp2c2 &&
            matrix[(i + 2) * width + j] == fp2c1) {
          score++;
        } else if (matrix[i * width + j - 2] == fp3c1 &&
            matrix[i * width + j - 1] == fp3c2 &&
            matrix[i * width + j] == fp3c1 &&
            matrix[i * width + j + 1] == fp3c2 &&
            matrix[i * width + j + 2] == fp3c1 &&
            matrix[(i - 2) * width + j] == fp3c1 &&
            matrix[(i - 1) * width + j] == fp3c2 &&
            matrix[i * width + j] == fp3c1 &&
            matrix[(i + 1) * width + j] == fp3c2 &&
            matrix[(i + 2) * width + j] == fp3c1) {
          score++;
        }
      }
    }
  }
  return _w1 * score;
}

/// `jab_int32 applyRule2(...)`
int _applyRule2(List<int> matrix, int width, int height) {
  int score = 0;
  for (int i = 0; i < height - 1; i++) {
    for (int j = 0; j < width - 1; j++) {
      if (matrix[i * width + j] != -1 &&
          matrix[i * width + (j + 1)] != -1 &&
          matrix[(i + 1) * width + j] != -1 &&
          matrix[(i + 1) * width + (j + 1)] != -1) {
        if (matrix[i * width + j] == matrix[i * width + (j + 1)] &&
            matrix[i * width + j] == matrix[(i + 1) * width + j] &&
            matrix[i * width + j] == matrix[(i + 1) * width + (j + 1)]) {
          score++;
        }
      }
    }
  }
  return _w2 * score;
}

/// `jab_int32 applyRule3(...)`
int _applyRule3(List<int> matrix, int width, int height) {
  int score = 0;
  for (int k = 0; k < 2; k++) {
    int maxi, maxj;
    if (k == 0) {
      maxi = height;
      maxj = width;
    } else {
      maxi = width;
      maxj = height;
    }
    for (int i = 0; i < maxi; i++) {
      int sameColorCount = 0;
      int preColor = -1;
      for (int j = 0; j < maxj; j++) {
        final curColor = k == 0 ? matrix[i * width + j] : matrix[j * width + i];
        if (curColor != -1) {
          if (curColor == preColor) {
            sameColorCount++;
          } else {
            if (sameColorCount >= 5) score += _w3 + (sameColorCount - 5);
            sameColorCount = 1;
            preColor = curColor;
          }
        } else {
          if (sameColorCount >= 5) score += _w3 + (sameColorCount - 5);
          sameColorCount = 0;
          preColor = -1;
        }
      }
      if (sameColorCount >= 5) score += _w3 + (sameColorCount - 5);
    }
  }
  return score;
}

/// `jab_int32 evaluateMask(...)`
int _evaluateMask(List<int> matrix, int width, int height, int colorNumber) {
  return _applyRule1(matrix, width, height, colorNumber) +
      _applyRule2(matrix, width, height) +
      _applyRule3(matrix, width, height);
}

/// Wendet die Masken-Formel für [maskType] auf den Farbindex an (aus dem
/// `switch(mask_type)` in `maskSymbols`/`demaskSymbol` extrahiert, da beide
/// exakt dieselbe Formel nutzen).
int _applyMaskFormula(int index, int maskType, int x, int y, int colorNumber) {
  switch (maskType) {
    case 0:
      return index ^ ((x + y) % colorNumber);
    case 1:
      return index ^ (x % colorNumber);
    case 2:
      return index ^ (y % colorNumber);
    case 3:
      return index ^ ((x ~/ 2 + y ~/ 3) % colorNumber);
    case 4:
      return index ^ ((x ~/ 3 + y ~/ 2) % colorNumber);
    case 5:
      return index ^ (((x + y) ~/ 2 + (x + y) ~/ 3) % colorNumber);
    case 6:
      return index ^ (((x * x * y) % 7 + (2 * x * x + 2 * y) % 19) % colorNumber);
    case 7:
      return index ^ (((x * y * y) % 5 + (2 * x + y * y) % 13) % colorNumber);
    default:
      return index;
  }
}

/// `void maskSymbols(jab_encode* enc, jab_int32 mask_type, jab_int32* masked, jab_code* cp)`
///
/// Wenn [masked] und [cp] gegeben sind, wird in [masked] (Größe
/// `cp.codeSize.x * cp.codeSize.y`) geschrieben; sonst wird direkt in
/// `enc.symbols[k].matrix` maskiert (entspricht dem `masked==NULL`-Zweig im
/// Original).
void _maskSymbols(_JabEncode enc, int maskType, List<int>? masked, _JabCode? cp) {
  for (int k = 0; k < enc.symbolNumber; k++) {
    int startx = 0, starty = 0;
    if (masked != null && cp != null) {
      final col = _jabSymbolPos[enc.symbolPositions[k]].x - cp.minX;
      final row = _jabSymbolPos[enc.symbolPositions[k]].y - cp.minY;
      for (int c = 0; c < col; c++) {
        startx += cp.colWidth[c];
      }
      for (int r = 0; r < row; r++) {
        starty += cp.rowHeight[r];
      }
    }
    final symbol = enc.symbols[k];
    final symbolWidth = symbol.sideSize.x;
    final symbolHeight = symbol.sideSize.y;

    for (int y = 0; y < symbolHeight; y++) {
      for (int x = 0; x < symbolWidth; x++) {
        int index = symbol.matrix![y * symbolWidth + x];
        if (symbol.dataMap![y * symbolWidth + x] != 0) {
          index = _applyMaskFormula(index, maskType, x, y, enc.colorNumber);
          if (masked != null && cp != null) {
            masked[(y + starty) * cp.codeSize.x + (x + startx)] = index;
          } else {
            symbol.matrix![y * symbolWidth + x] = index & 0xFF;
          }
        } else {
          if (masked != null && cp != null) {
            masked[(y + starty) * cp.codeSize.x + (x + startx)] = index; // copy non-data module
          }
        }
      }
    }
  }
}

/// `jab_int32 maskCode(jab_encode* enc, jab_code* cp)`
/// Gibt den gewählten Mask-Typ zurück (-1 bei Fehler, hier praktisch nie).
int _maskCode(_JabEncode enc, _JabCode cp) {
  int maskType = 0;
  int minPenaltyScore = 10000;

  final masked = List<int>.filled(cp.codeSize.x * cp.codeSize.y, -1);

  for (int t = 0; t < _numberOfMaskPatterns; t++) {
    for (int i = 0; i < masked.length; i++) {
      masked[i] = -1;
    }
    _maskSymbols(enc, t, masked, cp);
    final penaltyScore = _evaluateMask(masked, cp.codeSize.x, cp.codeSize.y, enc.colorNumber);
    if (penaltyScore < minPenaltyScore) {
      maskType = t;
      minPenaltyScore = penaltyScore;
    }
  }

  _maskSymbols(enc, maskType, null, null);
  return maskType;
}

/// `void demaskSymbol(jab_data* data, jab_byte* data_map, jab_vector2d symbol_size, jab_int32 mask_type, jab_int32 color_number)`
void _demaskSymbol(_JabData data, Uint8List dataMap, _JabVector2d symbolSize,
    int maskType, int colorNumber) {
  final symbolWidth = symbolSize.x;
  final symbolHeight = symbolSize.y;
  int count = 0;
  for (int x = 0; x < symbolWidth; x++) {
    for (int y = 0; y < symbolHeight; y++) {
      if (dataMap[y * symbolWidth + x] == 0) {
        if (count > data.length - 1) return;
        int index = data.data[count];
        index = _applyMaskFormula(index, maskType, x, y, colorNumber);
        data.data[count] = index & 0xFF;
        count++;
      }
    }
  }
}
