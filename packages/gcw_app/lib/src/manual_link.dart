/// Adresse des Online-Handbuchs zu einem Tool (ui:APP-133).
///
/// Das Handbuch hat keine feste Adresse je Tool, nur eine Suche. Die Suchwörter
/// entstehen fast wie in der alten App aus dem Titel.
library;

import 'package:gcw_core/gcw_core.dart';

import 'l10n.dart';

const _manual = 'https://blog.gcwizard.net/manual/';

/// Sprachen, in denen es das Handbuch gibt; sonst gilt Englisch.
const _languages = {'en', 'de', 'nl'};

/// Wörter, die in vielen Titeln stehen und die Suche nur verwässern.
const _ignored = {
  ...{'code', 'chiffre', 'cipher', 'chiffrement', 'schlüssel', 'calculator'},
  ...{'checker', 'der', 'die', 'das', 'the', 'l', 'le', 'la', 'ein', 'eine'},
  ...{'a', 'an', 'une', 'in', 'und', 'and', 'eins', 'zwei', 'drei', 'one'},
  ...{'two', 'three', 'un', 'deux', 'trois', 'mit', 'with', 'avec', 'of'},
  ...{'von', 'from', 'de', 'd', 'oder', 'ou'},
};

/// Namen, deren Apostroph bleiben muss.
const _names = {
  'd ni': "d'ni",
  'd or': "d'or",
  'mando a': "mando'a",
  'kenny s': "kenny's",
};

Uri manualLink(String locale, ToolDefinition tool) {
  final language = _languages.contains(locale) ? locale : 'en';
  // Symboltabellen stehen im Handbuch gemeinsam auf einer Seite.
  final title = tool.body is SymbolTableBody
      ? MainCategory.symbolTables.titleKey
      : tool.titleKey;
  final words = Uri.encodeComponent(manualSearchWords(tr(language, title)));
  return Uri.parse('$_manual$language/search/$words');
}

/// Suchwörter zu einem Titel. Bliebe nichts übrig, gilt der ganze Titel.
///
/// Das Handbuch findet jede Seite mit einem der Wörter. Von „Zahlenfolgen: n-te
/// Zahl“ zählt deshalb nur der Teil vor dem Doppelpunkt.
String manualSearchWords(String title) {
  var text = title
      .split(':')
      .first
      .toLowerCase()
      .replaceAll('**', '')
      .replaceAll(RegExp('bit\\)|[()]'), '')
      .replaceAll(RegExp("['`´/\\s-]+"), ' ')
      .trim();
  for (final MapEntry(:key, :value) in _names.entries) {
    text = text.replaceAll(RegExp('\\b$key\\b'), value);
  }
  final words = text.split(' ').where((word) => !_ignored.contains(word));
  return words.isEmpty ? text : words.join(' ');
}
