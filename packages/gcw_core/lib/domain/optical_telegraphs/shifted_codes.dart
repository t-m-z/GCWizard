/// Telegrafen, bei denen Buchstaben und Ziffern dieselben Zeichen haben und
/// ein Umschaltzeichen sagt, was gilt.
library;

import 'codes.dart';
import 'display_code.dart';

final _isDigit = RegExp(r'^[0-9]$');

/// Pasley: Buchstaben zuerst. Ein Leerzeichen gilt als Buchstabe.
List<List<String>> encodePasley(String text) {
  final displays = <List<String>>[];
  var digits = false;
  for (final sign in text.toUpperCase().split('')) {
    final isDigit = _isDigit.hasMatch(sign);
    final code = pasleyCode.segmentsOf(isDigit ? _letter(sign, 'J') : sign);
    if (code == null) continue;
    if (isDigit != digits) {
      displays.add(isDigit ? pasleyDigitsFollow : pasleyLettersFollow);
      digits = isDigit;
    }
    displays.add(code);
  }
  return displays;
}

String decodePasley(List<Set<String>> displays) {
  final text = StringBuffer();
  var digits = false;
  for (final display in displays) {
    if (_same(display, pasleyDigitsFollow)) {
      digits = true;
    } else if (_same(display, pasleyLettersFollow)) {
      digits = false;
    } else {
      final sign = pasleyCode.textsOf(display).lastOrNull;
      text.write(
        digits && sign != ' ' ? _digit(sign, 'J') : sign ?? unknownDisplay,
      );
    }
  }
  return '$text';
}

/// Winkeralphabet: Buchstaben zuerst; ein Leerzeichen ist die Ruhestellung.
List<List<String>> encodeSemaphore(String text) {
  final displays = <List<String>>[];
  var digits = false;
  for (final sign in text.toUpperCase().split('')) {
    if (sign == ' ') {
      displays.add(semaphoreRest);
      continue;
    }
    final isDigit = _isDigit.hasMatch(sign);
    final code = semaphoreCode.segmentsOf(isDigit ? _letter(sign, 'K') : sign);
    if (code == null) continue;
    if (isDigit != digits) {
      displays.add(isDigit ? semaphoreDigitsFollow : semaphoreLettersFollow);
      digits = isDigit;
    }
    displays.add(code);
  }
  return displays;
}

String decodeSemaphore(List<Set<String>> displays) {
  final text = StringBuffer();
  var digits = false;
  for (final display in displays) {
    if (_same(display, semaphoreDigitsFollow)) {
      digits = true;
    } else if (digits && _same(display, semaphoreLettersFollow)) {
      digits = false;
    } else if (_same(display, semaphoreRest)) {
      text.write(' ');
    } else if (_same(display, semaphoreCancel)) {
      text.write(' [CANCEL] ');
    } else if (_same(display, semaphoreError)) {
      text.write(' [ERROR] ');
    } else {
      final sign = semaphoreCode.textsOf(display).lastOrNull;
      text.write(digits ? _digit(sign, 'K') : sign ?? unknownDisplay);
    }
  }
  return '$text';
}

bool _same(Set<String> display, List<String> code) =>
    display.length == code.length && display.containsAll(code);

/// Der Buchstabe mit dem Zeichen von [digit]; 1 bis 9 sind A bis I.
String _letter(String digit, String zero) =>
    digit == '0' ? zero : String.fromCharCode(0x40 + int.parse(digit));

String _digit(String? letter, String zero) {
  if (letter == zero) return '0';
  final value = letter == null ? 0 : letter.codeUnitAt(0) - 0x40;
  return value >= 1 && value <= 9 ? '$value' : unknownDisplay;
}
