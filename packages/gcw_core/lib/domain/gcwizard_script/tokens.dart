/// Zerlegt ein Skript in Zeichenfolgen: Befehle, Namen, Zahlen, Texte.
library;

import 'values.dart';

enum TokenType { lineEnd, end, name, keyword, number, text, symbol, invalid }

final class Token {
  const Token(this.type, this.text, this.start, [this.value]);

  final TokenType type;

  /// Befehle in Kleinbuchstaben. Bei [TokenType.invalid] der Fehlerschlüssel.
  final String text;

  /// Stelle im Skript.
  final int start;

  /// Wert einer Zahl.
  final Object? value;

  bool isSymbol(String symbol) => type == TokenType.symbol && text == symbol;
  bool isKeyword(String keyword) =>
      type == TokenType.keyword && text == keyword;
  bool get endsLine => type == TokenType.lineEnd || type == TokenType.end;
}

/// Wörter, die den Ablauf steuern.
const scriptControls = [
  'if', 'then', 'elseif', 'else', 'endif', //
  'switch', 'case', 'default', 'endswitch', //
  'for', 'to', 'step', 'next', 'while', 'wend', 'repeat', 'until', //
  'break', 'continue', 'goto', 'gosub', 'return', 'end', //
];

/// Alle anderen Befehle.
const scriptCommands = [
  'print', 'input', 'cls', 'beep', 'sleep', 'randomize', 'rnd', 'rem', //
  'data', 'read', 'restore', 'screen', 'dim', //
  'newfile', 'openfile', 'savefile', 'version', 'changelog', 'gcwizard', //
];

final _keywords = {...scriptControls, ...scriptCommands};

final _spaces = RegExp(r'[^\S\n]+');
final _name = RegExp(r'[A-Za-z][^\s,;<>+\-/*%^=()&|←→~@"!]*');
final _number = RegExp(
  r'0[xX][0-9A-Fa-f]+|(?:\d+(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?',
);
final _symbol = RegExp(r'<>|!=|<=|>=|[<>=+\-*/%^&|←→~@(),;]');

/// Die Zeichenfolgen von [script] und die Werte hinter `DATA`.
///
/// Fehler stehen als [TokenType.invalid] in der Liste und zählen erst, wenn das
/// Skript dort ankommt.
({List<Token> tokens, List<Object> data}) readScript(String script) {
  script = script.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final tokens = <Token>[];
  final data = <Object>[];
  var i = 0;
  while (i < script.length) {
    final start = i;
    if (_spaces.matchAsPrefix(script, i) case final match?) {
      i = match.end;
      continue;
    }
    if (script[i] == '\n') {
      tokens.add(Token(TokenType.lineEnd, '\n', i++));
      continue;
    }
    if (script[i] == '"') {
      final end = script.indexOf('"', i + 1);
      if (end < 0) {
        tokens.add(Token(TokenType.invalid, ScriptError.quote.code, i));
        break;
      }
      tokens.add(Token(TokenType.text, script.substring(i + 1, end), i));
      i = end + 1;
      continue;
    }
    if (_name.matchAsPrefix(script, i) case final match?) {
      i = match.end;
      final word = match[0]!, keyword = word.toLowerCase();
      // `RND(` ist eine Funktion.
      if (!_keywords.contains(keyword) ||
          (keyword == 'rnd' && _callsAt(script, i))) {
        tokens.add(Token(TokenType.name, word, start));
        continue;
      }
      tokens.add(Token(TokenType.keyword, keyword, start));
      if (keyword == 'rem' || keyword == 'data') {
        final end = script.indexOf('\n', i);
        final rest = script.substring(i, end < 0 ? script.length : end);
        if (keyword == 'data' && rest.trim().isNotEmpty)
          data.addAll(_dataValues(rest));
        i += rest.length;
      }
      continue;
    }
    if (_number.matchAsPrefix(script, i) case final match?) {
      final value = readNumber(match[0]!);
      final glued = _name.matchAsPrefix(script, match.end) != null;
      tokens.add(
        value == null || glued
            ? Token(TokenType.invalid, ScriptError.syntax.code, i)
            : Token(TokenType.number, match[0]!, i, value),
      );
      i = match.end;
      continue;
    }
    if (_symbol.matchAsPrefix(script, i) case final match?) {
      final text = match[0]!;
      tokens.add(Token(TokenType.symbol, text == '!=' ? '<>' : text, i));
      i = match.end;
      continue;
    }
    tokens.add(Token(TokenType.invalid, ScriptError.syntax.code, i));
    i++;
  }
  tokens.add(Token(TokenType.end, '', script.length));
  return (tokens: tokens, data: data);
}

bool _callsAt(String script, int i) =>
    script.substring(i).trimLeft().startsWith('(');

/// Zahlen und Texte. Text ohne Anführungszeichen wird zu Großbuchstaben.
List<Object> _dataValues(String line) => [
  for (final match in RegExp(
    '(?:"[^"]*"|[^,"])+|(?<=,|^)(?=,|\$)',
  ).allMatches(line))
    _dataValue(match[0]!.trim()),
];

Object _dataValue(String text) {
  final plain = text.replaceAll('"', '');
  return readNumber(plain) ??
      (text.contains('"') ? plain : plain.toUpperCase());
}

/// Zeilennummer (ab 1) und Text der Zeile an der Stelle [position].
({int number, String text}) lineAt(String script, int position) {
  script = script.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final before = script.substring(0, position.clamp(0, script.length));
  final number = '\n'.allMatches(before).length + 1;
  return (number: number, text: script.split('\n')[number - 1].trim());
}
