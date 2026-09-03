/// 1:1-Portierung von `ldpc.c` / `ldpc.h`.
///
/// Bit-gepackte Matrizen werden wie im Original als flache Int32-Arrays
/// gehalten (ein Int32 = 32 Bits, MSB-first: Bit 0 der Zeile steht im
/// höchstwertigsten Bit). `Int32List` in Dart hat exakt die Wrap-around-
/// Semantik von `int32_t` in C, wodurch sich die Original-Bit-Tricks 1:1
/// übertragen lassen.
///
/// Nicht portiert: `decodeMessageILL` – im Original toter Code, wird
/// nirgends aufgerufen (per grep über den gesamten Quellbaum bestätigt).
///
/// Einzige bewusste Abweichung: In `decodeMessage()` nutzt das Original bei
/// Länge < 36 ein ungeseedetes `rand()` zur zufälligen Auswahl unter
/// gleich-wahrscheinlichen Bit-Kandidaten (reine Tie-Breaking-Heuristik ohne
/// Einfluss auf Korrektheit). Dafür wird hier `dart:math`s `Random()`
/// verwendet.
part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int _lpdcMetadataSeed = 38545;
const int _lpdcMessageSeed = 785465;
//const int _uint32Max = 4294967295;

int _ceilDiv(int a, int b) => (a + b - 1) ~/ b;

/// `jab_int32 *createMatrixA(jab_int32 wc, jab_int32 wr, jab_int32 capacity)`
Int32List _createMatrixA(int wc, int wr, int capacity) {
  final int nbPcb = wr < 4 ? capacity ~/ 2 : capacity ~/ wr * wc;
  final int effwidth = _ceilDiv(capacity, 32) * 32;
  final int offset = _ceilDiv(capacity, 32);

  final matrixA = Int32List(_ceilDiv(capacity, 32) * nbPcb);
  final permutation = List<int>.generate(capacity, (i) => i);

  for (int i = 0; i < capacity ~/ wr; i++) {
    for (int j = 0; j < wr; j++) {
      final idx = i * (effwidth + wr) + j;
      matrixA[idx ~/ 32] |= 1 << (31 - (idx % 32));
    }
  }

  _setSeed(_lpdcMessageSeed);
  for (int i = 1; i < wc; i++) {
    final offIndex = i * (capacity ~/ wr);
    for (int j = 0; j < capacity; j++) {
      final pos = (_lcg64Temper() / _uint32Max * (capacity - j)).toInt();
      for (int k = 0; k < capacity ~/ wr; k++) {
        final bit = (matrixA[permutation[pos] ~/ 32 + k * offset] >>
                (31 - permutation[pos] % 32)) &
            1;
        matrixA[(offIndex + k) * offset + j ~/ 32] |= bit << (31 - j % 32);
      }
      final tmp = permutation[capacity - 1 - j];
      permutation[capacity - 1 - j] = permutation[pos];
      permutation[pos] = tmp;
    }
  }
  return matrixA;
}

/// `jab_int32 *createMetadataMatrixA(jab_int32 wc, jab_int32 capacity)`
Int32List _createMetadataMatrixA(int wc, int capacity) {
  final int nbPcb = capacity ~/ 2;
  final int offset = _ceilDiv(capacity, 32);
  final matrixA = Int32List(offset * nbPcb);
  final permutation = List<int>.generate(capacity, (i) => i);

  _setSeed(_lpdcMetadataSeed);
  int nbOnce = (capacity * nbPcb / wc + 3).toInt();
  nbOnce = nbOnce ~/ nbPcb;

  for (int i = 0; i < nbPcb; i++) {
    for (int j = 0; j < nbOnce; j++) {
      final pos = (_lcg64Temper() / _uint32Max * (capacity - j)).toInt();
      matrixA[i * offset + permutation[pos] ~/ 32] |=
          1 << (31 - permutation[pos] % 32);
      final tmp = permutation[capacity - 1 - j];
      permutation[capacity - 1 - j] = permutation[pos];
      permutation[pos] = tmp;
    }
  }
  return matrixA;
}

/// `jab_int32 GaussJordan(...)` – arbeitet in-place auf [matrixA] wie im
/// Original und gibt den Matrix-Rang zurück.
int _gaussJordan(Int32List matrixA, int wc, int wr, int capacity, bool encode) {
  final int nbPcb = wr < 4 ? capacity ~/ 2 : capacity ~/ wr * wc;
  final int offset = _ceilDiv(capacity, 32);

  final matrixH = Int32List.fromList(matrixA);
  final columnArrangement = Int32List(capacity);
  final processedColumn = Uint8List(capacity);
  final zeroLinesNb = Int32List(nbPcb);
  final swapCol = Int32List(2 * capacity);

  int zeroLines = 0;
  int loop = 0;

  for (int i = 0; i < nbPcb; i++) {
    int pivotColumn = capacity + 1;
    for (int j = 0; j < capacity; j++) {
      final bitIdx = offset * 32 * i + j;
      if ((matrixH[bitIdx ~/ 32] >> (31 - bitIdx % 32)) & 1 == 1) {
        pivotColumn = j;
        break;
      }
    }
    if (pivotColumn < capacity) {
      processedColumn[pivotColumn] = 1;
      columnArrangement[pivotColumn] = i;
      if (pivotColumn >= nbPcb) {
        swapCol[2 * loop] = pivotColumn;
        loop++;
      }

      final offIndex = pivotColumn ~/ 32;
      final offIndex1 = pivotColumn % 32;
      for (int j = 0; j < nbPcb; j++) {
        if (((matrixH[offIndex + j * offset] >> (31 - offIndex1)) & 1 == 1) &&
            j != i) {
          for (int k = 0; k < offset; k++) {
            matrixH[k + offset * j] ^= matrixH[k + offset * i];
          }
        }
      }
    } else {
      zeroLinesNb[zeroLines] = i;
      zeroLines++;
    }
  }

  final matrixRank = nbPcb - zeroLines;
  int loop2 = 0;
  for (int i = matrixRank; i < nbPcb; i++) {
    if (columnArrangement[i] > 0) {
      for (int j = 0; j < nbPcb; j++) {
        if (processedColumn[j] == 0) {
          columnArrangement[j] = columnArrangement[i];
          columnArrangement[i] = 0;
          processedColumn[j] = 1;
          processedColumn[i] = 0;
          swapCol[2 * loop] = i;
          swapCol[2 * loop + 1] = j;
          columnArrangement[i] = j;
          loop++;
          loop2++;
          break;
        }
      }
    }
  }

  int loop1 = 0;
  for (int kl = 0; kl < nbPcb; kl++) {
    if (processedColumn[kl] == 0 && loop1 < loop - loop2) {
      columnArrangement[kl] = columnArrangement[swapCol[2 * loop1]];
      processedColumn[kl] = 1;
      swapCol[2 * loop1 + 1] = kl;
      loop1++;
    }
  }

  loop1 = 0;
  for (int kl = 0; kl < nbPcb; kl++) {
    if (processedColumn[kl] == 0) {
      columnArrangement[kl] = zeroLinesNb[loop1];
      loop1++;
    }
  }

  if (encode) {
    for (int i = 0; i < nbPcb; i++) {
      matrixA.setRange(
          i * offset, i * offset + offset, matrixH, columnArrangement[i] * offset);
    }
    _swapColumns(matrixA, swapCol, loop, nbPcb, offset);
  } else {
    for (int i = 0; i < nbPcb; i++) {
      matrixH.setRange(
          i * offset, i * offset + offset, matrixA, columnArrangement[i] * offset);
    }
    _swapColumns(matrixH, swapCol, loop, nbPcb, offset);
    matrixA.setRange(0, offset * nbPcb, matrixH);
  }

  return matrixRank;
}

/// Gemeinsame Spalten-Swap-Logik aus `GaussJordan`.
void _swapColumns(
    Int32List m, Int32List swapCol, int loop, int nbPcb, int offset) {
  for (int i = 0; i < loop; i++) {
    final colA = swapCol[2 * i];
    final colB = swapCol[2 * i + 1];
    for (int j = 0; j < nbPcb; j++) {
      final bitA = (m[colA ~/ 32 + j * offset] >> (31 - colA % 32)) & 1;
      final bitB = (m[colB ~/ 32 + j * offset] >> (31 - colB % 32)) & 1;
      _setBit(m, colA ~/ 32 + j * offset, 31 - colA % 32, bitB);
      _setBit(m, colB ~/ 32 + j * offset, 31 - colB % 32, bitA);
    }
  }
}

void _setBit(Int32List arr, int wordIndex, int bitPos, int value) {
  if (value != 0) {
    arr[wordIndex] |= (1 << bitPos);
  } else {
    arr[wordIndex] &= ~(1 << bitPos);
  }
}

/// `jab_int32 *createGeneratorMatrix(jab_int32* matrixA, jab_int32 capacity, jab_int32 Pn)`
Int32List _createGeneratorMatrix(Int32List matrixA, int capacity, int Pn) {
  final int effwidth = _ceilDiv(Pn, 32) * 32;
  final int offset = _ceilDiv(Pn, 32);
  final int offsetCap = _ceilDiv(capacity, 32);

  final g = Int32List(offset * capacity);

  for (int i = 0; i < Pn; i++) {
    g[(capacity - Pn + i) * offset + i ~/ 32] |= 1 << (31 - i % 32);
  }

  int matrixIndex = capacity - Pn;
  int loop = 0;

  for (int i = 0; i < (capacity - Pn) * effwidth; i++) {
    if (matrixIndex >= capacity) {
      loop++;
      matrixIndex = capacity - Pn;
    }
    if (i % effwidth < Pn) {
      final bit =
          (matrixA[matrixIndex ~/ 32 + offsetCap * loop] >> (31 - matrixIndex % 32)) &
              1;
      _setBit(g, i ~/ 32, 31 - i % 32, bit);
      matrixIndex++;
    }
  }
  return g;
}

/// `jab_data *encodeLDPC(jab_data* data, jab_int32* coderate_params)`
JabData _encodeLDPC(JabData data, List<int> coderateParams) {
  int matrixRank = 0;
  final wc = coderateParams[0];
  final wr = coderateParams[1];
  final Pn0 = data.length;
  int Pg;
  if (wr > 0) {
    Pg = (Pn0 * wr / (wr - wc)).ceil();
    Pg = wr * (Pg / wr).ceil();
  } else {
    Pg = Pn0 * 2;
  }

  int nbSubBlocks = 0;
  for (int i = 1; i < 10000; i++) {
    if (Pg ~/ i < 2700) {
      nbSubBlocks = i;
      break;
    }
  }
  int PgSubBlock, PnSubBlock;
  if (wr > 0) {
    PgSubBlock = (Pg ~/ nbSubBlocks) ~/ wr * wr;
    PnSubBlock = PgSubBlock * (wr - wc) ~/ wr;
  } else {
    PgSubBlock = Pg;
    PnSubBlock = Pn0;
  }
  int encodingIterations = Pg ~/ PgSubBlock;
  nbSubBlocks = encodingIterations;
  if (PnSubBlock * nbSubBlocks < Pn0) encodingIterations--;

  Int32List matrixA = wr > 0
      ? _createMatrixA(wc, wr, PgSubBlock)
      : _createMetadataMatrixA(wc, PgSubBlock);

  matrixRank = _gaussJordan(matrixA, wc, wr, PgSubBlock, true);
  Int32List g = _createGeneratorMatrix(matrixA, PgSubBlock, PgSubBlock - matrixRank);

  final eccData = Uint8List(Pg);

  int offset = _ceilDiv(PgSubBlock - matrixRank, 32);
  for (int iter = 0; iter < encodingIterations; iter++) {
    for (int i = 0; i < PgSubBlock; i++) {
      int temp = 0;
      int loop = 0;
      final offsetIndex = offset * i;
      for (int j = iter * PnSubBlock; j < (iter + 1) * PnSubBlock; j++) {
        final gBit = (g[offsetIndex + loop ~/ 32] >> (31 - loop % 32)) & 1;
        temp ^= gBit & (data.data[j] & 1);
        loop++;
      }
      eccData[i + iter * PgSubBlock] = temp & 1;
    }
  }

  if (encodingIterations != nbSubBlocks) {
    final start = encodingIterations * PnSubBlock;
    final lastIndex = encodingIterations * PgSubBlock;
    PgSubBlock = Pg - encodingIterations * PgSubBlock;
    PnSubBlock = PgSubBlock * (wr - wc) ~/ wr;
    final matrixA2 = _createMatrixA(wc, wr, PgSubBlock);
    matrixRank = _gaussJordan(matrixA2, wc, wr, PgSubBlock, true);
    final g2 = _createGeneratorMatrix(matrixA2, PgSubBlock, PgSubBlock - matrixRank);
    offset = _ceilDiv(PgSubBlock - matrixRank, 32);
    for (int i = 0; i < PgSubBlock; i++) {
      int temp = 0;
      int loop = 0;
      final offsetIndex = offset * i;
      for (int j = start; j < data.length; j++) {
        final gBit = (g2[offsetIndex + loop ~/ 32] >> (31 - loop % 32)) & 1;
        temp ^= gBit & (data.data[j] & 1);
        loop++;
      }
      eccData[i + lastIndex] = temp & 1;
    }
  }

  return JabData(Pg, eccData);
}

/// `jab_int32 decodeMessage(...)` – Iterative Hard-Decision-Fehlerkorrektur.
/// Modifiziert [data] in-place. Gibt `is_correct` zurück.
bool _decodeMessage(Uint8List data, Int32List matrix, int length, int height,
    int maxIter, int startPos) {
  final maxVal = Int32List(length);
  final equalMax = Int32List(length);
  final prevIndex = Int32List(length);
  final rnd = math.Random();

  bool isCorrect = true;
  int prevCount = 0;
  final offset = _ceilDiv(length, 32);

  for (int kl = 0; kl < maxIter; kl++) {
    int max = 0;
    for (int j = 0; j < height; j++) {
      int check = 0;
      for (int i = 0; i < length; i++) {
        final bit = (matrix[j * offset + i ~/ 32] >> (31 - i % 32)) & 1;
        if ((bit & (data[startPos + i] & 1)) == 1) {
          check += 1;
        }
      }
      check = check % 2;
      if (check != 0) {
        for (int k = 0; k < length; k++) {
          if ((matrix[j * offset + k ~/ 32] >> (31 - k % 32)) & 1 == 1) {
            maxVal[k]++;
          }
        }
      }
    }

    int counter = 0;
    for (int j = 0; j < length; j++) {
      bool isUsed = false;
      for (int i = 0; i < prevCount; i++) {
        if (prevIndex[i] == j) isUsed = true;
      }
      if (maxVal[j] >= max && !isUsed) {
        if (maxVal[j] != max) counter = 0;
        max = maxVal[j];
        equalMax[counter] = j;
        counter++;
      }
      maxVal[j] = 0;
    }

    if (max > 0) {
      isCorrect = false;
      if (length < 36) {
        final randTmp =
            (rnd.nextDouble() * counter).toInt().clamp(0, counter - 1);
        prevIndex[0] = startPos + equalMax[randTmp];
        data[startPos + equalMax[randTmp]] =
            (data[startPos + equalMax[randTmp]] + 1) % 2;
        prevCount = 1;
      } else {
        for (int j = 0; j < counter; j++) {
          prevIndex[j] = startPos + equalMax[j];
          data[startPos + equalMax[j]] = (data[startPos + equalMax[j]] + 1) % 2;
        }
        prevCount = counter;
      }
    } else {
      isCorrect = true;
    }

    if (!isCorrect && kl + 1 < maxIter) {
      isCorrect = true;
    } else {
      break;
    }
  }
  return isCorrect;
}

/// `jab_int32 decodeLDPChd(jab_byte* data, jab_int32 length, jab_int32 wc, jab_int32 wr)`
/// Modifiziert [data] in-place, gibt die dekodierte Datenlänge zurück
/// (0 = Fehler).
int _decodeLDPChd(Uint8List data, int length, int wcIn, int wr) {
  int wc = wcIn;
  const maxIter = 25;
  int matrixRank = 0;
  int Pn, Pg;
  if (wr > 3) {
    Pg = wr * (length ~/ wr);
    Pn = Pg * (wr - wc) ~/ wr;
  } else {
    Pg = length;
    Pn = length ~/ 2;
    wc = 2;
    if (Pn > 36) wc = 3;
  }
  final decodedDataLen = Pn;

  int nbSubBlocks = 0;
  for (int i = 1; i < 10000; i++) {
    if (Pg ~/ i < 2700) {
      nbSubBlocks = i;
      break;
    }
  }
  int PgSubBlock, PnSubBlock;
  if (wr > 3) {
    PgSubBlock = (Pg ~/ nbSubBlocks) ~/ wr * wr;
    PnSubBlock = PgSubBlock * (wr - wc) ~/ wr;
  } else {
    PgSubBlock = Pg;
    PnSubBlock = Pn;
  }
  int decodingIterations = Pg ~/ PgSubBlock;
  nbSubBlocks = decodingIterations;
  if (PnSubBlock * nbSubBlocks < Pn) decodingIterations--;

  Int32List matrixA = wr > 0
      ? _createMatrixA(wc, wr, PgSubBlock)
      : _createMetadataMatrixA(wc, PgSubBlock);
  matrixRank = _gaussJordan(matrixA, wc, wr, PgSubBlock, false);

  final oldPgSub = PgSubBlock;
  final oldPnSub = PnSubBlock;

  for (int iter = 0; iter < nbSubBlocks; iter++) {
    Int32List curMatrix = matrixA;
    int curRank = matrixRank;
    int curPgSub = PgSubBlock;

    if (decodingIterations != nbSubBlocks && iter == decodingIterations) {
      curPgSub = Pg - decodingIterations * PgSubBlock;
      PnSubBlock = curPgSub * (wr - wc) ~/ wr;
      final matrixA1 = _createMatrixA(wc, wr, curPgSub);
      curRank = _gaussJordan(matrixA1, wc, wr, curPgSub, false);
      curMatrix = matrixA1;
    }

    final offset = _ceilDiv(curPgSub, 32);
    bool isCorrect = true;
    for (int i = 0; i < curRank; i++) {
      int temp = 0;
      for (int j = 0; j < curPgSub; j++) {
        final bit = (curMatrix[i * offset + j ~/ 32] >> (31 - j % 32)) & 1;
        temp ^= bit & (data[iter * oldPgSub + j] & 1);
      }
      if (temp != 0) {
        isCorrect = false;
        break;
      }
    }

    if (!isCorrect) {
      final startPos = iter * oldPgSub;
      isCorrect =
          _decodeMessage(data, curMatrix, curPgSub, curRank, maxIter, startPos);
      isCorrect = true;
      for (int i = 0; i < curRank; i++) {
        int temp = 0;
        for (int j = 0; j < curPgSub; j++) {
          final bit = (curMatrix[i * offset + j ~/ 32] >> (31 - j % 32)) & 1;
          temp ^= bit & (data[iter * oldPgSub + j] & 1);
        }
        if (temp != 0) {
          isCorrect = false;
          break;
        }
      }
      if (!isCorrect) {
        return 0;
      }
    }

    int loop = 0;
    for (int i = iter * oldPgSub; i < iter * oldPgSub + PnSubBlock; i++) {
      data[iter * oldPnSub + loop] = data[i + curRank];
      loop++;
    }
  }
  return decodedDataLen;
}

/// `jab_int32 decodeMessageBP(...)` – Belief-Propagation (Log-Domain).
/// Modifiziert [dec] in-place ab `startPos`. Gibt `is_correct` zurück.
bool _decodeMessageBP(Float64List enc, Int32List matrix, int length,
    int checkbits, int height, int maxIter, int startPos, Uint8List dec) {
  final lambda = Float64List(length);
  final oldNuRow = Float64List(height);
  final nu = Float64List(length * height);
  final index = Int32List(length);
  final offset = _ceilDiv(length, 32);

  for (int i = length - 1; i >= length - (height - checkbits); i--) {
    enc[startPos + i] = 1.0;
    dec[startPos + i] = 0;
  }

  double meansum = 0.0;
  for (int i = 0; i < length; i++) {
    meansum += enc[startPos + i];
  }
  meansum /= length;
  double variance = 0.0;
  for (int i = 0; i < length; i++) {
    variance += (enc[startPos + i] - meansum) * (enc[startPos + i] - meansum);
  }
  variance /= (length - 1);

  for (int i = 0; i < length; i++) {
    if (dec[startPos + i] != 0) enc[startPos + i] = -enc[startPos + i];
    lambda[i] = 2.0 * enc[startPos + i] / variance;
  }

  bool isCorrect = true;
  for (int kl = 0; kl < maxIter; kl++) {
    for (int j = 0; j < height; j++) {
      double product = 1.0;
      int count = 0;
      for (int i = 0; i < length; i++) {
        if ((matrix[j * offset + i ~/ 32] >> (31 - i % 32)) & 1 == 1) {
          if (kl == 0) {
            product *= _tanh(lambda[i] * 0.5);
          } else {
            product *= _tanh(nu[j * length + i] * 0.5);
          }
          index[count] = i;
          count++;
        }
      }
      double num = 0.0, denum = 0.0;
      for (int i = 0; i < count; i++) {
        final idx = index[i];
        final bitSet =
            (matrix[j * offset + idx ~/ 32] >> (31 - idx % 32)) & 1 == 1;
        if (bitSet && _tanh(nu[j * length + idx] * 0.5) != 0.0 && kl > 0) {
          num = 1 + product / _tanh(nu[j * length + idx] * 0.5);
          denum = 1 - product / _tanh(nu[j * length + idx] * 0.5);
        } else if (bitSet && _tanh(lambda[idx] * 0.5) != 0.0 && kl == 0) {
          num = 1 + product / _tanh(lambda[idx] * 0.5);
          denum = 1 - product / _tanh(lambda[idx] * 0.5);
        } else {
          num = 1 + product;
          denum = 1 - product;
        }
        if (num == 0.0) {
          nu[j * length + idx] = -1;
        } else if (denum == 0.0) {
          nu[j * length + idx] = 1;
        } else {
          nu[j * length + idx] = math.log(num / denum);
        }
      }
    }

    for (int i = 0; i < length; i++) {
      double sum = 0.0;
      for (int k = 0; k < height; k++) {
        sum += nu[k * length + i];
        oldNuRow[k] = nu[k * length + i];
      }
      for (int k = 0; k < height; k++) {
        if ((matrix[k * offset + i ~/ 32] >> (31 - i % 32)) & 1 == 1) {
          nu[k * length + i] = lambda[i] + (sum - oldNuRow[k]);
        }
      }
      lambda[i] = 2.0 * enc[startPos + i] / variance + sum;
      dec[startPos + i] = lambda[i] < 0 ? 1 : 0;
    }

    isCorrect = true;
    for (int i = 0; i < height; i++) {
      int temp = 0;
      for (int j = 0; j < length; j++) {
        final bit = (matrix[i * offset + j ~/ 32] >> (31 - j % 32)) & 1;
        temp ^= bit & (dec[startPos + j] & 1);
      }
      if (temp != 0) {
        isCorrect = false;
        break;
      }
    }
    if (!isCorrect && kl < maxIter - 1) {
      isCorrect = true;
    } else {
      break;
    }
  }
  return isCorrect;
}

double _tanh(double x) => math.exp(2 * x).isInfinite
    ? 1.0
    : (math.exp(2 * x) - 1) / (math.exp(2 * x) + 1);

/// `jab_int32 decodeLDPC(jab_float* enc, jab_int32 length, jab_int32 wc, jab_int32 wr, jab_byte* dec)`
/// Modifiziert [dec] in-place, gibt die dekodierte Länge zurück (0 = Fehler).
int _decodeLDPC(Float64List enc, int length, int wcIn, int wr, Uint8List dec) {
  int wc = wcIn;
  const maxIter = 25;
  int matrixRank = 0;
  int Pn, Pg;
  if (wr > 3) {
    Pg = wr * (length ~/ wr);
    Pn = Pg * (wr - wc) ~/ wr;
  } else {
    Pg = length;
    Pn = length ~/ 2;
    wc = 2;
    if (Pn > 36) wc = 3;
  }
  final decodedDataLen = Pn;

  int nbSubBlocks = 0;
  for (int i = 1; i < 10000; i++) {
    if (Pg ~/ i < 2700) {
      nbSubBlocks = i;
      break;
    }
  }
  int PgSubBlock, PnSubBlock;
  if (wr > 3) {
    PgSubBlock = (Pg ~/ nbSubBlocks) ~/ wr * wr;
    PnSubBlock = PgSubBlock * (wr - wc) ~/ wr;
  } else {
    PgSubBlock = Pg;
    PnSubBlock = Pn;
  }
  int decodingIterations = Pg ~/ PgSubBlock;
  nbSubBlocks = decodingIterations;
  if (PnSubBlock * nbSubBlocks < Pn) decodingIterations--;

  Int32List matrixA = wr > 0
      ? _createMatrixA(wc, wr, PgSubBlock)
      : _createMetadataMatrixA(wc, PgSubBlock);
  matrixRank = _gaussJordan(matrixA, wc, wr, PgSubBlock, false);

  final oldPgSub = PgSubBlock;
  final oldPnSub = PnSubBlock;

  for (int iter = 0; iter < nbSubBlocks; iter++) {
    Int32List curMatrix = matrixA;
    int curRank = matrixRank;
    int curPgSub = PgSubBlock;

    if (decodingIterations != nbSubBlocks && iter == decodingIterations) {
      curPgSub = Pg - decodingIterations * PgSubBlock;
      PnSubBlock = curPgSub * (wr - wc) ~/ wr;
      final matrixA1 = _createMatrixA(wc, wr, curPgSub);
      curRank = _gaussJordan(matrixA1, wc, wr, curPgSub, false);
      curMatrix = matrixA1;
    }

    final offset = _ceilDiv(curPgSub, 32);
    bool isCorrect = true;
    for (int i = 0; i < curRank; i++) {
      int temp = 0;
      for (int j = 0; j < curPgSub; j++) {
        final bit = (curMatrix[i * offset + j ~/ 32] >> (31 - j % 32)) & 1;
        temp ^= bit & (dec[iter * oldPgSub + j] & 1);
      }
      if (temp != 0) {
        isCorrect = false;
        break;
      }
    }

    if (!isCorrect) {
      final startPos = iter * oldPgSub;
      final height = wr < 4 ? curPgSub ~/ 2 : curPgSub ~/ wr * wc;
      isCorrect = _decodeMessageBP(
          enc, curMatrix, curPgSub, curRank, height, maxIter, startPos, dec);
      isCorrect = true;
      for (int i = 0; i < curRank; i++) {
        int temp = 0;
        for (int j = 0; j < curPgSub; j++) {
          final bit = (curMatrix[i * offset + j ~/ 32] >> (31 - j % 32)) & 1;
          temp ^= bit & (dec[iter * oldPgSub + j] & 1);
        }
        if (temp != 0) {
          isCorrect = false;
          break;
        }
      }
      if (!isCorrect) {
        return 0;
      }
    }

    int loop = 0;
    for (int i = iter * oldPgSub; i < iter * oldPgSub + PnSubBlock; i++) {
      dec[iter * oldPnSub + loop] = dec[i + curRank];
      loop++;
    }
  }
  return decodedDataLen;
}
