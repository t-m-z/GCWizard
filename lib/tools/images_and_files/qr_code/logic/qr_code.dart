import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:gc_wizard/application/theme/fixed_colors.dart';
import 'package:gc_wizard/tools/images_and_files/binary2image/logic/binary2image.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/color_utils.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/image_utils/drawable_image_data.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as scan;
import 'package:gc_wizard/utils/file_utils/file_utils.dart';
import 'package:qr/qr.dart' as qr;

const defaultErrorCorrectLevel = qr.QrErrorCorrectLevel.L;
const defaultBarcodeType = BarcodeType.QrCode;
const inputTooLongException = 'InputTooLongException';
const invalidBarcodeInputException = 'InvalidBarcodeInputException';

/// 2D barcodes (matrix codes), all others are rendered as 1D bar codes
const _barcodeTypes2D = {
  BarcodeType.QrCode,
  BarcodeType.PDF417,
  BarcodeType.DataMatrix,
  BarcodeType.Aztec
};

/// Parse image bytes to code string.
Future<String?> scanBytes(Uint8List? bytes) async {
  if (bytes == null || bytes.isEmpty) return null;

  File? imageFile;
  scan.MobileScannerController? controller;

  try {
    imageFile = await createTmpFile('img', bytes);

    controller = scan.MobileScannerController();

    final result = await controller.analyzeImage(imageFile.path);

    if (result == null || result.barcodes.isEmpty) {
      return null;
    }

    return result.barcodes.first.rawValue;
  } catch (e) {
    return null;
  } finally {
    if (controller != null) {
      await controller.dispose();
    }

    if (imageFile != null) {
      await deleteFile(imageFile.path);
    }
  }
}

Map<int, String> errorCorrectLevel() {
  return Map.fromEntries(qr.QrErrorCorrectLevel.levels
      .map((level) => MapEntry(level, qr.QrErrorCorrectLevel.getName(level))));
}

/// All barcode types supported by package barcode, with their display name
Map<BarcodeType, String> barcodeTypes() {
  var types = <BarcodeType, String>{};
  for (var type in BarcodeType.values) {
    try {
      types[type] = Barcode.fromType(type).name;
    } catch (e) {}
  }
  return types;
}

/// Generating Bar Code
DrawableImageData? generateBarCode(String code,
    {BarcodeType barcodeType = defaultBarcodeType,
    int moduleSize = 5,
    int border = 10,
    int errorCorrectLevel = defaultErrorCorrectLevel,
    int typeNumber = 0}) {
  if (code == '') return null;

  moduleSize = max(1, moduleSize);
  var _colorMap = {
    '0': colorValue(COLOR_QR_BACKGROUND),
    '1': colorMap.values.elementAt(1)
  };

  try {
    List<String>? lines;
    if (barcodeType == BarcodeType.QrCode) {
      lines = _createQrCode(code, errorCorrectLevel, typeNumber);
    } else {
      lines = _createBarcode(code, barcodeType);
    }
    if (lines == null || lines.isEmpty) return null;
    return DrawableImageData(lines, _colorMap,
        bounds: border, pointSize: moduleSize.toDouble());
  } on qr.InputTooLongException catch (e) {
    return DrawableImageData(
        [inputTooLongException, code + ' > ' + e.inputLimit.toString()], {});
  } on BarcodeException catch (e) {
    return DrawableImageData(
        [invalidBarcodeInputException, ..._barcodeErrorToI18n(e.message, code)],
        {});
  } catch (e) {}
  return null;
}

/// Maps the (english) error message of package barcode to an i18n key and its parameters
/// result: [i18n key, parameter1, parameter2, ...]
List<String> _barcodeErrorToI18n(String message, String code) {
  RegExpMatch? match;

  match = RegExp(r'maximum length is (\d+)').firstMatch(message);
  if (match != null) {
    return ['qr_code_barcode_error_maxlength', match.group(1)!];
  }

  match = RegExp(r'minimum length is (\d+)').firstMatch(message);
  if (match != null) {
    return ['qr_code_barcode_error_minlength', match.group(1)!];
  }

  match = RegExp(r'it is not (\d+) digits').firstMatch(message);
  if (match != null) {
    return ['qr_code_barcode_error_digits', match.group(1)!];
  }

  match = RegExp(r'checksum "(.*)" should be "(.*)"').firstMatch(message);
  if (match != null) {
    return ['qr_code_barcode_error_checksum', match.group(1)!, match.group(2)!];
  }

  if (message.contains('even number of digits')) {
    return ['qr_code_barcode_error_even_digits'];
  }

  if (message.contains('start and/or stop chars') ||
      message.contains('invalid start char')) {
    return ['qr_code_barcode_error_startstop'];
  }

  if (message.contains('Data too large') ||
      message.contains('Too much data') ||
      message.contains('Unable to fit data')) {
    return ['qr_code_barcode_error_too_large'];
  }

  // single invalid character (ITF: pair of characters)
  match = RegExp(r'Unable to encode "(.*)" to ').firstMatch(message);
  if (match != null &&
      match.group(1)!.isNotEmpty &&
      match.group(1)!.length <= 2) {
    var char = match.group(1)!;
    // package barcode reports the first UTF-8 byte of non ASCII characters (e.g. 'Ã' instead of 'ä')
    if (!code.contains(char)) {
      char = code.runes
          .map((rune) => String.fromCharCode(rune))
          .firstWhere((c) => c.codeUnitAt(0) > 127, orElse: () => char);
    }
    return ['qr_code_barcode_error_invalid_char', char];
  }

  return ['qr_code_barcode_invalid_input'];
}

List<String>? _createQrCode(
    String code, int errorCorrectLevel, int typeNumber) {
  if (!qr.QrErrorCorrectLevel.levels.contains(errorCorrectLevel)) {
    errorCorrectLevel = defaultErrorCorrectLevel;
  }

  // typeNumber is the minimal version, a bigger version is used if necessary
  var qrCode =
      qr.QrCode.fromData(data: code, errorCorrectLevel: errorCorrectLevel);
  if (typeNumber > qrCode.typeNumber && typeNumber <= 40) {
    qrCode = qr.QrCode(typeNumber, errorCorrectLevel)..addData(code);
  }

  var qrImage = qr.QrImage(qrCode);
  var lines = <String>[];

  for (int y = 0; y < qrCode.moduleCount; y++) {
    var line = '';
    for (int x = 0; x < qrCode.moduleCount; x++) {
      line += qrImage.isDark(y, x) ? '1' : '0';
    }
    lines.add(line);
  }

  return lines;
}

/// Rasterizes the drawing operations of package barcode into a module grid
List<String>? _createBarcode(String code, BarcodeType barcodeType) {
  final barcode = Barcode.fromType(barcodeType);
  barcode.verify(code);

  const probeSize = 10000.0;
  const epsilon = 1e-6;
  final bars = barcode
      .make(code, width: probeSize, height: probeSize)
      .whereType<BarcodeBar>()
      .toList();
  if (bars.isEmpty) return null;

  var left = bars.map((bar) => bar.left).reduce(min);
  var top = bars.map((bar) => bar.top).reduce(min);
  var right = bars.map((bar) => bar.right).reduce(max);
  var bottom = bars.map((bar) => bar.bottom).reduce(max);

  // smallest bar = one module
  var moduleWidth = bars
      .map((bar) => bar.width)
      .where((width) => width > epsilon)
      .reduce(min);
  var columns = ((right - left) / moduleWidth).round();
  if (columns <= 0) return null;

  int rows;
  if (_barcodeTypes2D.contains(barcodeType)) {
    // keep the aspect ratio of the modules (e.g. PDF417 has higher rows)
    rows = ((bottom - top) / moduleWidth).round();
  } else {
    // 1D barcode: height approx. 1/4 of the width (min. 20 modules)
    rows = max(20, columns ~/ 4);
    // only the bars are defined, the height is free
    var scaleY = (bottom - top) / rows;
    return _rasterize(bars, left, top, moduleWidth, scaleY, columns, rows);
  }
  if (rows <= 0) return null;

  return _rasterize(bars, left, top, moduleWidth, moduleWidth, columns, rows);
}

List<String> _rasterize(List<BarcodeBar> bars, double left, double top,
    double cellWidth, double cellHeight, int columns, int rows) {
  var grid = List.generate(rows, (_) => List<bool>.filled(columns, false));

  for (var bar in bars.where((bar) => bar.black)) {
    var x0 = max(0, ((bar.left - left) / cellWidth).round());
    var x1 = min(columns, ((bar.right - left) / cellWidth).round());
    var y0 = max(0, ((bar.top - top) / cellHeight).round());
    var y1 = min(rows, ((bar.bottom - top) / cellHeight).round());
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        grid[y][x] = true;
      }
    }
  }

  return grid.map((row) => row.map((dark) => dark ? '1' : '0').join()).toList();
}
