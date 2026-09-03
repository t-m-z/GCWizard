part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

double _dist(double x1, double y1, double x2, double y2) =>
    math.sqrt((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2));

/// `void copyAndInterpolateSubblockFrom16To32(...)`
void copyAndInterpolateSubblockFrom16To32(Uint8List palette, int dstOffset, int srcOffset) {
  palette.setRange(dstOffset + 84, dstOffset + 84 + 12, palette, srcOffset + 36);
  palette.setRange(dstOffset + 60, dstOffset + 60 + 12, palette, srcOffset + 24);
  palette.setRange(dstOffset + 24, dstOffset + 24 + 12, palette, srcOffset + 12);
  palette.setRange(dstOffset + 0, dstOffset + 0 + 12, palette, srcOffset + 0);

  for (int j = 0; j < 12; j++) {
    final sum = palette[dstOffset + 0 + j] + palette[dstOffset + 24 + j];
    palette[dstOffset + 12 + j] = sum ~/ 2;
  }
  for (int j = 0; j < 12; j++) {
    int sum = palette[dstOffset + 24 + j] * 2 + palette[dstOffset + 60 + j];
    palette[dstOffset + 36 + j] = sum ~/ 3;
    sum = palette[dstOffset + j] + palette[dstOffset + 60 + j] * 2;
    palette[dstOffset + 48 + j] = sum ~/ 3;
  }
  for (int j = 0; j < 12; j++) {
    final sum = palette[dstOffset + 60 + j] + palette[dstOffset + 84 + j];
    palette[dstOffset + 72 + j] = sum ~/ 2;
  }
}

/// `void interpolatePalette(jab_byte* palette, jab_int32 color_number)`
void interpolatePalette(Uint8List palette, int colorNumber) {
  for (int i = 0; i < colorPaletteNumber; i++) {
    final offset = colorNumber * 3 * i;
    if (colorNumber == 128) {
      palette.setRange(offset + 336, offset + 336 + 48, palette, offset + 144);
      palette.setRange(offset + 240, offset + 240 + 48, palette, offset + 96);
      palette.setRange(offset + 96, offset + 96 + 48, palette, offset + 48);

      for (int j = 0; j < 48; j++) {
        final sum = palette[offset + 0 + j] + palette[offset + 96 + j];
        palette[offset + 48 + j] = sum ~/ 2;
      }
      for (int j = 0; j < 48; j++) {
        int sum = palette[offset + 96 + j] * 2 + palette[offset + 240 + j];
        palette[offset + 144 + j] = sum ~/ 3;
        sum = palette[offset + 96 + j] + palette[offset + 240 + j] * 2;
        palette[offset + 192 + j] = sum ~/ 3;
      }
      for (int j = 0; j < 48; j++) {
        final sum = palette[offset + 240 + j] + palette[offset + 336 + j];
        palette[offset + 288 + j] = sum ~/ 2;
      }
    } else if (colorNumber == 256) {
      copyAndInterpolateSubblockFrom16To32(palette, offset + 672, offset + 144);
      copyAndInterpolateSubblockFrom16To32(palette, offset + 480, offset + 96);
      copyAndInterpolateSubblockFrom16To32(palette, offset + 192, offset + 48);
      copyAndInterpolateSubblockFrom16To32(palette, offset + 0, offset + 0);

      for (int j = 0; j < 96; j++) {
        final sum = palette[offset + 0 + j] + palette[offset + 192 + j];
        palette[offset + 96 + j] = sum ~/ 2;
      }
      for (int j = 0; j < 96; j++) {
        int sum = palette[offset + 192 + j] * 2 + palette[offset + 480 + j];
        palette[offset + 288 + j] = sum ~/ 3;
        sum = palette[offset + 192 + j] + palette[offset + 480 + j] * 2;
        palette[offset + 384 + j] = sum ~/ 3;
      }
      for (int j = 0; j < 96; j++) {
        final sum = palette[offset + 480 + j] + palette[offset + 672 + j];
        palette[offset + 576 + j] = sum ~/ 2;
      }
    } else {
      return;
    }
  }
}

/// `void writeColorPalette(...)`
void writeColorPalette(
    JabBitmap matrix, JabDecodedSymbol symbol, int pIndex, int colorIndex, int x, int y) {
  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  final mtxBytesPerPixel = matrix.bitsPerPixel ~/ 8;
  final mtxBytesPerRow = matrix.width * mtxBytesPerPixel;

  final paletteOffset = colorNumber * 3 * pIndex;
  final mtxOffset = y * mtxBytesPerRow + x * mtxBytesPerPixel;
  symbol.palette![paletteOffset + colorIndex * 3 + 0] = matrix.pixel[mtxOffset + 0];
  symbol.palette![paletteOffset + colorIndex * 3 + 1] = matrix.pixel[mtxOffset + 1];
  symbol.palette![paletteOffset + colorIndex * 3 + 2] = matrix.pixel[mtxOffset + 2];
}

/// `void getColorPalettePosInFP(...)` – Rückgabe `[p1, p2]`.
List<JabVector2d> getColorPalettePosInFP(int pIndex, int matrixWidth, int matrixHeight) {
  late JabVector2d p1, p2;
  switch (pIndex) {
    case 0:
      p1 = JabVector2d(distanceToBorder - 1, distanceToBorder - 1);
      p2 = JabVector2d(p1.x + 1, p1.y);
      break;
    case 1:
      p1 = JabVector2d(matrixWidth - distanceToBorder, distanceToBorder - 1);
      p2 = JabVector2d(p1.x - 1, p1.y);
      break;
    case 2:
      p1 = JabVector2d(matrixWidth - distanceToBorder, matrixHeight - distanceToBorder);
      p2 = JabVector2d(p1.x - 1, p1.y);
      break;
    case 3:
    default:
      p1 = JabVector2d(distanceToBorder - 1, matrixHeight - distanceToBorder);
      p2 = JabVector2d(p1.x + 1, p1.y);
      break;
  }
  return [p1, p2];
}

/// `jab_int32 readColorPaletteInMaster(...)`
/// [xy] ist der veränderliche Out-Parameter `[x, y]`, [moduleCountRef]
/// ein 1-elementiges Out-Array für `module_count`.
int readColorPaletteInMaster(JabBitmap matrix, JabDecodedSymbol symbol, Uint8List dataMap,
    List<int> moduleCountRef, List<int> xy) {
  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  symbol.palette = Uint8List(colorNumber * 3 * colorPaletteNumber);

  int colorIndex;
  for (int i = 0; i < colorPaletteNumber; i++) {
    final p = getColorPalettePosInFP(i, matrix.width, matrix.height);
    colorIndex = masterPalettePlacementIndex[i][0] % colorNumber;
    writeColorPalette(matrix, symbol, i, colorIndex, p[0].x, p[0].y);
    colorIndex = masterPalettePlacementIndex[i][1] % colorNumber;
    writeColorPalette(matrix, symbol, i, colorIndex, p[1].x, p[1].y);
  }

  int colorCounter = 2;
  while (colorCounter < math.min(colorNumber, 64)) {
    colorIndex = masterPalettePlacementIndex[0][colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 0, colorIndex, xy[0], xy[1]);
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);

    colorIndex = masterPalettePlacementIndex[1][colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 1, colorIndex, xy[0], xy[1]);
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);

    colorIndex = masterPalettePlacementIndex[2][colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 2, colorIndex, xy[0], xy[1]);
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);

    colorIndex = masterPalettePlacementIndex[3][colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 3, colorIndex, xy[0], xy[1]);
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);

    colorCounter++;
  }

  if (colorNumber > 64) {
    interpolatePalette(symbol.palette!, colorNumber);
  }
  return jabSuccess;
}

/// `jab_int32 readColorPaletteInSlave(...)`
int readColorPaletteInSlave(JabBitmap matrix, JabDecodedSymbol symbol, Uint8List dataMap) {
  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  symbol.palette = Uint8List(colorNumber * 3 * colorPaletteNumber);

  int colorIndex;
  for (int i = 0; i < colorPaletteNumber; i++) {
    final p = getColorPalettePosInFP(i, matrix.width, matrix.height);
    colorIndex = slavePalettePlacementIndex[0] % colorNumber;
    writeColorPalette(matrix, symbol, i, colorIndex, p[0].x, p[0].y);
    colorIndex = slavePalettePlacementIndex[1] % colorNumber;
    writeColorPalette(matrix, symbol, i, colorIndex, p[1].x, p[1].y);
  }

  int colorCounter = 2;
  while (colorCounter < math.min(colorNumber, 64)) {
    int px, py;
    final pos = slavePalettePosition[colorCounter - 2];

    px = pos.x;
    py = pos.y;
    colorIndex = slavePalettePlacementIndex[colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 0, colorIndex, px, py);
    dataMap[py * matrix.width + px] = 1;

    px = matrix.width - 1 - pos.y;
    py = pos.x;
    colorIndex = slavePalettePlacementIndex[colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 1, colorIndex, px, py);
    dataMap[py * matrix.width + px] = 1;

    px = matrix.width - 1 - pos.x;
    py = matrix.height - 1 - pos.y;
    colorIndex = slavePalettePlacementIndex[colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 2, colorIndex, px, py);
    dataMap[py * matrix.width + px] = 1;

    px = pos.y;
    py = matrix.height - 1 - pos.x;
    colorIndex = slavePalettePlacementIndex[colorCounter] % colorNumber;
    writeColorPalette(matrix, symbol, 3, colorIndex, px, py);
    dataMap[py * matrix.width + px] = 1;

    colorCounter++;
  }

  if (colorNumber > 64) {
    interpolatePalette(symbol.palette!, colorNumber);
  }
  return jabSuccess;
}

/// `jab_int32 getNearestPalette(...)`
int getNearestPalette(JabBitmap matrix, int x, int y) {
  final px = List<int>.filled(colorPaletteNumber, 0);
  final py = List<int>.filled(colorPaletteNumber, 0);
  px[0] = distanceToBorder - 1 + 3;
  py[0] = distanceToBorder - 1;
  px[1] = matrix.width - distanceToBorder - 3;
  py[1] = distanceToBorder - 1;
  px[2] = matrix.width - distanceToBorder - 3;
  py[2] = matrix.height - distanceToBorder;
  px[3] = distanceToBorder - 1 + 3;
  py[3] = matrix.height - distanceToBorder;

  double min = _dist(0, 0, matrix.width.toDouble(), matrix.height.toDouble());
  int pIndex = 0;
  for (int i = 0; i < colorPaletteNumber; i++) {
    final dist = _dist(x.toDouble(), y.toDouble(), px[i].toDouble(), py[i].toDouble());
    if (dist < min) {
      min = dist;
      pIndex = i;
    }
  }
  return pIndex;
}

/// `jab_byte decodeModuleHD(...)`
int decodeModuleHD(JabBitmap matrix, Uint8List? palette, int colorNumber,
    Float64List? normPalette, List<double> palThs, int x, int y) {
  final pIndex = getNearestPalette(matrix, x, y);

  final mtxBytesPerPixel = matrix.bitsPerPixel ~/ 8;
  final mtxBytesPerRow = matrix.width * mtxBytesPerPixel;
  final mtxOffset = y * mtxBytesPerRow + x * mtxBytesPerPixel;
  final rgb = [
    matrix.pixel[mtxOffset + 0],
    matrix.pixel[mtxOffset + 1],
    matrix.pixel[mtxOffset + 2],
  ];

  int index1 = 0, index2 = 0;

  if (rgb[0] < palThs[pIndex * 3 + 0] &&
      rgb[1] < palThs[pIndex * 3 + 1] &&
      rgb[2] < palThs[pIndex * 3 + 2]) {
    return 0;
  }

  if (palette != null) {
    final rgbMax = math.max(rgb[0], math.max(rgb[1], rgb[2])).toDouble();
    final r = rgb[0] / rgbMax;
    final g = rgb[1] / rgbMax;
    final b = rgb[2] / rgbMax;

    double min1 = 255 * 255 * 3, min2 = 255 * 255 * 3;
    for (int i = 0; i < colorNumber; i++) {
      final pr = normPalette![colorNumber * 4 * pIndex + i * 4 + 0];
      final pg = normPalette[colorNumber * 4 * pIndex + i * 4 + 1];
      final pb = normPalette[colorNumber * 4 * pIndex + i * 4 + 2];

      final diff = (pr - r) * (pr - r) + (pg - g) * (pg - g) + (pb - b) * (pb - b);

      if (diff < min1) {
        min2 = min1;
        index2 = index1;
        min1 = diff;
        index1 = i;
      } else if (diff < min2) {
        min2 = diff;
        index2 = i;
      }
    }

    if (index1 == 0 || index1 == 7) {
      final rgbSum = rgb[0] + rgb[1] + rgb[2];
      final p0Sum = palette[colorNumber * 3 * pIndex + 0 * 3 + 0] +
          palette[colorNumber * 3 * pIndex + 0 * 3 + 1] +
          palette[colorNumber * 3 * pIndex + 0 * 3 + 2];
      final p7Sum = palette[colorNumber * 3 * pIndex + 7 * 3 + 0] +
          palette[colorNumber * 3 * pIndex + 7 * 3 + 1] +
          palette[colorNumber * 3 * pIndex + 7 * 3 + 2];

      index1 = rgbSum < ((p0Sum + p7Sum) / 2) ? 0 : 7;
    }
  } else {
    index1 = ((rgb[0] > 100 ? 1 : 0) + (rgb[1] > 100 ? 1 : 0) + (rgb[2] > 100 ? 1 : 0)) > 1
        ? 1
        : 0;
  }
  return index1;
}

/// `jab_byte decodeModuleNc(jab_byte* rgb)`
int decodeModuleNc(List<int> rgb) {
  const thsBlack = 80;
  const thsStd = 0.08;
  if (rgb[0] < thsBlack && rgb[1] < thsBlack && rgb[2] < thsBlack) {
    return 0;
  }
  final aveVar = getAveVar(rgb);
  final std0 = math.sqrt(aveVar[1]);
  final minMidMax = getMinMax(rgb);
  final max = minMidMax[2];
  final indexMin = minMidMax[3], indexMid = minMidMax[4], indexMax = minMidMax[5];
  final std = std0 / max;

  final bits = List<int>.filled(3, 0);
  if (std > thsStd) {
    bits[indexMax] = 1;
    bits[indexMin] = 0;
    final r1 = rgb[indexMid] / rgb[indexMin];
    final r2 = rgb[indexMax] / rgb[indexMid];
    bits[indexMid] = r1 > r2 ? 1 : 0;
  } else {
    return 7;
  }
  return (bits[0] << 2) + (bits[1] << 1) + bits[2];
}

/// `void getPaletteThreshold(...)`
List<double> getPaletteThreshold(Uint8List palette, int paletteOffset, int colorNumber) {
  final ths = [0.0, 0.0, 0.0];
  int p(int i) => palette[paletteOffset + i];
  if (colorNumber == 4) {
    final cpr0 = math.max(p(0), p(3));
    final cpr1 = math.min(p(6), p(9));
    final cpg0 = math.max(p(1), p(7));
    final cpg1 = math.min(p(4), p(10));
    final cpb0 = math.max(p(8), p(11));
    final cpb1 = math.min(p(2), p(5));
    ths[0] = (cpr0 + cpr1) / 2.0;
    ths[1] = (cpg0 + cpg1) / 2.0;
    ths[2] = (cpb0 + cpb1) / 2.0;
  } else if (colorNumber == 8) {
    final cpr0 = math.max(math.max(math.max(p(0), p(3)), p(6)), p(9));
    final cpr1 = math.min(math.min(math.min(p(12), p(15)), p(18)), p(21));
    final cpg0 = math.max(math.max(math.max(p(1), p(4)), p(13)), p(16));
    final cpg1 = math.min(math.min(math.min(p(7), p(10)), p(19)), p(22));
    final cpb0 = math.max(math.max(math.max(p(2), p(8)), p(14)), p(20));
    final cpb1 = math.min(math.min(math.min(p(5), p(11)), p(17)), p(23));
    ths[0] = (cpr0 + cpr1) / 2.0;
    ths[1] = (cpg0 + cpg1) / 2.0;
    ths[2] = (cpb0 + cpb1) / 2.0;
  }
  return ths;
}

// ---------------------------------------------------------------------------
// Teil 2/n: Metadaten-Dekodierung, Rohdaten-Dekodierung, Symbol-Dekodierung
// ---------------------------------------------------------------------------

/// `jab_int32 decodeSlaveMetadata(...)`
/// Gibt die gelesene Bitlänge zurück, oder [decodeMetadataFailed].
int decodeSlaveMetadata(
    JabDecodedSymbol hostSymbol, int dockedPosition, JabData data, int offset) {
  hostSymbol.slaveMetadata[dockedPosition].nc = hostSymbol.metadata.nc;
  hostSymbol.slaveMetadata[dockedPosition].maskType = hostSymbol.metadata.maskType;
  hostSymbol.slaveMetadata[dockedPosition].dockedPosition = 0;

  int index = offset;
  int ss, se;

  if (index < 0) return decodeMetadataFailed;
  ss = data.data[index--];
  if (ss == 0) {
    hostSymbol.slaveMetadata[dockedPosition].sideVersion =
        JabVector2d(hostSymbol.metadata.sideVersion.x, hostSymbol.metadata.sideVersion.y);
  }
  if (index < 0) return decodeMetadataFailed;
  se = data.data[index--];
  if (se == 0) {
    hostSymbol.slaveMetadata[dockedPosition].ecl =
        JabVector2d(hostSymbol.metadata.ecl.x, hostSymbol.metadata.ecl.y);
  }

  if (ss == 1) {
    if ((index - 4) < 0) return decodeMetadataFailed;
    int v = 0;
    for (int i = 0; i < 5; i++) {
      v += data.data[index--] << (4 - i);
    }
    final sideVersion = v + 1;
    if (dockedPosition == 2 || dockedPosition == 3) {
      hostSymbol.slaveMetadata[dockedPosition].sideVersion =
          JabVector2d(sideVersion, hostSymbol.metadata.sideVersion.y);
    } else {
      hostSymbol.slaveMetadata[dockedPosition].sideVersion =
          JabVector2d(hostSymbol.metadata.sideVersion.x, sideVersion);
    }
  }
  if (se == 1) {
    if ((index - 5) < 0) return decodeMetadataFailed;
    int e = 0;
    for (int i = 0; i < 3; i++) {
      e += data.data[index--] << (2 - i);
    }
    final wc = e + 3;
    e = 0;
    for (int i = 0; i < 3; i++) {
      e += data.data[index--] << (2 - i);
    }
    final wr = e + 4;
    hostSymbol.slaveMetadata[dockedPosition].ecl = JabVector2d(wc, wr);

    if (wc >= wr) {
      return decodeMetadataFailed; // "Incorrect error correction parameter in slave metadata"
    }
  }
  return offset - index;
}

/// `jab_byte decodeNcModuleColor(...)`
int decodeNcModuleColor(int module1Color, int module2Color) {
  for (int i = 0; i < 8; i++) {
    if (module1Color == ncColorEncodeTable[i][0] && module2Color == ncColorEncodeTable[i][1]) {
      return i;
    }
  }
  return 8;
}

/// `jab_int32 decodeMasterMetadataPartI(...)`
/// [moduleCountRef] 1-elementiges Out-Array, [xy] `[x, y]`.
int decodeMasterMetadataPartI(JabBitmap matrix, JabDecodedSymbol symbol, Uint8List dataMap,
    List<int> moduleCountRef, List<int> xy) {
  final moduleColor = List<int>.filled(masterMetadataPart1ModuleNumber, 0);
  final mtxBytesPerPixel = matrix.bitsPerPixel ~/ 8;
  final mtxBytesPerRow = matrix.width * mtxBytesPerPixel;

  while (moduleCountRef[0] < masterMetadataPart1ModuleNumber) {
    final mtxOffset = xy[1] * mtxBytesPerRow + xy[0] * mtxBytesPerPixel;
    final rgb = decodeModuleNc([
      matrix.pixel[mtxOffset + 0],
      matrix.pixel[mtxOffset + 1],
      matrix.pixel[mtxOffset + 2],
    ]);
    if (rgb != 0 && rgb != 3 && rgb != 6) {
      return decodeMetadataFailed;
    }
    moduleColor[moduleCountRef[0]] = rgb;
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);
  }

  final bits = [
    decodeNcModuleColor(moduleColor[0], moduleColor[1]),
    decodeNcModuleColor(moduleColor[2], moduleColor[3]),
  ];
  if (bits[0] > 7 || bits[1] > 7) {
    return decodeMetadataFailed;
  }

  final part1 = Uint8List(masterMetadataPart1Length);
  int bitCount = 0;
  for (int n = 0; n < 2; n++) {
    for (int i = 0; i < 3; i++) {
      final bit = (bits[n] >> (2 - i)) & 0x01;
      part1[bitCount] = bit;
      bitCount++;
    }
  }

  if (decodeLDPChd(part1, masterMetadataPart1Length,
          masterMetadataPart1Length > 36 ? 4 : 3, 0) ==
      0) {
    return jabFailure;
  }
  symbol.metadata.nc = (part1[0] << 2) + (part1[1] << 1) + part1[2];

  return jabSuccess;
}

/// `jab_int32 decodeMasterMetadataPartII(...)`
int decodeMasterMetadataPartII(
    JabBitmap matrix,
    JabDecodedSymbol symbol,
    Uint8List dataMap,
    Float64List normPalette,
    List<double> palThs,
    List<int> moduleCountRef,
    List<int> xy) {
  final part2 = Uint8List(masterMetadataPart2Length);
  int part2BitCount = 0;
  const vLength = 10, eLength = 6;

  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  final bitsPerModule = (math.log(colorNumber) / math.log(2)).toInt();

  while (part2BitCount < masterMetadataPart2Length) {
    final bits =
        decodeModuleHD(matrix, symbol.palette, colorNumber, normPalette, palThs, xy[0], xy[1]);
    for (int i = 0; i < bitsPerModule; i++) {
      final bit = (bits >> (bitsPerModule - 1 - i)) & 0x01;
      if (part2BitCount < masterMetadataPart2Length) {
        part2[part2BitCount] = bit;
        part2BitCount++;
      } else {
        break;
      }
    }
    dataMap[xy[1] * matrix.width + xy[0]] = 1;
    moduleCountRef[0]++;
    getNextMetadataModuleInMaster(matrix.height, matrix.width, moduleCountRef[0], xy);
  }

  if (decodeLDPChd(part2, masterMetadataPart2Length,
          masterMetadataPart2Length > 36 ? 4 : 3, 0) ==
      0) {
    return decodeMetadataFailed;
  }

  int v = 0;
  for (int i = 0; i < vLength ~/ 2; i++) {
    v += part2[i] << (vLength ~/ 2 - 1 - i);
  }
  final sideVersionX = v + 1;
  v = 0;
  for (int i = 0; i < vLength ~/ 2; i++) {
    v += part2[i + vLength ~/ 2] << (vLength ~/ 2 - 1 - i);
  }
  final sideVersionY = v + 1;
  symbol.metadata.sideVersion = JabVector2d(sideVersionX, sideVersionY);

  int bitIndex = vLength;
  int e = 0;
  for (int i = bitIndex; i < (bitIndex + eLength ~/ 2); i++) {
    e += part2[i] << (eLength ~/ 2 - 1 - (i - bitIndex));
  }
  final wc = e + 3;
  e = 0;
  for (int i = bitIndex; i < (bitIndex + eLength ~/ 2); i++) {
    e += part2[i + eLength ~/ 2] << (eLength ~/ 2 - 1 - (i - bitIndex));
  }
  final wr = e + 4;
  symbol.metadata.ecl = JabVector2d(wc, wr);

  bitIndex = vLength + eLength;
  symbol.metadata.maskType = (part2[bitIndex + 0] << 2) + (part2[bitIndex + 1] << 1) + part2[bitIndex + 2];
  symbol.metadata.dockedPosition = 0;

  symbol.sideSize = JabVector2d(
      version2size(symbol.metadata.sideVersion.x), version2size(symbol.metadata.sideVersion.y));
  if (matrix.width != symbol.sideSize.x || matrix.height != symbol.sideSize.y) {
    return jabFailure; // "Primary symbol matrix size does not match the metadata"
  }
  if (wc >= wr) {
    return decodeMetadataFailed; // "Incorrect error correction parameter in primary symbol metadata"
  }
  return jabSuccess;
}

/// `jab_data* readRawModuleData(...)`
JabData readRawModuleData(JabBitmap matrix, JabDecodedSymbol symbol, Uint8List dataMap,
    Float64List normPalette, List<double> palThs) {
  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  int moduleCount = 0;
  final data = Uint8List(matrix.width * matrix.height);

  for (int j = 0; j < matrix.width; j++) {
    for (int i = 0; i < matrix.height; i++) {
      if (dataMap[i * matrix.width + j] == 0) {
        final bits =
            decodeModuleHD(matrix, symbol.palette, colorNumber, normPalette, palThs, j, i);
        data[moduleCount] = bits;
        moduleCount++;
      }
    }
  }
  return JabData(moduleCount, data);
}

/// `jab_data* rawModuleData2RawData(...)`
JabData rawModuleData2RawData(JabData rawModuleData, int bitsPerModule) {
  final rawData = Uint8List(rawModuleData.length * bitsPerModule);
  for (int i = 0; i < rawModuleData.length; i++) {
    for (int j = 0; j < bitsPerModule; j++) {
      rawData[i * bitsPerModule + j] =
          (rawModuleData.data[i] >> (bitsPerModule - 1 - j)) & 0x01;
    }
  }
  return JabData(rawModuleData.length * bitsPerModule, rawData);
}

/// `void fillDataMap(...)`
void fillDataMap(Uint8List dataMap, int width, int height, int type) {
  final sideVerXIndex = size2version(width) - 1;
  final sideVerYIndex = size2version(height) - 1;
  final numberOfApX = jabApNum[sideVerXIndex];
  final numberOfApY = jabApNum[sideVerYIndex];

  void setm(int y, int x) => dataMap[y * width + x] = 1;

  for (int i = 0; i < numberOfApY; i++) {
    for (int j = 0; j < numberOfApX; j++) {
      final xOffset = jabApPos[sideVerXIndex][j] - 1;
      final yOffset = jabApPos[sideVerYIndex][i] - 1;

      setm(yOffset, xOffset);
      setm(yOffset, xOffset - 1);
      setm(yOffset, xOffset + 1);
      setm(yOffset - 1, xOffset);
      setm(yOffset + 1, xOffset);

      if (i == 0 && (j == 0 || j == numberOfApX - 1)) {
        setm(yOffset - 1, xOffset - 1);
        setm(yOffset + 1, xOffset + 1);
        if (type == 0) {
          setm(yOffset - 2, xOffset - 2);
          setm(yOffset - 2, xOffset - 1);
          setm(yOffset - 2, xOffset);
          setm(yOffset - 1, xOffset - 2);
          setm(yOffset, xOffset - 2);

          setm(yOffset + 2, xOffset + 2);
          setm(yOffset + 2, xOffset + 1);
          setm(yOffset + 2, xOffset);
          setm(yOffset + 1, xOffset + 2);
          setm(yOffset, xOffset + 2);
        }
      } else if (i == numberOfApY - 1 && (j == 0 || j == numberOfApX - 1)) {
        setm(yOffset - 1, xOffset + 1);
        setm(yOffset + 1, xOffset - 1);
        if (type == 0) {
          setm(yOffset - 2, xOffset + 2);
          setm(yOffset - 2, xOffset + 1);
          setm(yOffset - 2, xOffset);
          setm(yOffset - 1, xOffset + 2);
          setm(yOffset, xOffset + 2);

          setm(yOffset + 2, xOffset - 2);
          setm(yOffset + 2, xOffset - 1);
          setm(yOffset + 2, xOffset);
          setm(yOffset + 1, xOffset - 2);
          setm(yOffset, xOffset - 2);
        }
      } else {
        if ((i % 2 == 0 && j % 2 == 0) || (i % 2 == 1 && j % 2 == 1)) {
          setm(yOffset - 1, xOffset - 1);
          setm(yOffset + 1, xOffset + 1);
        } else {
          setm(yOffset - 1, xOffset + 1);
          setm(yOffset + 1, xOffset - 1);
        }
      }
    }
  }
}

/// `void loadDefaultMasterMetadata(...)`
void loadDefaultMasterMetadata(JabBitmap matrix, JabDecodedSymbol symbol) {
  symbol.metadata.defaultMode = true;
  symbol.metadata.nc = defaultModuleColorMode;
  symbol.metadata.ecl =
      JabVector2d(ecclevel2wcwr[defaultEccLevel][0], ecclevel2wcwr[defaultEccLevel][1]);
  symbol.metadata.maskType = defaultMaskingReference;
  symbol.metadata.dockedPosition = 0;
  symbol.metadata.sideVersion =
      JabVector2d(size2version(matrix.width), size2version(matrix.height));
}

/// `void normalizeColorPalette(...)`
Float64List normalizeColorPalette(JabDecodedSymbol symbol, int colorNumber) {
  final normPalette = Float64List(colorNumber * 4 * colorPaletteNumber);
  for (int i = 0; i < colorNumber * colorPaletteNumber; i++) {
    final rgbMax = math
        .max(symbol.palette![i * 3 + 0],
            math.max(symbol.palette![i * 3 + 1], symbol.palette![i * 3 + 2]))
        .toDouble();
    normPalette[i * 4 + 0] = symbol.palette![i * 3 + 0] / rgbMax;
    normPalette[i * 4 + 1] = symbol.palette![i * 3 + 1] / rgbMax;
    normPalette[i * 4 + 2] = symbol.palette![i * 3 + 2] / rgbMax;
    normPalette[i * 4 + 3] =
        ((symbol.palette![i * 3 + 0] + symbol.palette![i * 3 + 1] + symbol.palette![i * 3 + 2]) /
                3.0) /
            255.0;
  }
  return normPalette;
}

/// `jab_int32 decodeSymbol(...)`
int decodeSymbol(JabBitmap matrix, JabDecodedSymbol symbol, Uint8List dataMap,
    Float64List normPalette, List<double> palThs, int type) {
  fillDataMap(dataMap, matrix.width, matrix.height, type);

  final rawModuleData = readRawModuleData(matrix, symbol, dataMap, normPalette, palThs);

  demaskSymbol(rawModuleData, dataMap, symbol.sideSize, symbol.metadata.maskType,
      math.pow(2, symbol.metadata.nc + 1).toInt());

  final rawData = rawModuleData2RawData(rawModuleData, symbol.metadata.nc + 1);

  final wc = symbol.metadata.ecl.x;
  final wr = symbol.metadata.ecl.y;
  final pg = (rawData.length ~/ wr) * wr;
  final pn = pg * (wr - wc) ~/ wr;

  rawData.length = pg;
  deinterleaveData(rawData);

  if (decodeLDPChd(rawData.data, pg, symbol.metadata.ecl.x, symbol.metadata.ecl.y) != pn) {
    return jabFailure; // "LDPC decoding for data in symbol failed"
  }

  int metadataOffset = pn - 1;
  while (rawData.data[metadataOffset] == 0) {
    metadataOffset--;
  }
  metadataOffset--;

  symbol.metadata.dockedPosition = 0;
  for (int i = 0; i < 4; i++) {
    if (type == 1) {
      if (i == symbol.hostPosition) continue;
    }
    symbol.metadata.dockedPosition += rawData.data[metadataOffset--] << (3 - i);
  }

  for (int i = 0; i < 4; i++) {
    if (symbol.metadata.dockedPosition & (0x08 >> i) != 0) {
      final readBitLength = decodeSlaveMetadata(symbol, i, rawData, metadataOffset);
      if (readBitLength == decodeMetadataFailed) {
        return decodeMetadataFailed;
      }
      metadataOffset -= readBitLength;
    }
  }

  final netDataLength = metadataOffset + 1;
  symbol.data = JabData(netDataLength, Uint8List.sublistView(rawData.data, 0, netDataLength));

  return jabSuccess;
}

/// `jab_int32 decodeMaster(jab_bitmap* matrix, jab_decoded_symbol* symbol)`
int decodeMaster(JabBitmap matrix, JabDecodedSymbol symbol) {
  final dataMap = Uint8List(matrix.width * matrix.height);

  final xy = [masterMetadataX, masterMetadataY];
  final moduleCountRef = [0];

  final decodePartIRet = decodeMasterMetadataPartI(matrix, symbol, dataMap, moduleCountRef, xy);
  bool defaultLoaded = false;
  if (decodePartIRet == jabFailure) {
    return jabFailure;
  }
  if (decodePartIRet == decodeMetadataFailed) {
    xy[0] = masterMetadataX;
    xy[1] = masterMetadataY;
    moduleCountRef[0] = 0;
    dataMap.fillRange(0, dataMap.length, 0);
    loadDefaultMasterMetadata(matrix, symbol);
    defaultLoaded = true;
  }

  if (readColorPaletteInMaster(matrix, symbol, dataMap, moduleCountRef, xy) < 0) {
    return jabFailure; // "Reading color palettes in master symbol failed"
  }

  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  final normPalette = normalizeColorPalette(symbol, colorNumber);

  final palThs = List<double>.filled(3 * colorPaletteNumber, 0);
  for (int i = 0; i < colorPaletteNumber; i++) {
    final t = getPaletteThreshold(symbol.palette!, (colorNumber * 3) * i, colorNumber);
    palThs[i * 3 + 0] = t[0];
    palThs[i * 3 + 1] = t[1];
    palThs[i * 3 + 2] = t[2];
  }

  if (!defaultLoaded) {
    if (decodeMasterMetadataPartII(matrix, symbol, dataMap, normPalette, palThs,
            moduleCountRef, xy) <=
        0) {
      return jabFailure;
    }
  }

  return decodeSymbol(matrix, symbol, dataMap, normPalette, palThs, 0);
}

/// `jab_int32 decodeSlave(jab_bitmap* matrix, jab_decoded_symbol* symbol)`
int decodeSlave(JabBitmap matrix, JabDecodedSymbol symbol) {
  final dataMap = Uint8List(matrix.width * matrix.height);

  if (readColorPaletteInSlave(matrix, symbol, dataMap) < 0) {
    return fatalError; // "Reading color palettes in slave symbol failed"
  }

  final colorNumber = math.pow(2, symbol.metadata.nc + 1).toInt();
  final normPalette = normalizeColorPalette(symbol, colorNumber);

  final palThs = List<double>.filled(3 * colorPaletteNumber, 0);
  for (int i = 0; i < colorPaletteNumber; i++) {
    final t = getPaletteThreshold(symbol.palette!, i * 3, colorNumber);
    palThs[i * 3 + 0] = t[0];
    palThs[i * 3 + 1] = t[1];
    palThs[i * 3 + 2] = t[2];
  }

  return decodeSymbol(matrix, symbol, dataMap, normPalette, palThs, 1);
}

/// `jab_int32 readData(...)` – Rückgabe `[gelesene Länge, Wert]`.
List<int> readData(JabData data, int start, int length) {
  int i;
  int val = 0;
  for (i = start; i < (start + length) && i < data.length; i++) {
    val += data.data[i] << (length - 1 - (i - start));
  }
  return [i - start, val];
}

/// `jab_data* decodeData(jab_data* bits)`
JabData? decodeData(JabData bits) {
  final decodedBytes = Uint8List(bits.length);

  int mode = JabEncodeMode.upper;
  int preMode = JabEncodeMode.none;
  int index = 0;
  int count = 0;

  while (index < bits.length) {
    bool flag = false;
    int value = 0;
    int n;
    if (mode != JabEncodeMode.byte) {
      final r = readData(bits, index, characterSize[mode]);
      n = r[0];
      value = r[1];
      if (n < characterSize[mode]) break;
      index += characterSize[mode];
    }

    switch (mode) {
      case JabEncodeMode.upper:
        if (value <= 26) {
          decodedBytes[count++] = jabDecodingTableUpper[value];
          if (preMode != JabEncodeMode.none) mode = preMode;
        } else {
          switch (value) {
            case 27:
              mode = JabEncodeMode.punct;
              preMode = JabEncodeMode.upper;
              break;
            case 28:
              mode = JabEncodeMode.lower;
              preMode = JabEncodeMode.none;
              break;
            case 29:
              mode = JabEncodeMode.numeric;
              preMode = JabEncodeMode.none;
              break;
            case 30:
              mode = JabEncodeMode.alphanumeric;
              preMode = JabEncodeMode.none;
              break;
            case 31:
              final r = readData(bits, index, 2);
              if (r[0] < 2) {
                flag = true;
                break;
              }
              index += 2;
              value = r[1];
              switch (value) {
                case 0:
                  mode = JabEncodeMode.byte;
                  preMode = JabEncodeMode.upper;
                  break;
                case 1:
                  mode = JabEncodeMode.mixed;
                  preMode = JabEncodeMode.upper;
                  break;
                case 2:
                  mode = JabEncodeMode.eci;
                  preMode = JabEncodeMode.none;
                  break;
                case 3:
                  flag = true;
                  break;
              }
              break;
            default:
              return null; // "Invalid value decoded"
          }
        }
        break;

      case JabEncodeMode.lower:
        if (value <= 26) {
          decodedBytes[count++] = jabDecodingTableLower[value];
          if (preMode != JabEncodeMode.none) mode = preMode;
        } else {
          switch (value) {
            case 27:
              mode = JabEncodeMode.punct;
              preMode = JabEncodeMode.lower;
              break;
            case 28:
              mode = JabEncodeMode.upper;
              preMode = JabEncodeMode.lower;
              break;
            case 29:
              mode = JabEncodeMode.numeric;
              preMode = JabEncodeMode.none;
              break;
            case 30:
              mode = JabEncodeMode.alphanumeric;
              preMode = JabEncodeMode.none;
              break;
            case 31:
              final r = readData(bits, index, 2);
              if (r[0] < 2) {
                flag = true;
                break;
              }
              index += 2;
              value = r[1];
              switch (value) {
                case 0:
                  mode = JabEncodeMode.byte;
                  preMode = JabEncodeMode.lower;
                  break;
                case 1:
                  mode = JabEncodeMode.mixed;
                  preMode = JabEncodeMode.lower;
                  break;
                case 2:
                  mode = JabEncodeMode.upper;
                  preMode = JabEncodeMode.none;
                  break;
                case 3:
                  mode = JabEncodeMode.fnc1;
                  preMode = JabEncodeMode.none;
                  break;
              }
              break;
            default:
              return null;
          }
        }
        break;

      case JabEncodeMode.numeric:
        if (value <= 12) {
          decodedBytes[count++] = jabDecodingTableNumeric[value];
          if (preMode != JabEncodeMode.none) mode = preMode;
        } else {
          switch (value) {
            case 13:
              mode = JabEncodeMode.punct;
              preMode = JabEncodeMode.numeric;
              break;
            case 14:
              mode = JabEncodeMode.upper;
              preMode = JabEncodeMode.none;
              break;
            case 15:
              final r = readData(bits, index, 2);
              if (r[0] < 2) {
                flag = true;
                break;
              }
              index += 2;
              value = r[1];
              switch (value) {
                case 0:
                  mode = JabEncodeMode.byte;
                  preMode = JabEncodeMode.numeric;
                  break;
                case 1:
                  mode = JabEncodeMode.mixed;
                  preMode = JabEncodeMode.numeric;
                  break;
                case 2:
                  mode = JabEncodeMode.upper;
                  preMode = JabEncodeMode.numeric;
                  break;
                case 3:
                  mode = JabEncodeMode.lower;
                  preMode = JabEncodeMode.none;
                  break;
              }
              break;
            default:
              return null;
          }
        }
        break;

      case JabEncodeMode.punct:
        if (value >= 0 && value <= 15) {
          decodedBytes[count++] = jabDecodingTablePunct[value];
          mode = preMode;
        } else {
          return null;
        }
        break;

      case JabEncodeMode.mixed:
        if (value >= 0 && value <= 31) {
          if (value == 19) {
            decodedBytes[count++] = 10;
            decodedBytes[count++] = 13;
          } else if (value == 20) {
            decodedBytes[count++] = 44;
            decodedBytes[count++] = 32;
          } else if (value == 21) {
            decodedBytes[count++] = 46;
            decodedBytes[count++] = 32;
          } else if (value == 22) {
            decodedBytes[count++] = 58;
            decodedBytes[count++] = 32;
          } else {
            decodedBytes[count++] = jabDecodingTableMixed[value];
          }
          mode = preMode;
        } else {
          return null;
        }
        break;

      case JabEncodeMode.alphanumeric:
        if (value <= 62) {
          decodedBytes[count++] = jabDecodingTableAlphanumeric[value];
          if (preMode != JabEncodeMode.none) mode = preMode;
        } else if (value == 63) {
          final r = readData(bits, index, 2);
          if (r[0] < 2) {
            flag = true;
            break;
          }
          index += 2;
          value = r[1];
          switch (value) {
            case 0:
              mode = JabEncodeMode.byte;
              preMode = JabEncodeMode.alphanumeric;
              break;
            case 1:
              mode = JabEncodeMode.mixed;
              preMode = JabEncodeMode.alphanumeric;
              break;
            case 2:
              mode = JabEncodeMode.punct;
              preMode = JabEncodeMode.alphanumeric;
              break;
            case 3:
              mode = JabEncodeMode.upper;
              preMode = JabEncodeMode.none;
              break;
          }
        } else {
          return null;
        }
        break;

      case JabEncodeMode.byte:
        {
          var r = readData(bits, index, 4);
          if (r[0] < 4) {
            return null; // "Not enough bits to decode"
          }
          index += 4;
          value = r[1];
          if (value == 0) {
            r = readData(bits, index, 13);
            if (r[0] < 13) {
              return null;
            }
            value = r[1] + 15 + 1;
            index += 13;
          }
          final byteLength = value;
          for (int i = 0; i < byteLength; i++) {
            r = readData(bits, index, 8);
            if (r[0] < 8) {
              return null;
            }
            index += 8;
            decodedBytes[count++] = r[1];
          }
          mode = preMode;
          break;
        }

      case JabEncodeMode.eci:
        index += bits.length;
        break;
      case JabEncodeMode.fnc1:
        index += bits.length;
        break;
      case JabEncodeMode.none:
      default:
        index += bits.length;
        break;
    }
    if (flag) break;
  }

  return JabData(count, Uint8List.sublistView(decodedBytes, 0, count));
}
