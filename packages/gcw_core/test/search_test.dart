// Suche und Suchindex (L10N-012 bis L10N-015, THM-93, EXT-034).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import '../tool/gen.dart';

const SearchCatalog _english = (texts: englishTexts, index: englishSearchIndex);

Future<ToolSearch> _german() async => ToolSearch(
  toolDefinitions,
  current: (texts: await loadTexts('de'), index: await loadSearchIndex('de')),
  english: _english,
);

List<String> _ids(List<ToolSearchHit> hits) => [
  for (final hit in hits) [hit.tool.id, ?hit.memberId].join('/'),
];

/// Kleiner Katalog ohne die echten Tools.
ToolSearch _of(Map<String, (String, String)> tools) {
  final texts = {
    for (final MapEntry(:key, value: (title, words)) in tools.entries) ...{
      'tool.$key': title,
      '$key.keywords': words,
    },
  };
  final catalog = (
    texts: texts,
    index: {for (final e in texts.entries) e.key: indexText(e.value)},
  );
  return ToolSearch(
    [
      for (final id in tools.keys)
        ToolDefinition(
          id: id,
          titleKey: 'tool.$id',
          category: 'crypto',
          body: const FormBody([]),
          keywords: ['$id.keywords'],
        ),
    ],
    current: catalog,
    english: catalog,
  );
}

void main() {
  test('Normalisierung: Groß/klein, Akzente, Satzzeichen, Griechisch, ¥', () {
    for (final (text, expected) in [
      ('ROT-13', 'rot13'),
      ('Zähler', 'zaehler'),
      ('ÄÖÜẞß', 'aeoeuessss'),
      ('Vigenère Ñandú Łódź', 'vigenerenandulodz'),
      ('ΆλφΑ λόγος', 'αλφαλογοσ'),
      ('100 ¥', '100¥'),
      ('?!', ''),
    ]) {
      expect(normalizeSearch(text), expected, reason: text);
    }
  });

  test('Fundstellen zählen im Original, auch über ä und Bindestrich', () {
    String marked(String text, List<String> words) => [
      for (final (start, end) in searchMatches(text, words))
        text.substring(start, end),
    ].join('|');
    expect(marked('Der ROT-13', ['rot13']), 'ROT-13');
    expect(marked('Zähler', ['za']), 'Zä');
    expect(marked('Abab', ['ab', 'ba']), 'Abab');
    expect(marked('Morse', ['x', '']), '');
  });

  test('der Index kennt jeden Titel und jedes Suchwort (L10N-013)', () {
    for (final tool in toolDefinitions) {
      for (final key in [
        tool.titleKey,
        ...tool.keywords,
        if (tool.body case FamilyBody(:final members))
          for (final member in members) member.labelKey,
      ]) {
        expect(englishSearchIndex[key], indexText(englishTexts[key]!));
      }
    }
    expect(
      renderSearchIndex('xx', {'a.keywords': 'É  b', 'a.input': 'nein'}),
      allOf(contains('"a.keywords": "e b"'), isNot(contains('nein'))),
    );
  });

  test('Rangfolge: Name vor Stichwort, je alphabetisch (ui:APP-71)', () {
    final search = _of({
      'c': ('Zebra', 'Morse'),
      'b': ('Morse B', ''),
      'd': ('Äpfel', 'morsecode'),
      'a': ('Amorse', 'morse'),
      'x': ('Nichts', 'punkte'),
    });
    final hits = search.find('MORSE');
    expect(_ids(hits), ['a', 'b', 'd', 'c']);
    expect(
      [for (final h in hits) h.foundVia],
      [
        null,
        null,
        'morsecode',
        'Morse', // so geschrieben wie im Text
      ],
    );
  });

  test('Beschreibung und Beispiel zählen zuletzt (ui:APP-71)', () {
    const texts = {
      'tool.a': 'Zebra',
      'a.description': 'Punkte als Ei',
      'a.example': 'ABC → NOP',
      'tool.b': 'Yak',
      'b.keywords': 'punkte',
    };
    final catalog = (
      texts: texts,
      index: {for (final e in texts.entries) e.key: indexText(e.value)},
    );
    final search = ToolSearch(
      const [
        ToolDefinition(
          id: 'a',
          titleKey: 'tool.a',
          descriptionKey: 'a.description',
          exampleKey: 'a.example',
          category: 'crypto',
          body: FormBody([]),
        ),
        ToolDefinition(
          id: 'b',
          titleKey: 'tool.b',
          category: 'crypto',
          body: FormBody([]),
          keywords: ['b.keywords'],
        ),
      ],
      current: catalog,
      english: catalog,
    );
    expect(_ids(search.find('punkte')), ['b', 'a']);
    expect(search.find('nop').single.foundVia, 'NOP');
    // Wörter unter drei Zeichen zählen nicht.
    expect(search.find('ei'), isEmpty);
  });

  test('mehrere Wörter müssen alle passen; leere Eingabe findet nichts', () {
    final search = _of({
      'a': ('Morse', '- Punkte Striche'),
      'b': ('Braille', 'Punkte'),
    });
    expect(_ids(search.find('  striche  mor ')), ['a']);
    expect(search.find('striche mor').single.foundVia, 'Striche');
    expect(_ids(search.find('punkte')), ['b', 'a']);
    expect(search.find('morse braille'), isEmpty);
    for (final empty in ['', '  ', '?!']) {
      expect(search.find(empty), isEmpty, reason: empty);
    }
  });

  test('Deutsch und Englisch zugleich, Umlaute auch ausgeschrieben', () async {
    final search = await _german();
    final index = _ids(search.find('quadratische'));
    expect(index, contains('quadratic_equation'));
    expect(_ids(search.find('quadratic')), contains('quadratic_equation'));
    expect(
      _ids(search.find('Verschlüsselung')),
      _ids(search.find('verschluesselung')),
    );
  });

  test('Mitglied: eigener Treffer mit zusammengesetztem Titel', () async {
    final search = await _german();
    const queries = ['nth', 'range', 'check', 'digits', 'containsdigits'];
    final families = [for (final q in queries) 'numbersequence_$q'];
    final members = [for (final id in families) '$id/fibonacci'];
    final hits = search.find('fibonacci');
    expect(_ids(hits), unorderedEquals(members));
    expect(
      hits.map((hit) => hit.title),
      contains('Zahlenfolgen: n-te Zahl · Fibonacci-Folge'),
    );
    // Der Name der Familie allein bringt nicht alle Mitglieder.
    expect(_ids(search.find('zahlenfolgen')), unorderedEquals(families));
    expect(_ids(search.find('zahlen fibonacci')), unorderedEquals(members));
    // Stichwort und englischer Name des Mitglieds in der deutschen App.
    expect(_ids(search.find('a000045')), unorderedEquals(members));
    expect(
      _ids(search.find('prime numbers')),
      contains('numbersequence_nth/primes'),
    );
  });

  test('1000 Suchen über alle Tools bleiben weit unter 150 ms je Suche', () {
    final search = ToolSearch(
      toolDefinitions,
      current: _english,
      english: _english,
    );
    final watch = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      search.find('e');
    }
    expect(watch.elapsedMilliseconds, lessThan(1000 * 50));
  });
}
