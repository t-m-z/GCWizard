/// Vertrag der Prüfziffern (TOOL-013, EXT-017).
///
/// Ein Mitglied beschreibt nur seine Nummer: welche Zeichen an welcher Stelle
/// stehen und wie die Prüfziffer entsteht. Die drei Abfragen (prüfen, Prüfziffer
/// berechnen, fehlende Stellen suchen) stehen einmal hier und gelten für alle.
library;

import '../../src/result.dart';

const digits = '0123456789';
const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Platzhalter für eine fehlende Stelle.
const missing = '?';

/// So viele Stellen dürfen fehlen, wie in der alten App.
const maxMissing = 2;

abstract class CheckDigitMember {
  const CheckDigitMember();

  /// Stelle, an der die Prüfziffer beginnt.
  int checkStart(int length);

  /// Wie viele Stellen die Prüfziffer hat.
  int get checkLength => 1;

  /// Erste Stelle, für die ein Tippfehler in Frage kommt.
  int get firstChangeable => 0;

  /// Erlaubte Längen der ganzen Nummer, für die Fehlermeldung.
  String lengths(String number);

  /// Erlaubte Zeichen je Stelle; `null`, wenn die Länge nicht passt.
  List<String>? characters(String number);

  /// Die Nummer mit der richtigen Prüfziffer; die vorhandene zählt nicht.
  String complete(String number);

  bool isValid(String number) => complete(number) == number;

  /// Muster ohne `?` an Stellen, von denen die Länge abhängt (Land der IBAN).
  Iterable<String> expand(String pattern) => [pattern];

  /// Leerstellen für die Anzeige.
  String format(String number) => number;
}

/// Leerzeichen und Bindestriche zählen nicht, Kleinbuchstaben gelten als groß.
String normalizeNumber(String text) =>
    text.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

/// Was an einer ganzen Nummer nicht stimmt; `null`, wenn sie sich prüfen lässt.
AppException? numberProblem(CheckDigitMember member, String number) {
  if (number.isEmpty) return _error('error_field_missing');
  final characters = member.characters(number);
  if (characters == null) {
    return _error('error_checkdigits_length', {
      'lengths': member.lengths(number),
    });
  }
  for (var i = 0; i < number.length; i++) {
    if (!characters[i].contains(number[i])) {
      return _error('error_checkdigits_character', {'character': number[i]});
    }
  }
  return null;
}

/// Ergänzt die Prüfziffer zu einer Nummer, die noch keine hat.
Result<String> addCheckDigit(CheckDigitMember member, String body) {
  if (body.isEmpty) return Err(_error('error_field_missing'));
  final at = member.checkStart(body.length + member.checkLength);
  if (at > body.length) return Err(_error('error_checkdigits_too_short'));
  // Die Null hält den Platz frei, `complete` ersetzt sie.
  final number =
      body.substring(0, at) + '0' * member.checkLength + body.substring(at);
  final problem = numberProblem(member, number);
  if (problem == null) return Ok(member.complete(number));
  return Err(
    problem.code == 'error_checkdigits_length'
        ? _error('error_checkdigits_length_without', problem.fields)
        : problem,
  );
}

/// Alle gültigen Nummern, die sich an genau einer Stelle außerhalb der
/// Prüfziffer unterscheiden.
List<String> similarNumbers(CheckDigitMember member, String number) {
  final characters = member.characters(number)!;
  final from = member.checkStart(number.length);
  return [
    for (var i = member.firstChangeable; i < number.length; i++)
      if (i < from || i >= from + member.checkLength)
        for (final character in characters[i].split(''))
          if (character != number[i])
            if (number.replaceRange(i, i + 1, character) case final candidate
                when member.characters(candidate) != null &&
                    member.isValid(candidate))
              candidate,
  ];
}

/// Alle gültigen Nummern zu einem Muster mit [missing].
Result<List<String>> findMissing(CheckDigitMember member, String pattern) {
  if (pattern.isEmpty) return Err(_error('error_field_missing'));
  final count = missing.allMatches(pattern).length;
  if (count == 0) return Err(_error('error_checkdigits_nothing_missing'));
  if (count > maxMissing) {
    return Err(_error('error_checkdigits_too_many', {'max': maxMissing}));
  }
  AppException? problem;
  var fits = false;
  final found = <String>[];
  for (final candidate in member.expand(pattern)) {
    final characters = member.characters(candidate);
    final filled = characters == null
        ? candidate
        : [
            for (var i = 0; i < candidate.length; i++)
              candidate[i] == missing ? characters[i][0] : candidate[i],
          ].join();
    if (numberProblem(member, filled) case final error?) {
      problem ??= error;
      continue;
    }
    fits = true;
    _fill(member, candidate, characters!, 0, found);
  }
  if (!fits) return Err(problem ?? _error('error_checkdigits_none_found'));
  return found.isEmpty
      ? Err(_error('error_checkdigits_none_found'))
      : Ok(found);
}

void _fill(
  CheckDigitMember member,
  String pattern,
  List<String> characters,
  int start,
  List<String> found,
) {
  final at = pattern.indexOf(missing, start);
  if (at < 0) {
    if (member.isValid(pattern)) found.add(pattern);
    return;
  }
  for (final character in characters[at].split('')) {
    final next = pattern.replaceRange(at, at + 1, character);
    _fill(member, next, characters, at + 1, found);
  }
}

AppException _error(String code, [Map<String, Object?> fields = const {}]) =>
    AppException(code, fields: {'field': 'number', ...fields});
