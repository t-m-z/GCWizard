part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

/// `void genColorPalette(jab_int32 color_number, jab_byte* palette)`
void genColorPalette(int colorNumber, Uint8List palette) {
  if (colorNumber < 8) return;

  int vr, vg, vb;
  switch (colorNumber) {
    case 16:
      vr = 4; vg = 2; vb = 2;
      break;
    case 32:
      vr = 4; vg = 4; vb = 2;
      break;
    case 64:
      vr = 4; vg = 4; vb = 4;
      break;
    case 128:
      vr = 8; vg = 4; vb = 4;
      break;
    case 256:
      vr = 8; vg = 8; vb = 4;
      break;
    default:
      return;
  }

  final double dr = (vr - 1) == 3 ? 85 : 256 / (vr - 1);
  final double dg = (vg - 1) == 3 ? 85 : 256 / (vg - 1);
  final double db = (vb - 1) == 3 ? 85 : 256 / (vb - 1);

  int index = 0;
  for (int i = 0; i < vr; i++) {
    final r = (dr * i).toInt().clamp(0, 255);
    for (int j = 0; j < vg; j++) {
      final g = (dg * j).toInt().clamp(0, 255);
      for (int k = 0; k < vb; k++) {
        final b = (db * k).toInt().clamp(0, 255);
        palette[index++] = r;
        palette[index++] = g;
        palette[index++] = b;
      }
    }
  }
}

/// `void setDefaultPalette(jab_int32 color_number, jab_byte* palette)`
void setDefaultPalette(int colorNumber, Uint8List palette) {
  if (colorNumber == 4) {
    // black 000 für 00
    palette.setRange(0, 3, jabDefaultPalette, fp0CoreColor * 3);
    // magenta 101 für 01
    palette.setRange(3, 6, jabDefaultPalette, 5 * 3);
    // yellow 110 für 10
    palette.setRange(6, 9, jabDefaultPalette, fp2CoreColor * 3);
    // cyan 011 für 11
    palette.setRange(9, 12, jabDefaultPalette, fp3CoreColor * 3);
  } else if (colorNumber == 8) {
    for (int i = 0; i < colorNumber * 3; i++) {
      palette[i] = jabDefaultPalette[i];
    }
  } else {
    genColorPalette(colorNumber, palette);
  }
}

/// `void setDefaultEccLevels(jab_int32 symbol_number, jab_byte* ecc_levels)`
void setDefaultEccLevels(int symbolNumber, Uint8List eccLevels) {
  for (int i = 0; i < symbolNumber; i++) {
    eccLevels[i] = 0;
  }
}

/// `void convert_dec_to_bin(jab_int32 dec, jab_char* bin, jab_int32 start_position, jab_int32 length)`
void convertDecToBin(int decIn, Uint8List bin, int startPosition, int length) {
  int dec = decIn;
  if (dec < 0) dec += 256;
  for (int j = 0; j < length; j++) {
    final t = dec % 2;
    bin[startPosition + length - 1 - j] = t;
    dec ~/= 2;
  }
}

/// `jab_encode* createEncode(jab_int32 color_number, jab_int32 symbol_number)`
JabEncode createEncode(int colorNumberIn, int symbolNumberIn) {
  int colorNumber = colorNumberIn;
  int symbolNumber = symbolNumberIn;

  if (colorNumber != 4 &&
      colorNumber != 8 &&
      colorNumber != 16 &&
      colorNumber != 32 &&
      colorNumber != 64 &&
      colorNumber != 128 &&
      colorNumber != 256) {
    colorNumber = defaultColorNumber;
  }
  if (symbolNumber < 1 || symbolNumber > maxSymbolNumber) {
    symbolNumber = defaultSymbolNumber;
  }

  final enc = JabEncode(colorNumber: colorNumber, symbolNumber: symbolNumber);
  enc.masterSymbolWidth = 0;
  enc.masterSymbolHeight = 0;
  enc.moduleSize = defaultModuleSize;

  enc.palette = Uint8List(colorNumber * 3);
  setDefaultPalette(enc.colorNumber, enc.palette!);

  enc.symbolVersions = List.generate(symbolNumber, (_) => JabVector2d(0, 0));
  final eccLevels = Uint8List(symbolNumber);
  setDefaultEccLevels(enc.symbolNumber, eccLevels);
  enc.symbolEccLevels = eccLevels.toList();
  enc.symbolPositions = List.filled(symbolNumber, 0);
  enc.symbols = List.generate(symbolNumber, (_) => JabSymbol());

  return enc;
}

/// `jab_int32* analyzeInputData(jab_data* input, jab_int32* encoded_length)`
///
/// Ermittelt die optimale Encoding-Mode-Sequenz für [input] (dynamische
/// Programmierung über die 14 Zustände: 7 Latch-Modi + 7 Shift-Modi).
/// Gibt `null` zurück, wenn im Original `NULL` zurückgegeben würde
/// (interner Fehlerfall, sollte bei validen Eingaben nicht auftreten).
///
/// [encodedLength] wird als 1-elementige Liste übergeben (Out-Parameter,
/// entspricht `jab_int32* encoded_length` im Original).
List<int>? analyzeInputData(JabData input, List<int> encodedLength) {
  int encodeSeqLength = encMax;

  final currSeqLen = Int32List((input.length + 2) * 14);
  final prevMode = Int32List((2 * input.length + 2) * 14);
  for (int i = 0; i < (2 * input.length + 2) * 14; i++) {
    prevMode[i] = encMax ~/ 2;
  }

  final switchMode = Int32List(28);
  for (int i = 0; i < 28; i++) {
    switchMode[i] = encMax ~/ 2;
  }
  final tempSwitchMode = Int32List(28);
  for (int i = 0; i < 28; i++) {
    tempSwitchMode[i] = encMax ~/ 2;
  }

  for (int k = 0; k < 7; k++) {
    currSeqLen[k] = currSeqLen[k + 7] = encMax;
    prevMode[k] = prevMode[k + 7] = encMax;
  }

  currSeqLen[0] = 0;
  int jpToNxtChar = 0, confirm = 0;
  int currSeqCounter = 0;
  bool isShift = false;
  int nbChar = 0;
  int endOfLoop = input.length;
  int prevModeIndex = 0;

  for (int i = 0; i < endOfLoop; i++) {
    int tmp = input.data[nbChar];
    int tmp1 = 0;
    if (nbChar + 1 < input.length) tmp1 = input.data[nbChar + 1];
    // Uint8List liefert bereits 0..255 – die C-Vorzeichenkorrektur
    // (`if(tmp<0) tmp=256+tmp`) entfällt dadurch, ist aber äquivalent.

    currSeqCounter++;
    for (int j = 0; j < jabEncodingModes; j++) {
      if (jabEncodingTable[tmp][j] > -1 && jabEncodingTable[tmp][j] < 64) {
        currSeqLen[(i + 1) * 14 + j] =
            currSeqLen[(i + 1) * 14 + j + 7] = characterSize[j];
      } else if ((jabEncodingTable[tmp][j] == -18 && tmp1 == 10) ||
          (jabEncodingTable[tmp][j] < -18 && tmp1 == 32)) {
        currSeqLen[(i + 1) * 14 + j] =
            currSeqLen[(i + 1) * 14 + j + 7] = characterSize[j];
        jpToNxtChar = 1;
      } else {
        currSeqLen[(i + 1) * 14 + j] = currSeqLen[(i + 1) * 14 + j + 7] = encMax;
      }
    }
    currSeqLen[(i + 1) * 14 + 6] = currSeqLen[(i + 1) * 14 + 13] = characterSize[6];
    isShift = false;

    for (int j = 0; j < 14; j++) {
      int prev = -1;
      int len = currSeqLen[(i + 1) * 14 + j] + currSeqLen[i * 14 + j] + latchShiftTo[j][j];
      prevMode[currSeqCounter * 14 + j] = j;
      for (int k = 0; k < 14; k++) {
        if ((len >= currSeqLen[(i + 1) * 14 + j] + currSeqLen[i * 14 + k] + latchShiftTo[k][j] &&
                k < 13) ||
            (k == 13 && prev == j)) {
          len = currSeqLen[(i + 1) * 14 + j] + currSeqLen[i * 14 + k] + latchShiftTo[k][j];
          if (tempSwitchMode[2 * k] == k) {
            prevMode[currSeqCounter * 14 + j] = tempSwitchMode[2 * k + 1];
          } else {
            prevMode[currSeqCounter * 14 + j] = k;
          }
          if (k == 13 && prev == j) prev = -1;
        }
      }
      currSeqLen[(i + 1) * 14 + j] = len;

      if (j > 6) {
        if ((currSeqLen[(i + 1) * 14 + prevMode[currSeqCounter * 14 + j]] > len ||
                (jpToNxtChar == 1 &&
                    currSeqLen[(i + 1) * 14 + prevMode[currSeqCounter * 14 + j]] +
                            characterSize[prevMode[currSeqCounter * 14 + j] % 7] >
                        len)) &&
            j != 13) {
          int index = prevMode[currSeqCounter * 14 + j];
          int loop = 1;
          while (index > 6 && currSeqCounter - loop >= 0) {
            index = prevMode[(currSeqCounter - loop) * 14 + index];
            loop++;
          }
          currSeqLen[(i + 1) * 14 + index] = len;
          prevMode[(currSeqCounter + 1) * 14 + index] = j;
          switchMode[2 * index] = index;
          switchMode[2 * index + 1] = j;
          isShift = true;
          if (jpToNxtChar == 1 && j == 11) {
            confirm = 1;
            prevModeIndex = index;
          }
        } else if ((currSeqLen[(i + 1) * 14 + prevMode[currSeqCounter * 14 + j]] > len ||
                (jpToNxtChar == 1 &&
                    currSeqLen[(i + 1) * 14 + prevMode[currSeqCounter * 14 + j]] +
                            characterSize[prevMode[currSeqCounter * 14 + j] % 7] >
                        len)) &&
            j == 13) {
          curr_seq_len_set(currSeqLen, (i + 1) * 14 + prevMode[currSeqCounter * 14 + j], len);
          prevMode[(currSeqCounter + 1) * 14 + prevMode[currSeqCounter * 14 + j]] = j;
          switchMode[2 * prevMode[currSeqCounter * 14 + j]] = prevMode[currSeqCounter * 14 + j];
          switchMode[2 * prevMode[currSeqCounter * 14 + j] + 1] = j;
          isShift = true;
        }
        if (j != 13) {
          currSeqLen[(i + 1) * 14 + j] = encMax;
        } else {
          prev = prevMode[currSeqCounter * 14 + j];
        }
      }
    }

    for (int j = 0; j < 28; j++) {
      tempSwitchMode[j] = switchMode[j];
      switchMode[j] = encMax ~/ 2;
    }

    if (jpToNxtChar == 1 && confirm == 1) {
      for (int j = 0; j <= 2 * jabEncodingModes + 1; j++) {
        if (j != prevModeIndex) currSeqLen[(i + 1) * 14 + j] = encMax;
      }
      nbChar++;
      endOfLoop--;
    }
    jpToNxtChar = 0;
    confirm = 0;
    nbChar++;
  }

  int currentMode = 0;
  for (int j = 0; j <= 2 * jabEncodingModes + 1; j++) {
    if (encodeSeqLength > currSeqLen[(nbChar - (input.length - endOfLoop)) * 14 + j]) {
      encodeSeqLength = currSeqLen[(nbChar - (input.length - endOfLoop)) * 14 + j];
      currentMode = j;
    }
  }
  if (currentMode > 6) isShift = true;
  if (isShift && tempSwitchMode[2 * currentMode + 1] < 14) {
    currentMode = tempSwitchMode[2 * currentMode + 1];
  }

  final encodeSeq = Int32List(currSeqCounter + 1 + (isShift ? 1 : 0));

  int counter = 0;
  int seqLen = 0;
  int modeswitch = 0;
  encodeSeq[currSeqCounter] = currentMode;
  seqLen += characterSize[encodeSeq[currSeqCounter] % 7];

  for (int i = currSeqCounter; i > 0; i--) {
    if (encodeSeq[i] == 13 || encodeSeq[i] == 6) {
      counter++;
    } else {
      if (counter > 15) {
        encodeSeqLength += 13;
        seqLen += 13;

        if (counter > 8207) {
          if (encodeSeq[i] == 0 || encodeSeq[i] == 1 || encodeSeq[i] == 7 || encodeSeq[i] == 8) {
            modeswitch = 11;
          }
          if (encodeSeq[i] == 2 || encodeSeq[i] == 9) modeswitch = 10;
          if (encodeSeq[i] == 5 || encodeSeq[i] == 12) modeswitch = 12;
          final remainInByteMode = counter ~/ 8207;
          final remainInByteModeResidual = counter % 8207;
          encodeSeqLength += remainInByteMode * modeswitch;
          seqLen += remainInByteMode * modeswitch;
          if (remainInByteModeResidual < 16) {
            encodeSeqLength += (remainInByteMode - 1) * 13;
            seqLen += (remainInByteMode - 1) * 13;
          } else {
            encodeSeqLength += remainInByteMode * 13;
            seqLen += remainInByteMode * 13;
          }
          if (remainInByteModeResidual == 0) {
            encodeSeqLength -= modeswitch;
            seqLen -= modeswitch;
          }
        }
        counter = 0;
      }
    }

    if (encodeSeq[i] < 14 && i - 1 != 0) {
      encodeSeq[i - 1] = prevMode[i * 14 + encodeSeq[i]];
      seqLen += characterSize[encodeSeq[i - 1] % 7];
      if (encodeSeq[i - 1] != encodeSeq[i]) {
        seqLen += latchShiftTo[encodeSeq[i - 1]][encodeSeq[i]];
      }
    } else if (i - 1 == 0) {
      encodeSeq[i - 1] = 0;
      if (encodeSeq[i - 1] != encodeSeq[i]) {
        seqLen += latchShiftTo[encodeSeq[i - 1]][encodeSeq[i]];
      }
      if (counter > 15) {
        encodeSeqLength += 13;
        seqLen += 13;

        if (counter > 8207) {
          modeswitch = 11;
          final remainInByteMode = counter ~/ 8207;
          final remainInByteModeResidual = counter % 8207;
          encodeSeqLength += remainInByteMode * modeswitch;
          seqLen += remainInByteMode * modeswitch;
          if (remainInByteModeResidual < 16) {
            encodeSeqLength += (remainInByteMode - 1) * 13;
            seqLen += (remainInByteMode - 1) * 13;
          } else {
            encodeSeqLength += remainInByteMode * 13;
            seqLen += remainInByteMode * 13;
          }
          if (remainInByteModeResidual == 0) {
            encodeSeqLength -= modeswitch;
            seqLen -= modeswitch;
          }
        }
        counter = 0;
      }
    } else {
      return null;
    }
  }

  encodedLength[0] = encodeSeqLength;
  return encodeSeq.toList();
}

/// Hilfsfunktion nur für den (seltenen) `j==13`-Zweig oben, in dem im
/// Original derselbe Ausdruck sowohl gelesen als auch neu zugewiesen wird –
/// als eigene Funktion, um den Zuweisungsausdruck lesbar zu halten.
void curr_seq_len_set(Int32List arr, int idx, int value) {
  arr[idx] = value;
}

/// `jab_boolean isDefaultMode(jab_encode* enc)`
bool isDefaultMode(JabEncode enc) {
  if (enc.colorNumber == 8 &&
      (enc.symbolEccLevels[0] == 0 || enc.symbolEccLevels[0] == defaultEccLevel)) {
    return true;
  }
  return false;
}

// ---------------------------------------------------------------------------
// Teil 2/n: Metadatenlänge, Symbolkapazität, ECC, Datenkodierung, Metadaten
// ---------------------------------------------------------------------------

const int masterMetadataPart1Length = 6;
const int masterMetadataPart2Length = 38;
const int masterMetadataPart1ModuleNumber = 4;

/// `jab_int32 getMetadataLength(jab_encode* enc, jab_int32 index)`
int getMetadataLength(JabEncode enc, int index) {
  int length = 0;
  if (index == 0) {
    if (isDefaultMode(enc)) {
      length = 0;
    } else {
      length += masterMetadataPart1Length;
      length += masterMetadataPart2Length;
    }
  } else {
    length += 2;
    final hostIndex = enc.symbols[index].host;
    if (enc.symbolVersions[index].x != enc.symbolVersions[hostIndex].x ||
        enc.symbolVersions[index].y != enc.symbolVersions[hostIndex].y) {
      length += 5;
    }
    if (enc.symbolEccLevels[index] != enc.symbolEccLevels[hostIndex]) {
      length += 6;
    }
  }
  return length;
}

/// `jab_int32 getSymbolCapacity(jab_encode* enc, jab_int32 index)`
int getSymbolCapacity(JabEncode enc, int index) {
  final int nbModulesFp = index == 0 ? 4 * 17 : 4 * 7;
  final int nbModulesPalette = enc.colorNumber > 64
      ? (64 - 2) * colorPaletteNumber
      : (enc.colorNumber - 2) * colorPaletteNumber;
  final int sideSizeX = version2size(enc.symbolVersions[index].x);
  final int sideSizeY = version2size(enc.symbolVersions[index].y);
  final int numberOfApsX = jabApNum[enc.symbolVersions[index].x - 1];
  final int numberOfApsY = jabApNum[enc.symbolVersions[index].y - 1];
  final int nbModulesAp = (numberOfApsX * numberOfApsY - 4) * 7;
  final int nbOfBpm = (math.log(enc.colorNumber) / math.log(2)).round();
  int nbModulesMetadata = 0;
  if (index == 0) {
    final nbMetadataBits = getMetadataLength(enc, index);
    if (nbMetadataBits > 0) {
      nbModulesMetadata =
          (nbMetadataBits - masterMetadataPart1Length) ~/ nbOfBpm;
      if ((nbMetadataBits - masterMetadataPart1Length) % nbOfBpm != 0) {
        nbModulesMetadata++;
      }
      nbModulesMetadata += masterMetadataPart1ModuleNumber;
    }
  }
  final capacity = (sideSizeX * sideSizeY -
          nbModulesFp -
          nbModulesAp -
          nbModulesPalette -
          nbModulesMetadata) *
      nbOfBpm;
  return capacity;
}

/// `void getOptimalECC(jab_int32 capacity, jab_int32 net_data_length, jab_int32* wcwr)`
/// [wcwr] ist ein 2-elementiges Out-Array (`[wc, wr]`).
void getOptimalECC(int capacity, int netDataLength, List<int> wcwr) {
  double min = capacity.toDouble();
  for (int k = 3; k <= 6 + 2; k++) {
    for (int j = k + 1; j <= 6 + 3; j++) {
      final dist = (capacity ~/ j) * j - (capacity ~/ j) * k - netDataLength;
      if (dist < min && dist >= 0) {
        wcwr[1] = j;
        wcwr[0] = k;
        min = dist.toDouble();
      }
    }
  }
}

/// `jab_data* encodeData(jab_data* data, jab_int32 encoded_length, jab_int32* encode_seq)`
///
/// [encodeSeq] wird wie im Original streckenweise selbst modifiziert
/// (Shift-back-Logik) – daher als veränderliche `List<int>` übergeben.
JabData? encodeData(JabData data, int encodedLength, List<int> encodeSeq) {
  final encodedData = Uint8List(encodedLength);

  int counter = 0;
  bool shiftBack = false;
  int position = 0;
  int currentEncodedLength = 0;
  int endOfLoop = data.length;
  int byteOffset = 0;
  int byteCounter = 0;
  int factor = 1;

  for (int i = 0; i < endOfLoop; i++) {
    final tmp = data.data[currentEncodedLength]; // bereits 0..255 (Uint8List)
    if (position < encodedLength) {
      int decimalValue = 0;
      if (encodeSeq[counter] != encodeSeq[counter + 1]) {
        int length = latchShiftTo[encodeSeq[counter]][encodeSeq[counter + 1]];
        if (encodeSeq[counter + 1] == 6 || encodeSeq[counter + 1] == 13) {
          length -= 4;
        }
        if (length < encMax) {
          convertDecToBin(modeSwitch[encodeSeq[counter]][encodeSeq[counter + 1]],
              encodedData, position, length);
        } else {
          return null; // "Encoding data failed"
        }
        position += latchShiftTo[encodeSeq[counter]][encodeSeq[counter + 1]];
        if (encodeSeq[counter + 1] == 6 || encodeSeq[counter + 1] == 13) {
          position -= 4;
        }
        if ((encodeSeq[counter + 1] > 6 && encodeSeq[counter + 1] <= 13) ||
            (encodeSeq[counter + 1] == 13 && encodeSeq[counter + 2] != 13)) {
          shiftBack = true;
        }
      }

      if (encodeSeq[counter + 1] % 7 != 6) {
        final mode = encodeSeq[counter + 1] % 7;
        if (jabEncodingTable[tmp][mode] > -1 && characterSize[mode] < encMax) {
          convertDecToBin(jabEncodingTable[tmp][mode], encodedData, position,
              characterSize[mode]);
          position += characterSize[mode];
          counter++;
        } else if (jabEncodingTable[tmp][mode] < -1) {
          final tmp1 = data.data[currentEncodedLength + 1];
          if ((tmp == 44 || tmp == 46 || tmp == 58) && tmp1 == 32) {
            decimalValue = jabEncodingTable[tmp][mode].abs();
          } else if (tmp == 13 && tmp1 == 10) {
            decimalValue = jabEncodingTable[tmp][mode].abs();
          } else if (tmp == 13 && tmp1 != 10) {
            decimalValue = 18;
          } else {
            return null; // "Encoding data failed"
          }
          if (characterSize[mode] < encMax) {
            convertDecToBin(decimalValue, encodedData, position, characterSize[mode]);
          }
          position += characterSize[mode];
          counter++;
          endOfLoop--;
          currentEncodedLength++;
        } else {
          return null; // "Encoding data failed"
        }
      } else {
        // byte mode
        if (encodeSeq[counter] != encodeSeq[counter + 1]) {
          byteCounter = 0;
          for (int byteLoop = counter + 1; byteLoop <= endOfLoop; byteLoop++) {
            if (byteLoop < encodeSeq.length &&
                (encodeSeq[byteLoop] == 6 || encodeSeq[byteLoop] == 13)) {
              byteCounter++;
            } else {
              break;
            }
          }
          convertDecToBin(
              byteCounter > 15 ? 0 : byteCounter, encodedData, position, 4);
          position += 4;
          if (byteCounter > 15) {
            if (byteCounter <= 8207) {
              convertDecToBin(byteCounter - 15 - 1, encodedData, position, 13);
            } else {
              convertDecToBin(8191, encodedData, position, 13);
            }
            position += 13;
          }
          byteOffset = byteCounter;
        }
        if (byteOffset - byteCounter == factor * 8207) {
          final refMode = encodeSeq[counter - (byteOffset - byteCounter)];
          if (refMode == 0 || refMode == 7 || refMode == 1 || refMode == 8) {
            convertDecToBin(124, encodedData, position, 7);
            position += 7;
          }
          if (refMode == 2 || refMode == 9) {
            convertDecToBin(60, encodedData, position, 5);
            position += 5;
          }
          if (refMode == 5 || refMode == 12) {
            convertDecToBin(252, encodedData, position, 8);
            position += 8;
          }
          convertDecToBin(byteCounter > 15 ? 0 : byteCounter, encodedData, position, 4);
          position += 4;
          if (byteCounter > 15) {
            if (byteCounter <= 8207) {
              convertDecToBin(byteCounter - 15 - 1, encodedData, position, 13);
            } else {
              convertDecToBin(8191, encodedData, position, 13);
            }
            position += 13;
          }
          factor++;
        }
        final mode = encodeSeq[counter + 1] % 7;
        if (characterSize[mode] < encMax) {
          convertDecToBin(tmp, encodedData, position, characterSize[mode]);
        } else {
          return null; // "Encoding data failed"
        }
        position += characterSize[mode];
        counter++;
        byteCounter--;
      }

      if (shiftBack && byteCounter == 0) {
        if (byteOffset == 0) {
          encodeSeq[counter] = encodeSeq[counter - 1];
        } else {
          encodeSeq[counter] = encodeSeq[counter - byteOffset];
        }
        shiftBack = false;
        byteOffset = 0;
      }
    } else {
      return null; // "Encoding data failed"
    }
    currentEncodedLength++;
  }
  return JabData(encodedLength, encodedData);
}

/// `jab_boolean encodeMasterMetadata(jab_encode* enc)`
bool encodeMasterMetadata(JabEncode enc) {
  const partILength = masterMetadataPart1Length ~/ 2;
  const partIILength = masterMetadataPart2Length ~/ 2;
  const vLength = 10;
  const eLength = 6;
  const mskLength = 3;

  final nc = (math.log(enc.colorNumber) / math.log(2.0)).round() - 1;
  final v = ((enc.symbolVersions[0].x - 1) << 5) + (enc.symbolVersions[0].y - 1);
  final e1 = enc.symbols[0].wcwr[0] - 3;
  final e2 = enc.symbols[0].wcwr[1] - 4;
  const msk = defaultMaskingReference;

  final partI = Uint8List(partILength);
  convertDecToBin(nc, partI, 0, partILength);

  final partII = Uint8List(partIILength);
  convertDecToBin(v, partII, 0, vLength);
  convertDecToBin(e1, partII, vLength, 3);
  convertDecToBin(e2, partII, vLength + 3, 3);
  convertDecToBin(msk, partII, vLength + eLength, mskLength);

  final wcwr = [2, -1];
  final encodedPartI = encodeLDPC(JabData(partILength, partI), wcwr);
  final encodedPartII = encodeLDPC(JabData(partIILength, partII), wcwr);

  final encodedMetadataLength = encodedPartI.length + encodedPartII.length;
  final metadata = Uint8List(encodedMetadataLength);
  metadata.setRange(0, encodedPartI.length, encodedPartI.data);
  metadata.setRange(
      encodedPartI.length, encodedMetadataLength, encodedPartII.data);
  enc.symbols[0].metadata = JabData(encodedMetadataLength, metadata);

  return true;
}

/// `jab_boolean updateMasterMetadataPartII(jab_encode* enc, jab_int32 mask_ref)`
bool updateMasterMetadataPartII(JabEncode enc, int maskRef) {
  const partIILength = masterMetadataPart2Length ~/ 2;
  final partII = Uint8List(partIILength);

  const vLength = 10;
  const eLength = 6;
  const mskLength = 3;
  final v = ((enc.symbolVersions[0].x - 1) << 5) + (enc.symbolVersions[0].y - 1);
  final e1 = enc.symbols[0].wcwr[0] - 3;
  final e2 = enc.symbols[0].wcwr[1] - 4;
  convertDecToBin(v, partII, 0, vLength);
  convertDecToBin(e1, partII, vLength, 3);
  convertDecToBin(e2, partII, vLength + 3, 3);
  convertDecToBin(maskRef, partII, vLength + eLength, mskLength);

  final wcwr = [2, -1];
  final encodedPartII = encodeLDPC(JabData(partIILength, partII), wcwr);

  final metadata = enc.symbols[0].metadata!;
  metadata.data.setRange(masterMetadataPart1Length,
      masterMetadataPart1Length + encodedPartII.length, encodedPartII.data);

  return true;
}

// ---------------------------------------------------------------------------
// Teil 3/n: Metadaten-/Paletten-Platzierung, Matrix-Erzeugung
// ---------------------------------------------------------------------------

/// `void getNextMetadataModuleInMaster(...)` (Original in `decoder.c`, wird
/// von Encoder UND Decoder genutzt – hier zentral abgelegt).
/// [xy] ist `[x, y]` als 2-elementiges Out-Array.
void getNextMetadataModuleInMaster(
    int matrixHeight, int matrixWidth, int nextModuleCount, List<int> xy) {
  if (nextModuleCount % 4 == 0 || nextModuleCount % 4 == 2) {
    xy[1] = matrixHeight - 1 - xy[1];
  }
  if (nextModuleCount % 4 == 1 || nextModuleCount % 4 == 3) {
    xy[0] = matrixWidth - 1 - xy[0];
  }
  if (nextModuleCount % 4 == 0) {
    if (nextModuleCount <= 20 ||
        (nextModuleCount >= 44 && nextModuleCount <= 68) ||
        (nextModuleCount >= 96 && nextModuleCount <= 124) ||
        (nextModuleCount >= 156 && nextModuleCount <= 172)) {
      xy[1] += 1;
    } else if ((nextModuleCount > 20 && nextModuleCount < 44) ||
        (nextModuleCount > 68 && nextModuleCount < 96) ||
        (nextModuleCount > 124 && nextModuleCount < 156)) {
      xy[0] -= 1;
    }
  }
  if (nextModuleCount == 44 || nextModuleCount == 96 || nextModuleCount == 156) {
    final tmp = xy[0];
    xy[0] = xy[1];
    xy[1] = tmp;
  }
}

/// `void placeMasterMetadataPartII(jab_encode* enc)`
void placeMasterMetadataPartII(JabEncode enc) {
  final nbOfBitsPerMod = (math.log(enc.colorNumber) / math.log(2)).round();
  final xy = [masterMetadataX, masterMetadataY];
  int moduleCount = 0;

  final colorPaletteSize = math.min(enc.colorNumber - 2, 64 - 2);
  final moduleOffset =
      masterMetadataPart1ModuleNumber + colorPaletteSize * colorPaletteNumber;
  for (int i = 0; i < moduleOffset; i++) {
    moduleCount++;
    getNextMetadataModuleInMaster(enc.symbols[0].sideSize.y,
        enc.symbols[0].sideSize.x, moduleCount, xy);
  }

  final partIIBitStart = masterMetadataPart1Length;
  final partIIBitEnd = masterMetadataPart1Length + masterMetadataPart2Length;
  int metadataIndex = partIIBitStart;
  final matrix = enc.symbols[0].matrix!;
  final width = enc.symbols[0].sideSize.x;
  while (metadataIndex <= partIIBitEnd) {
    int colorIndex = matrix[xy[1] * width + xy[0]];
    for (int j = 0; j < nbOfBitsPerMod; j++) {
      if (metadataIndex <= partIIBitEnd) {
        final bit = enc.symbols[0].metadata!.data[metadataIndex];
        if (bit == 0) {
          colorIndex &= ~(1 << (nbOfBitsPerMod - 1 - j));
        } else {
          colorIndex |= 1 << (nbOfBitsPerMod - 1 - j);
        }
        metadataIndex++;
      } else {
        break;
      }
    }
    matrix[xy[1] * width + xy[0]] = colorIndex & 0xFF;
    moduleCount++;
    getNextMetadataModuleInMaster(
        enc.symbols[0].sideSize.y, enc.symbols[0].sideSize.x, moduleCount, xy);
  }
}

/// `void getColorPaletteIndex(jab_byte* index, jab_int32 index_size, jab_int32 color_number)`
Uint8List getColorPaletteIndex(int indexSize, int colorNumber) {
  final index = Uint8List(indexSize);
  for (int i = 0; i < indexSize; i++) {
    index[i] = i;
  }
  if (colorNumber < 128) return index;

  final tmp = Uint8List(colorNumber);
  for (int i = 0; i < colorNumber; i++) {
    tmp[i] = i;
  }

  if (colorNumber == 128) {
    index.setRange(0, 16, tmp, 0);
    index.setRange(16, 32, tmp, 32);
    index.setRange(32, 48, tmp, 80);
    index.setRange(48, 64, tmp, 112);
  } else if (colorNumber == 256) {
    index.setRange(0, 4, tmp, 0);
    index.setRange(4, 8, tmp, 8);
    index.setRange(8, 12, tmp, 20);
    index.setRange(12, 16, tmp, 28);

    index.setRange(16, 20, tmp, 64);
    index.setRange(20, 24, tmp, 72);
    index.setRange(24, 28, tmp, 84);
    index.setRange(28, 32, tmp, 92);

    index.setRange(32, 36, tmp, 160);
    index.setRange(36, 40, tmp, 168);
    index.setRange(40, 44, tmp, 180);
    index.setRange(44, 48, tmp, 188);

    index.setRange(48, 52, tmp, 224);
    index.setRange(52, 56, tmp, 232);
    index.setRange(56, 60, tmp, 244);
    index.setRange(60, 64, tmp, 252);
  }
  return index;
}

/// `jab_boolean createMatrix(jab_encode* enc, jab_int32 index, jab_data* ecc_encoded_data)`
bool createMatrix(JabEncode enc, int index, JabData eccEncodedData) {
  final symbol = enc.symbols[index];
  final width = symbol.sideSize.x;
  final height = symbol.sideSize.y;

  symbol.matrix = Uint8List(width * height);
  symbol.dataMap = Uint8List(width * height)..fillRange(0, width * height, 1);

  final matrix = symbol.matrix!;
  final dataMap = symbol.dataMap!;

  final nc = (math.log(enc.colorNumber) / math.log(2.0)).round() - 1;
  final apxCoreColorVal = apxCoreColorIndex[nc];
  final apxPeriColorVal = apnCoreColorIndex[nc];
  final sideVerXIndex = size2version(width) - 1;
  final sideVerYIndex = size2version(height) - 1;

  for (int x = 0; x < jabApNum[sideVerXIndex]; x++) {
    int left = (x % 2 == 1) ? 0 : 1;
    for (int y = 0; y < jabApNum[sideVerYIndex]; y++) {
      final xOffset = jabApPos[sideVerXIndex][x] - 1;
      final yOffset = jabApPos[sideVerYIndex][y] - 1;

      if (left == 1 &&
          (x != 0 || y != 0) &&
          (x != 0 || y != jabApNum[sideVerYIndex] - 1) &&
          (x != jabApNum[sideVerXIndex] - 1 || y != 0) &&
          (x != jabApNum[sideVerXIndex] - 1 || y != jabApNum[sideVerYIndex] - 1)) {
        matrix[(yOffset - 1) * width + xOffset - 1] =
            matrix[(yOffset - 1) * width + xOffset] =
                matrix[(yOffset) * width + xOffset - 1] =
                    matrix[(yOffset) * width + xOffset + 1] =
                        matrix[(yOffset + 1) * width + xOffset] =
                            matrix[(yOffset + 1) * width + xOffset + 1] = apxPeriColorVal;
        matrix[(yOffset) * width + xOffset] = apxCoreColorVal;

        dataMap[(yOffset - 1) * width + xOffset - 1] =
            dataMap[(yOffset - 1) * width + xOffset] =
                dataMap[(yOffset) * width + xOffset - 1] =
                    dataMap[(yOffset) * width + xOffset + 1] =
                        dataMap[(yOffset + 1) * width + xOffset] =
                            dataMap[(yOffset + 1) * width + xOffset + 1] =
                                dataMap[(yOffset) * width + xOffset] = 0;
      } else if (left == 0 &&
          (x != 0 || y != 0) &&
          (x != 0 || y != jabApNum[sideVerYIndex] - 1) &&
          (x != jabApNum[sideVerXIndex] - 1 || y != 0) &&
          (x != jabApNum[sideVerXIndex] - 1 || y != jabApNum[sideVerYIndex] - 1)) {
        matrix[(yOffset - 1) * width + xOffset + 1] =
            matrix[(yOffset - 1) * width + xOffset] =
                matrix[(yOffset) * width + xOffset - 1] =
                    matrix[(yOffset) * width + xOffset + 1] =
                        matrix[(yOffset + 1) * width + xOffset] =
                            matrix[(yOffset + 1) * width + xOffset - 1] = apxPeriColorVal;
        matrix[(yOffset) * width + xOffset] = apxCoreColorVal;

        dataMap[(yOffset - 1) * width + xOffset + 1] =
            dataMap[(yOffset - 1) * width + xOffset] =
                dataMap[(yOffset) * width + xOffset - 1] =
                    dataMap[(yOffset) * width + xOffset + 1] =
                        dataMap[(yOffset + 1) * width + xOffset] =
                            dataMap[(yOffset + 1) * width + xOffset - 1] =
                                dataMap[(yOffset) * width + xOffset] = 0;
      }
      left = left == 0 ? 1 : 0;
    }
  }

  if (index == 0) {
    for (int k = 0; k < 3; k++) {
      for (int i = 0; i < k + 1; i++) {
        for (int j = 0; j < k + 1; j++) {
          if (i == k || j == k) {
            final fp0ColorIndex =
                (k % 2 != 0) ? fp3CoreColorIndex[nc] : fp0CoreColorIndex[nc];
            final fp1ColorIndex =
                (k % 2 != 0) ? fp2CoreColorIndex[nc] : fp1CoreColorIndex[nc];
            final fp2ColorIndex =
                (k % 2 != 0) ? fp1CoreColorIndex[nc] : fp2CoreColorIndex[nc];
            final fp3ColorIndex =
                (k % 2 != 0) ? fp0CoreColorIndex[nc] : fp3CoreColorIndex[nc];

            matrix[(distanceToBorder - (i + 1)) * width + distanceToBorder - j - 1] =
                matrix[(distanceToBorder + (i - 1)) * width + distanceToBorder + j - 1] =
                    fp0ColorIndex;
            dataMap[(distanceToBorder - (i + 1)) * width + distanceToBorder - j - 1] =
                dataMap[(distanceToBorder + (i - 1)) * width + distanceToBorder + j - 1] = 0;

            matrix[(distanceToBorder - (i + 1)) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                matrix[(distanceToBorder + (i - 1)) * width +
                        width - (distanceToBorder - 1) + j - 1] = fp1ColorIndex;
            dataMap[(distanceToBorder - (i + 1)) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                dataMap[(distanceToBorder + (i - 1)) * width +
                        width - (distanceToBorder - 1) + j - 1] = 0;

            matrix[(height - distanceToBorder + i) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                matrix[(height - distanceToBorder - i) * width +
                        width - (distanceToBorder - 1) + j - 1] = fp2ColorIndex;
            dataMap[(height - distanceToBorder + i) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                dataMap[(height - distanceToBorder - i) * width +
                        width - (distanceToBorder - 1) + j - 1] = 0;

            matrix[(height - distanceToBorder + i) * width + distanceToBorder - j - 1] =
                matrix[(height - distanceToBorder - i) * width + distanceToBorder + j - 1] =
                    fp3ColorIndex;
            dataMap[(height - distanceToBorder + i) * width + distanceToBorder - j - 1] =
                dataMap[(height - distanceToBorder - i) * width + distanceToBorder + j - 1] = 0;
          }
        }
      }
    }
  } else {
    for (int k = 0; k < 2; k++) {
      for (int i = 0; i < k + 1; i++) {
        for (int j = 0; j < k + 1; j++) {
          if (i == k || j == k) {
            final apColorIndex =
                (k % 2 != 0) ? apxCoreColorIndex[nc] : apnCoreColorIndex[nc];

            matrix[(distanceToBorder - (i + 1)) * width + distanceToBorder - j - 1] =
                matrix[(distanceToBorder + (i - 1)) * width + distanceToBorder + j - 1] =
                    apColorIndex;
            dataMap[(distanceToBorder - (i + 1)) * width + distanceToBorder - j - 1] =
                dataMap[(distanceToBorder + (i - 1)) * width + distanceToBorder + j - 1] = 0;

            matrix[(distanceToBorder - (i + 1)) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                matrix[(distanceToBorder + (i - 1)) * width +
                        width - (distanceToBorder - 1) + j - 1] = apColorIndex;
            dataMap[(distanceToBorder - (i + 1)) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                dataMap[(distanceToBorder + (i - 1)) * width +
                        width - (distanceToBorder - 1) + j - 1] = 0;

            matrix[(height - distanceToBorder + i) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                matrix[(height - distanceToBorder - i) * width +
                        width - (distanceToBorder - 1) + j - 1] = apColorIndex;
            dataMap[(height - distanceToBorder + i) * width +
                    width - (distanceToBorder - 1) - j - 1] =
                dataMap[(height - distanceToBorder - i) * width +
                        width - (distanceToBorder - 1) + j - 1] = 0;

            matrix[(height - distanceToBorder + i) * width + distanceToBorder - j - 1] =
                matrix[(height - distanceToBorder - i) * width + distanceToBorder + j - 1] =
                    apColorIndex;
            dataMap[(height - distanceToBorder + i) * width + distanceToBorder - j - 1] =
                dataMap[(height - distanceToBorder - i) * width + distanceToBorder + j - 1] = 0;
          }
        }
      }
    }
  }

  // Metadaten- und Farbpaletten-Platzierung
  final nbOfBitsPerMod = (math.log(enc.colorNumber) / math.log(2)).toInt();
  int colorIndex;
  final paletteIndexSize = enc.colorNumber > 64 ? 64 : enc.colorNumber;
  final paletteIndex = getColorPaletteIndex(paletteIndexSize, enc.colorNumber);

  if (index == 0) {
    final xy = [masterMetadataX, masterMetadataY];
    int moduleCount = 0;
    int metadataIndex = 0;

    if (!isDefaultMode(enc)) {
      final metadata = symbol.metadata!;
      while (metadataIndex < metadata.length && metadataIndex < masterMetadataPart1Length) {
        final bit1 = metadata.data[metadataIndex + 0];
        final bit2 = metadata.data[metadataIndex + 1];
        final bit3 = metadata.data[metadataIndex + 2];
        final val = (bit1 << 2) + (bit2 << 1) + bit3;
        for (int i = 0; i < 2; i++) {
          colorIndex = ncColorEncodeTable[val][i] % enc.colorNumber;
          matrix[xy[1] * width + xy[0]] = colorIndex;
          dataMap[xy[1] * width + xy[0]] = 0;
          moduleCount++;
          getNextMetadataModuleInMaster(height, width, moduleCount, xy);
        }
        metadataIndex += 3;
      }
    }

    for (int i = 2; i < math.min(enc.colorNumber, 64); i++) {
      matrix[xy[1] * width + xy[0]] =
          paletteIndex[masterPalettePlacementIndex[0][i] % enc.colorNumber];
      dataMap[xy[1] * width + xy[0]] = 0;
      moduleCount++;
      getNextMetadataModuleInMaster(height, width, moduleCount, xy);

      matrix[xy[1] * width + xy[0]] =
          paletteIndex[masterPalettePlacementIndex[1][i] % enc.colorNumber];
      dataMap[xy[1] * width + xy[0]] = 0;
      moduleCount++;
      getNextMetadataModuleInMaster(height, width, moduleCount, xy);

      matrix[xy[1] * width + xy[0]] =
          paletteIndex[masterPalettePlacementIndex[2][i] % enc.colorNumber];
      dataMap[xy[1] * width + xy[0]] = 0;
      moduleCount++;
      getNextMetadataModuleInMaster(height, width, moduleCount, xy);

      matrix[xy[1] * width + xy[0]] =
          paletteIndex[masterPalettePlacementIndex[3][i] % enc.colorNumber];
      dataMap[xy[1] * width + xy[0]] = 0;
      moduleCount++;
      getNextMetadataModuleInMaster(height, width, moduleCount, xy);
    }

    if (!isDefaultMode(enc)) {
      final metadata = symbol.metadata!;
      while (metadataIndex < metadata.length) {
        colorIndex = 0;
        for (int j = 0; j < nbOfBitsPerMod; j++) {
          if (metadataIndex < metadata.length) {
            colorIndex += metadata.data[metadataIndex] << (nbOfBitsPerMod - 1 - j);
            metadataIndex++;
          } else {
            break;
          }
        }
        matrix[xy[1] * width + xy[0]] = colorIndex;
        dataMap[xy[1] * width + xy[0]] = 0;
        moduleCount++;
        getNextMetadataModuleInMaster(height, width, moduleCount, xy);
      }
    }
  } else {
    for (int i = 2; i < math.min(enc.colorNumber, 64); i++) {
      final pos = slavePalettePosition[i - 2];
      final val = paletteIndex[slavePalettePlacementIndex[i] % enc.colorNumber];
      // left
      matrix[pos.y * width + pos.x] = val;
      dataMap[pos.y * width + pos.x] = 0;
      // top
      matrix[pos.x * width + (width - 1 - pos.y)] = val;
      dataMap[pos.x * width + (width - 1 - pos.y)] = 0;
      // right
      matrix[(height - 1 - pos.y) * width + (width - 1 - pos.x)] = val;
      dataMap[(height - 1 - pos.y) * width + (width - 1 - pos.x)] = 0;
      // bottom
      matrix[(height - 1 - pos.x) * width + pos.y] = val;
      dataMap[(height - 1 - pos.x) * width + pos.y] = 0;
    }
  }

  // Datenplatzierung
  int writtenMessPart = 0;
  int padding = 0;
  for (int startI = 0; startI < width; startI++) {
    for (int i = startI; i < width * height; i += width) {
      if (dataMap[i] != 0 && writtenMessPart < eccEncodedData.length) {
        colorIndex = 0;
        for (int j = 0; j < nbOfBitsPerMod; j++) {
          if (writtenMessPart < eccEncodedData.length) {
            colorIndex += eccEncodedData.data[writtenMessPart] << (nbOfBitsPerMod - 1 - j);
          } else {
            colorIndex += padding << (nbOfBitsPerMod - 1 - j);
            padding = padding == 0 ? 1 : 0;
          }
          writtenMessPart++;
        }
        matrix[i] = colorIndex & 0xFF;
      } else if (dataMap[i] != 0) {
        colorIndex = 0;
        for (int j = 0; j < nbOfBitsPerMod; j++) {
          colorIndex += padding << (nbOfBitsPerMod - 1 - j);
          padding = padding == 0 ? 1 : 0;
        }
        matrix[i] = colorIndex & 0xFF;
      }
    }
  }

  return true;
}

// ---------------------------------------------------------------------------
// Teil 4/n: Symbol-Layout, Bitmap-Erzeugung, Slave-Metadaten, Haupt-Pipeline
// ---------------------------------------------------------------------------

/// `void swap_symbols(jab_encode* enc, jab_int32 index1, jab_int32 index2)`
void swapSymbols(JabEncode enc, int index1, int index2) {
  final tmpPos = enc.symbolPositions[index1];
  enc.symbolPositions[index1] = enc.symbolPositions[index2];
  enc.symbolPositions[index2] = tmpPos;

  final tmpVerX = enc.symbolVersions[index1].x;
  enc.symbolVersions[index1].x = enc.symbolVersions[index2].x;
  enc.symbolVersions[index2].x = tmpVerX;
  final tmpVerY = enc.symbolVersions[index1].y;
  enc.symbolVersions[index1].y = enc.symbolVersions[index2].y;
  enc.symbolVersions[index2].y = tmpVerY;

  final tmpEcc = enc.symbolEccLevels[index1];
  enc.symbolEccLevels[index1] = enc.symbolEccLevels[index2];
  enc.symbolEccLevels[index2] = tmpEcc;

  final s = enc.symbols[index1];
  enc.symbols[index1] = enc.symbols[index2];
  enc.symbols[index2] = s;
}

/// `jab_boolean assignDockedSymbols(jab_encode* enc)`
bool assignDockedSymbols(JabEncode enc) {
  for (int i = 0; i < enc.symbolNumber; i++) {
    enc.symbols[i].host = -1;
    for (int j = 0; j < 4; j++) {
      enc.symbols[i].slaves[j] = 0;
    }
  }

  int assignedSlaveIndex = 1;
  for (int i = 0;
      i < enc.symbolNumber - 1 && assignedSlaveIndex < enc.symbolNumber;
      i++) {
    for (int j = 0; j < 4 && assignedSlaveIndex < enc.symbolNumber; j++) {
      for (int k = i + 1;
          k < enc.symbolNumber && assignedSlaveIndex < enc.symbolNumber;
          k++) {
        if (enc.symbols[k].host == -1) {
          final hpos = enc.symbolPositions[i];
          final spos = enc.symbolPositions[k];
          bool slaveFound = false;
          switch (j) {
            case 0: // top
              if (jabSymbolPos[hpos].x == jabSymbolPos[spos].x &&
                  jabSymbolPos[hpos].y - 1 == jabSymbolPos[spos].y) {
                enc.symbols[i].slaves[0] = assignedSlaveIndex;
                enc.symbols[k].slaves[1] = -1;
                slaveFound = true;
              }
              break;
            case 1: // bottom
              if (jabSymbolPos[hpos].x == jabSymbolPos[spos].x &&
                  jabSymbolPos[hpos].y + 1 == jabSymbolPos[spos].y) {
                enc.symbols[i].slaves[1] = assignedSlaveIndex;
                enc.symbols[k].slaves[0] = -1;
                slaveFound = true;
              }
              break;
            case 2: // left
              if (jabSymbolPos[hpos].y == jabSymbolPos[spos].y &&
                  jabSymbolPos[hpos].x - 1 == jabSymbolPos[spos].x) {
                enc.symbols[i].slaves[2] = assignedSlaveIndex;
                enc.symbols[k].slaves[3] = -1;
                slaveFound = true;
              }
              break;
            case 3: // right
              if (jabSymbolPos[hpos].y == jabSymbolPos[spos].y &&
                  jabSymbolPos[hpos].x + 1 == jabSymbolPos[spos].x) {
                enc.symbols[i].slaves[3] = assignedSlaveIndex;
                enc.symbols[k].slaves[2] = -1;
                slaveFound = true;
              }
              break;
          }
          if (slaveFound) {
            swapSymbols(enc, k, assignedSlaveIndex);
            enc.symbols[assignedSlaveIndex].host = i;
            assignedSlaveIndex++;
          }
        }
      }
    }
  }

  for (int i = 1; i < enc.symbolNumber; i++) {
    if (enc.symbols[i].host == -1) {
      return false; // "Slave symbol at position ... has no host"
    }
  }
  return true;
}

/// `jab_code* getCodePara(jab_encode* enc)`
JabCode? getCodePara(JabEncode enc) {
  final cp = JabCode();

  if (enc.masterSymbolWidth != 0 || enc.masterSymbolHeight != 0) {
    final dimensionX = enc.masterSymbolWidth ~/ enc.symbols[0].sideSize.x;
    final dimensionY = enc.masterSymbolHeight ~/ enc.symbols[0].sideSize.y;
    cp.dimension = dimensionX > dimensionY ? dimensionX : dimensionY;
    if (cp.dimension < 1) cp.dimension = 1;
  } else {
    cp.dimension = enc.moduleSize;
  }

  cp.minX = 0;
  cp.minY = 0;
  int maxX = 0, maxY = 0;
  for (int i = 0; i < enc.symbolNumber; i++) {
    final pos = jabSymbolPos[enc.symbolPositions[i]];
    if (pos.x < cp.minX) cp.minX = pos.x;
    if (pos.y < cp.minY) cp.minY = pos.y;
    if (pos.x > maxX) maxX = pos.x;
    if (pos.y > maxY) maxY = pos.y;
  }

  cp.rows = maxY - cp.minY + 1;
  cp.cols = maxX - cp.minX + 1;
  final rowHeight = List<int>.filled(cp.rows, 0);
  final colWidth = List<int>.filled(cp.cols, 0);

  cp.codeSize = JabVector2d(0, 0);
  for (int x = cp.minX; x <= maxX; x++) {
    bool flag = false;
    for (int i = 0; i < enc.symbolNumber; i++) {
      if (jabSymbolPos[enc.symbolPositions[i]].x == x) {
        colWidth[x - cp.minX] = enc.symbols[i].sideSize.x;
        cp.codeSize.x += colWidth[x - cp.minX];
        flag = true;
      }
      if (flag) break;
    }
  }
  for (int y = cp.minY; y <= maxY; y++) {
    bool flag = false;
    for (int i = 0; i < enc.symbolNumber; i++) {
      if (jabSymbolPos[enc.symbolPositions[i]].y == y) {
        rowHeight[y - cp.minY] = enc.symbols[i].sideSize.y;
        cp.codeSize.y += rowHeight[y - cp.minY];
        flag = true;
      }
      if (flag) break;
    }
  }
  cp.rowHeight = rowHeight;
  cp.colWidth = colWidth;
  return cp;
}

/// `jab_boolean createBitmap(jab_encode* enc, jab_code* cp)`
bool createBitmap(JabEncode enc, JabCode cp) {
  final width = cp.dimension * cp.codeSize.x;
  final height = cp.dimension * cp.codeSize.y;
  const bytesPerPixel = bitmapBitsPerPixel ~/ 8;
  final bytesPerRow = width * bytesPerPixel;

  final bitmap = JabBitmap(
    width: width,
    height: height,
    bitsPerPixel: bitmapBitsPerPixel,
    bitsPerChannel: bitmapBitsPerChannel,
    channelCount: bitmapChannelCount,
  );
  enc.bitmap = bitmap;

  for (int k = 0; k < enc.symbolNumber; k++) {
    int startx = 0, starty = 0;
    final col = jabSymbolPos[enc.symbolPositions[k]].x - cp.minX;
    final row = jabSymbolPos[enc.symbolPositions[k]].y - cp.minY;
    for (int c = 0; c < col; c++) {
      startx += cp.colWidth[c];
    }
    for (int r = 0; r < row; r++) {
      starty += cp.rowHeight[r];
    }

    final symbolWidth = enc.symbols[k].sideSize.x;
    final symbolHeight = enc.symbols[k].sideSize.y;
    for (int x = startx; x < startx + symbolWidth; x++) {
      for (int y = starty; y < starty + symbolHeight; y++) {
        final pIndex = enc.symbols[k].matrix![(y - starty) * symbolWidth + (x - startx)];
        for (int i = y * cp.dimension; i < y * cp.dimension + cp.dimension; i++) {
          for (int j = x * cp.dimension; j < x * cp.dimension + cp.dimension; j++) {
            bitmap.pixel[i * bytesPerRow + j * bytesPerPixel] = enc.palette![pIndex * 3];
            bitmap.pixel[i * bytesPerRow + j * bytesPerPixel + 1] = enc.palette![pIndex * 3 + 1];
            bitmap.pixel[i * bytesPerRow + j * bytesPerPixel + 2] = enc.palette![pIndex * 3 + 2];
            bitmap.pixel[i * bytesPerRow + j * bytesPerPixel + 3] = 255;
          }
        }
      }
    }
  }
  return true;
}

/// `jab_boolean checkDockedSymbolSize(jab_encode* enc)`
bool checkDockedSymbolSize(JabEncode enc) {
  for (int i = 0; i < enc.symbolNumber; i++) {
    for (int j = 0; j < 4; j++) {
      final slaveIndex = enc.symbols[i].slaves[j];
      if (slaveIndex > 0) {
        final hpos = enc.symbolPositions[i];
        final spos = enc.symbolPositions[slaveIndex];
        final xDiff = jabSymbolPos[hpos].x - jabSymbolPos[spos].x;
        final yDiff = jabSymbolPos[hpos].y - jabSymbolPos[spos].y;

        if (xDiff == 0 &&
            enc.symbolVersions[i].x != enc.symbolVersions[slaveIndex].x) {
          return false;
        }
        if (yDiff == 0 &&
            enc.symbolVersions[i].y != enc.symbolVersions[slaveIndex].y) {
          return false;
        }
      }
    }
  }
  return true;
}

/// `jab_boolean setMasterSymbolVersion(jab_encode *enc, jab_data* encoded_data)`
bool setMasterSymbolVersion(JabEncode enc, JabData encodedData) {
  final netDataLength = encodedData.length;
  final payloadLength = netDataLength + 5;
  if (enc.symbolEccLevels[0] == 0) enc.symbolEccLevels[0] = defaultEccLevel;
  enc.symbols[0].wcwr[0] = ecclevel2wcwr[enc.symbolEccLevels[0]][0];
  enc.symbols[0].wcwr[1] = ecclevel2wcwr[enc.symbolEccLevels[0]][1];

  int capacity = 0, netCapacity;
  bool foundFlag = false;
  for (int i = 1; i <= 32; i++) {
    enc.symbolVersions[0].x = i;
    enc.symbolVersions[0].y = i;
    capacity = getSymbolCapacity(enc, 0);
    netCapacity = (capacity ~/ enc.symbols[0].wcwr[1]) * enc.symbols[0].wcwr[1] -
        (capacity ~/ enc.symbols[0].wcwr[1]) * enc.symbols[0].wcwr[0];
    if (netCapacity >= payloadLength) {
      foundFlag = true;
      break;
    }
  }
  if (!foundFlag) {
    int level = -1;
    for (int j = enc.symbolEccLevels[0] - 1; j > 0; j--) {
      netCapacity = (capacity ~/ ecclevel2wcwr[j][1]) * ecclevel2wcwr[j][1] -
          (capacity ~/ ecclevel2wcwr[j][1]) * ecclevel2wcwr[j][0];
      if (netCapacity >= payloadLength) level = j;
    }
    // In beiden Fällen (level>0 oder nicht) schlägt die Funktion im Original fehl.
    return false;
  }

  enc.symbols[0].sideSize.x = version2size(enc.symbolVersions[0].x);
  enc.symbols[0].sideSize.y = version2size(enc.symbolVersions[0].y);
  return true;
}

/// `jab_boolean addE2SlaveMetadata(jab_symbol* slave)`
bool addE2SlaveMetadata(JabSymbol slave) {
  final oldMetadataLength = slave.metadata!.length;
  final newMetadataLength = oldMetadataLength + 6;
  final oldMetadata = slave.metadata!;
  final newData = Uint8List(newMetadataLength);
  newData.setRange(0, oldMetadataLength, oldMetadata.data);
  slave.metadata = JabData(newMetadataLength, newData);

  slave.metadata!.data[1] = 1; // SE = 1
  final e1 = slave.wcwr[0] - 3;
  final e2 = slave.wcwr[1] - 4;
  convertDecToBin(e1, slave.metadata!.data, oldMetadataLength, 3);
  convertDecToBin(e2, slave.metadata!.data, oldMetadataLength + 3, 3);
  return true;
}

/// `void updateSlaveMetadataE(jab_encode* enc, jab_int32 host_index, jab_int32 slave_index)`
void updateSlaveMetadataE(JabEncode enc, int hostIndex, int slaveIndex) {
  final host = enc.symbols[hostIndex];
  final slave = enc.symbols[slaveIndex];

  int offset = host.data!.length - 1;
  while (host.data!.data[offset] == 0) {
    offset--;
  }
  offset--; // skip flag bit
  if (hostIndex == 0) {
    offset -= 4;
  } else {
    offset -= 3;
  }
  for (int i = 0; i < 4; i++) {
    if (host.slaves[i] == slaveIndex) {
      break;
    } else if (host.slaves[i] <= 0) {
      continue;
    } else {
      offset -= enc.symbols[host.slaves[i]].metadata!.length;
    }
  }
  if (slave.metadata!.data[0] == 1) {
    offset -= 7;
  } else {
    offset -= 2;
  }

  final e = Uint8List(6);
  final e1 = slave.wcwr[0] - 3;
  final e2 = slave.wcwr[1] - 4;
  convertDecToBin(e1, e, 0, 3);
  convertDecToBin(e2, e, 3, 3);
  for (int i = 0; i < 6; i++) {
    host.data!.data[offset--] = e[i];
  }
}

/// `jab_boolean fitDataIntoSymbols(jab_encode* enc, jab_data* encoded_data)`
bool fitDataIntoSymbols(JabEncode enc, JabData encodedData) {
  final capacity = List<int>.filled(enc.symbolNumber, 0);
  final netCapacity = List<int>.filled(enc.symbolNumber, 0);
  int totalNetCapacity = 0;
  for (int i = 0; i < enc.symbolNumber; i++) {
    capacity[i] = getSymbolCapacity(enc, i);
    enc.symbols[i].wcwr[0] = ecclevel2wcwr[enc.symbolEccLevels[i]][0];
    enc.symbols[i].wcwr[1] = ecclevel2wcwr[enc.symbolEccLevels[i]][1];
    netCapacity[i] = (capacity[i] ~/ enc.symbols[i].wcwr[1]) * enc.symbols[i].wcwr[1] -
        (capacity[i] ~/ enc.symbols[i].wcwr[1]) * enc.symbols[i].wcwr[0];
    totalNetCapacity += netCapacity[i];
  }

  int assignedDataLength = 0;
  for (int i = 0; i < enc.symbolNumber; i++) {
    int sDataLength;
    if (i == enc.symbolNumber - 1) {
      sDataLength = encodedData.length - assignedDataLength;
    } else {
      final prop = netCapacity[i] / totalNetCapacity;
      sDataLength = (prop * encodedData.length).toInt();
    }
    int sPayloadLength = sDataLength;

    sPayloadLength++; // flag bit
    if (i == 0) {
      sPayloadLength += 4;
    } else {
      sPayloadLength += 3;
    }
    for (int j = 0; j < 4; j++) {
      if (enc.symbols[i].slaves[j] > 0) {
        sPayloadLength += enc.symbols[enc.symbols[i].slaves[j]].metadata!.length;
      }
    }

    if (sPayloadLength > netCapacity[i]) {
      return false; // "Message does not fit into the specified code."
    }

    int j = 0;
    while (netCapacity[i] - sPayloadLength >= 6 && j < 4) {
      if (enc.symbols[i].slaves[j] > 0) {
        final slaveSym = enc.symbols[enc.symbols[i].slaves[j]];
        if (slaveSym.metadata!.data[1] == 0) {
          if (!addE2SlaveMetadata(slaveSym)) return false;
          sPayloadLength += 6;
        }
      }
      j++;
    }

    int pnLength = sPayloadLength;
    if (i == 0) {
      if (!isDefaultMode(enc)) {
        final wcwr = enc.symbols[i].wcwr;
        getOptimalECC(capacity[i], sPayloadLength, wcwr);
        pnLength = (capacity[i] ~/ wcwr[1]) * wcwr[1] - (capacity[i] ~/ wcwr[1]) * wcwr[0];
      } else {
        pnLength = netCapacity[i];
      }
    } else {
      if (enc.symbols[i].metadata!.data[1] == 1) {
        final wcwr = enc.symbols[i].wcwr;
        getOptimalECC(capacity[i], pnLength, wcwr);
        pnLength = (capacity[i] ~/ wcwr[1]) * wcwr[1] - (capacity[i] ~/ wcwr[1]) * wcwr[0];
        updateSlaveMetadataE(enc, enc.symbols[i].host, i);
      } else {
        pnLength = netCapacity[i];
      }
    }

    final payload = Uint8List(pnLength);
    payload.setRange(0, sDataLength, encodedData.data, assignedDataLength);
    assignedDataLength += sDataLength;

    int setPos = sPayloadLength - 1;
    payload[setPos--] = 1; // flag bit

    for (int k = 0; k < 4; k++) {
      if (enc.symbols[i].slaves[k] > 0) {
        payload[setPos--] = 1;
      } else if (enc.symbols[i].slaves[k] == 0) {
        payload[setPos--] = 0;
      }
    }
    for (int k = 0; k < 4; k++) {
      if (enc.symbols[i].slaves[k] > 0) {
        final slaveMeta = enc.symbols[enc.symbols[i].slaves[k]].metadata!;
        for (int m = 0; m < slaveMeta.length; m++) {
          payload[setPos--] = slaveMeta.data[m];
        }
      }
    }

    enc.symbols[i].data = JabData(pnLength, payload);
  }
  return true;
}

/// `jab_boolean InitSymbols(jab_encode* enc)`
bool initSymbols(JabEncode enc) {
  if (enc.symbolNumber > 1) {
    for (int i = 0; i < enc.symbolNumber; i++) {
      if (enc.symbolVersions[i].x < 1 ||
          enc.symbolVersions[i].x > 32 ||
          enc.symbolVersions[i].y < 1 ||
          enc.symbolVersions[i].y > 32) {
        return false;
      }
      if (enc.symbolPositions[i] < 0 || enc.symbolPositions[i] > maxSymbolNumber) {
        return false;
      }
    }
  }

  if (enc.symbolNumber > 1 && enc.symbolPositions[0] != 0) {
    for (int i = 0; i < enc.symbolNumber; i++) {
      if (enc.symbolPositions[i] == 0) {
        final tmpPos = enc.symbolPositions[i];
        enc.symbolPositions[i] = enc.symbolPositions[0];
        enc.symbolPositions[0] = tmpPos;
        final tmpVx = enc.symbolVersions[i].x;
        enc.symbolVersions[i].x = enc.symbolVersions[0].x;
        enc.symbolVersions[0].x = tmpVx;
        final tmpVy = enc.symbolVersions[i].y;
        enc.symbolVersions[i].y = enc.symbolVersions[0].y;
        enc.symbolVersions[0].y = tmpVy;
        final tmpEcc = enc.symbolEccLevels[i];
        enc.symbolEccLevels[i] = enc.symbolEccLevels[0];
        enc.symbolEccLevels[0] = tmpEcc;
        break;
      }
    }
  }

  if (enc.symbolNumber > 1 && enc.symbolPositions[0] != 0) {
    return false; // "Master symbol missing"
  }
  if (enc.symbolNumber == 1 && enc.symbolPositions[0] != 0) {
    enc.symbolPositions[0] = 0;
  }

  for (int i = 0; i < enc.symbolNumber - 1; i++) {
    for (int j = i + 1; j < enc.symbolNumber; j++) {
      if (enc.symbolPositions[i] == enc.symbolPositions[j]) {
        return false; // "Duplicate symbol position"
      }
    }
  }

  if (!assignDockedSymbols(enc)) return false;
  if (!checkDockedSymbolSize(enc)) return false;

  for (int i = 0; i < enc.symbolNumber; i++) {
    enc.symbols[i].index = i;
    enc.symbols[i].sideSize.x = version2size(enc.symbolVersions[i].x);
    enc.symbols[i].sideSize.y = version2size(enc.symbolVersions[i].y);
  }
  return true;
}

/// `jab_boolean setSlaveMetadata(jab_encode* enc)`
bool setSlaveMetadata(JabEncode enc) {
  for (int i = 1; i < enc.symbolNumber; i++) {
    int ss, se, v = 0, e1 = 0, e2 = 0;
    int metadataLength = 2;

    if (enc.symbolVersions[i].x != enc.symbolVersions[enc.symbols[i].host].x) {
      ss = 1;
      v = enc.symbolVersions[i].x - 1;
      metadataLength += 5;
    } else if (enc.symbolVersions[i].y != enc.symbolVersions[enc.symbols[i].host].y) {
      ss = 1;
      v = enc.symbolVersions[i].y - 1;
      metadataLength += 5;
    } else {
      ss = 0;
    }

    if (enc.symbolEccLevels[i] == 0 ||
        enc.symbolEccLevels[i] == enc.symbolEccLevels[enc.symbols[i].host]) {
      se = 0;
    } else {
      se = 1;
      e1 = ecclevel2wcwr[enc.symbolEccLevels[i]][0] - 3;
      e2 = ecclevel2wcwr[enc.symbolEccLevels[i]][1] - 4;
      metadataLength += 6;
    }

    final metadata = Uint8List(metadataLength);
    metadata[0] = ss;
    metadata[1] = se;
    if (ss == 1) {
      convertDecToBin(v, metadata, 2, 5);
    }
    if (se == 1) {
      final startPos = (ss == 1) ? 7 : 2;
      convertDecToBin(e1, metadata, startPos, 3);
      convertDecToBin(e2, metadata, startPos + 3, 3);
    }
    enc.symbols[i].metadata = JabData(metadataLength, metadata);
  }
  return true;
}

/// `jab_int32 generateJABCode(jab_encode* enc, jab_data* data)`
/// Rückgabe: 0 = Erfolg, 1 = interner Fehler, 2 = keine Eingabedaten,
/// 3 = ungültige Symbolversion/-position, 4 = Eingabedaten zu lang.
int generateJABCode(JabEncode enc, JabData data) {
  if (data.length == 0) {
    return 2; // "No input data specified!"
  }

  if (!initSymbols(enc)) return 3;

  final encodedLengthOut = [0];
  final encodeSeq = analyzeInputData(data, encodedLengthOut);
  if (encodeSeq == null) {
    return 1; // "Analyzing input data failed"
  }
  final encodedData = encodeData(data, encodedLengthOut[0], encodeSeq);
  if (encodedData == null) {
    return 1;
  }

  if (enc.symbolNumber == 1 &&
      (enc.symbolVersions[0].x == 0 || enc.symbolVersions[0].y == 0)) {
    if (!setMasterSymbolVersion(enc, encodedData)) {
      return 4;
    }
  }

  if (!setSlaveMetadata(enc)) {
    return 1;
  }

  if (!fitDataIntoSymbols(enc, encodedData)) {
    return 4;
  }

  if (!isDefaultMode(enc)) {
    if (!encodeMasterMetadata(enc)) {
      return 1;
    }
  }

  for (int i = 0; i < enc.symbolNumber; i++) {
    final eccEncodedData = encodeLDPC(enc.symbols[i].data!, enc.symbols[i].wcwr);
    interleaveData(eccEncodedData);
    final cmFlag = createMatrix(enc, i, eccEncodedData);
    if (!cmFlag) {
      return 1;
    }
  }

  final cp = getCodePara(enc);
  if (cp == null) {
    return 1;
  }
  if (isDefaultMode(enc)) {
    maskSymbols(enc, defaultMaskingReference, null, null);
  } else {
    final maskReference = maskCode(enc, cp);
    if (maskReference < 0) {
      return 1;
    }
    if (maskReference != defaultMaskingReference) {
      updateMasterMetadataPartII(enc, maskReference);
      placeMasterMetadataPartII(enc);
    }
  }

  final cbFlag = createBitmap(enc, cp);
  if (!cbFlag) {
    return 1;
  }
  return 0;
}
