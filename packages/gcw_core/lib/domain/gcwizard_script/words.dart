/// Die Wörter der Skriptsprache für die Hervorhebung im Editor und wofür ein
/// Skript weitere Angaben braucht.
library;

import 'functions_math.dart';
import 'names.dart';
import 'tokens.dart';

/// Befehle und Steuerwörter, in Kleinbuchstaben.
final Set<String> scriptKeywords = {...scriptControls, ...scriptCommands};

/// Funktionen und Konstanten, in Kleinbuchstaben.
final Set<String> scriptNames = {
  for (final name in scriptFunctions.keys) name.toLowerCase(),
  for (final name in scriptConstants.keys) name.toLowerCase(),
};

/// Was ein Skript außer seinem Text benutzt.
enum ScriptNeed {
  /// Werte für `INPUT`.
  input({'input'}),

  /// Eine Datei für `OPENFILE`.
  file({'openfile'}),

  /// Die Koordinate, mit der es beginnt.
  location({'getlat', 'getlon', 'convertto'}),

  /// Datum und Uhrzeit.
  date({'date', 'time'}),

  /// Eine Startzahl für Zufallswerte.
  seed({'rnd', 'listshuffle'});

  const ScriptNeed(this._words);
  final Set<String> _words;
}

/// Was [script] braucht, nach den Wörtern, die darin vorkommen.
Set<ScriptNeed> scriptNeeds(String script) {
  final words = {
    for (final token in readScript(script).tokens)
      if (token.type == TokenType.name || token.type == TokenType.keyword)
        token.text.toLowerCase(),
  };
  return {
    for (final need in ScriptNeed.values)
      if (need._words.any(words.contains)) need,
  };
}
