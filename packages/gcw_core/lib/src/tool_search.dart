/// Suche über den erzeugten Index (L10N-012 bis L10N-015, EXT-034, ui:APP-71/72).
///
/// Der Index enthält alle Titel und Suchbegriffe schon in Suchform. Beim Tippen
/// wird nur noch das Suchwort normalisiert.
library;

import 'search_text.dart';
import 'tool.dart';

/// Texte einer Sprache und derselbe Text in Suchform, je Textschlüssel.
typedef SearchCatalog = ({
  Map<String, String> texts,
  Map<String, String> index,
});

/// Ein Treffer: ein Tool oder ein Mitglied einer Familie.
final class ToolSearchHit {
  const ToolSearchHit._(
    this.tool,
    this.memberId,
    this.title,
    this.foundVia,
    this._words,
  );

  final ToolDefinition tool;

  /// Gesetzt, wenn der Treffer ein Mitglied der Familie [tool] ist.
  final String? memberId;

  /// Titel in der Sprache der Suche; bei Mitgliedern „Familie · Mitglied“.
  final String title;

  /// Das Stichwort, über das gefunden wurde; `null` beim Treffer im Namen.
  final String? foundVia;

  final Set<String> _words;

  /// Stellen im [title], die zur Eingabe passen.
  List<(int, int)> get titleMatches => searchMatches(title, _words);
}

final class _Entry {
  _Entry(this.tool, this.memberId, this.title, this.keywords, {this.own = ''})
    : name = normalizeSearch(title);

  final ToolDefinition tool;
  final String? memberId;
  final String title;

  /// [title] in Suchform ohne Leerzeichen.
  final String name;

  /// Suchbegriffe: Text und Indexeintrag, in Rangfolge.
  final List<({String text, String index})> keywords;

  /// Nur bei Mitgliedern: ihr Name und ihre Stichworte in Suchform.
  final String own;
}

final class ToolSearch {
  /// [english] ergänzt die Stichworte und ist der Rückfall je Schlüssel.
  ToolSearch(
    List<ToolDefinition> tools, {
    required SearchCatalog current,
    required SearchCatalog english,
  }) {
    String text(String key) => current.texts[key] ?? english.texts[key] ?? key;
    for (final tool in tools) {
      final title = text(tool.titleKey);
      final keywords = [
        for (final catalog in [current, english])
          for (final key in tool.keywords) ?_entryOf(catalog, key),
        // Der englische Name hilft wie ein Stichwort.
        ?_entryOf(english, tool.titleKey),
      ];
      _entries.add(_Entry(tool, null, title, keywords));
      if (tool.body case FamilyBody(:final members)) {
        for (final member in members) {
          final label = text(member.labelKey);
          _entries.add(
            _Entry(
              tool,
              member.id,
              '$title · $label',
              [
                // Ohne die Stichworte der Familie: Sie nennen auch andere
                // Mitglieder.
                for (final catalog in [current, english])
                  for (final key in member.keywords) ?_entryOf(catalog, key),
                ?_entryOf(english, tool.titleKey),
                ?_entryOf(english, member.labelKey),
              ],
              own: [
                normalizeSearch(label),
                english.index[member.labelKey] ?? '',
                for (final catalog in [current, english])
                  for (final key in member.keywords) catalog.index[key] ?? '',
              ].join(' '),
            ),
          );
        }
      }
    }
  }

  static ({String text, String index})? _entryOf(
    SearchCatalog catalog,
    String key,
  ) => switch ((catalog.texts[key], catalog.index[key])) {
    (final text?, final index?) => (text: text, index: index),
    _ => null,
  };

  final List<_Entry> _entries = [];

  /// Treffer zu [query]: erst im Namen, dann über ein Stichwort, je
  /// alphabetisch. Bei mehreren Wörtern muss jedes passen. Eine Eingabe ohne
  /// Buchstaben und Ziffern findet nichts.
  List<ToolSearchHit> find(String query) {
    final words = {...searchWords(query).map(normalizeSearch)}..remove('');
    if (words.isEmpty) return const [];
    final found = [
      for (final entry in _entries)
        if (_match(entry, words) case final hit?) (entry: entry, hit: hit),
    ];
    found.sort((a, b) {
      final rank = _rank(a.hit).compareTo(_rank(b.hit));
      return rank != 0 ? rank : a.entry.name.compareTo(b.entry.name);
    });
    return [for (final (entry: _, :hit) in found) hit];
  }

  static int _rank(ToolSearchHit hit) => hit.foundVia == null ? 0 : 1;

  static ToolSearchHit? _match(_Entry entry, Set<String> words) {
    // Ein Mitglied zählt nur, wenn sein eigener Name oder Stichwort passt. Sonst käme mit der
    // Familie immer die ganze Familie.
    if (entry.memberId != null && !words.any(entry.own.contains)) return null;
    String? via;
    for (final word in words) {
      if (entry.name.contains(word)) continue;
      final source = entry.keywords
          .where((k) => k.index.contains(word))
          .firstOrNull;
      if (source == null) return null;
      via ??= searchWords(
        source.text,
      )[source.index.split(' ').indexWhere((token) => token.contains(word))];
    }
    return ToolSearchHit._(entry.tool, entry.memberId, entry.title, via, words);
  }
}
