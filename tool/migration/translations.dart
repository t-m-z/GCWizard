// Carries the translations of the old app over to the 4.0 rebuild.
//
// Usage (repository root):
//   dart run tool/migration/translations.dart [--old <checkout of the old app>]
//
// Input:  lib/application/{registry.dart,i18n,searchstrings} of the old app,
//         packages/gcw_core/lib/**/en.arb, common_en.arb and app_de.arb
// Output: packages/gcw_core/lib/l10n/app_<locale>.arb for every language the
//         old app offered, except English and German
//
// The keys of the rebuild are new, so texts are matched by content: an old text
// counts when both its English and its German version are the ones of the new
// key. German tells the meanings of an English word apart. Whatever is left out
// falls back to English. Run once; afterwards the files belong to Crowdin.
import 'dart:convert';
import 'dart:io';

const _core = 'packages/gcw_core/lib';

/// Files that the old app never offered, or that are maintained by hand here.
const _notTaken = {'en', 'de'};

typedef _Texts = Map<String, String>;

_Texts _read(String path) => {
      for (final MapEntry(:key, :value)
          in (jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>)
              .entries)
        if (value is String && !key.startsWith('@')) key: value,
    };

/// Same text apart from case, spaces, hyphens and a colon at the end.
String _loose(String text) =>
    text.toLowerCase().replaceAll(RegExp(r'[\s\-–]+|[:.…]+$'), '');

/// Placeholders and line breaks have to be the same in every translation.
String _shape(String text) => [
      for (final match in RegExp(r'\{\w+\}|%s\d*|\n').allMatches(text))
        match[0]!,
    ].join(' ');

void main(List<String> arguments) {
  final option = arguments.indexOf('--old');
  final root = option < 0 ? '.' : arguments[option + 1];
  final i18n = '$root/lib/application/i18n';
  final search = '$root/lib/application/searchstrings/assets';

  final sources = [
    File('$_core/l10n/common_en.arb'),
    for (final entity in Directory(_core).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('/l10n/en.arb')) entity,
  ];
  final english = <String, String>{
    for (final file in sources) ..._read(file.path),
  };
  final german = _read('$_core/l10n/app_de.arb');

  final oldEnglish = _read('$i18n/assets/en.json');
  final oldGerman = _read('$i18n/assets/de.json');
  final byText = <String, List<String>>{};
  for (final MapEntry(:key, :value) in oldEnglish.entries) {
    (byText[_loose(value)] ??= []).add(key);
  }

  /// Old keys with the same meaning, exact matches only if there are any.
  final matches = <String, List<String>>{};
  for (final MapEntry(:key, value: text) in english.entries) {
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(text)) continue;
    final own = german[key];
    if (own == null || key.endsWith('.keywords')) continue;
    final same = [
      for (final old in byText[_loose(text)] ?? const <String>[])
        if (_loose(oldGerman[old] ?? '') == _loose(own)) old,
    ];
    final exact = [
      for (final old in same)
        if (oldEnglish[old]!.trim() == text.trim()) old,
    ];
    if (same.isNotEmpty) matches[key] = exact.isEmpty ? same : exact;
  }

  final keywords = _keywordSources(root, english.keys);
  final oldKeywords = _read('$search/en.json');

  for (final MapEntry(key: locale, value: name) in _offered(i18n).entries) {
    if (_notTaken.contains(locale)) continue;
    final old = _read('$i18n/assets/$locale.json');
    final words = _read('$search/$locale.json');
    final result = <String, String>{'language.name': name};
    for (final MapEntry(:key, value: candidates) in matches.entries) {
      final text = _pick(key, english[key]!, [
        for (final candidate in candidates)
          if (old[candidate] case final value?
              when value.trim().isNotEmpty && value != oldEnglish[candidate])
            (key: candidate, text: value.trim()),
      ]);
      if (text != null && text != english[key]) result[key] = text;
    }
    for (final MapEntry(:key, value: candidates) in keywords.entries) {
      final found = <String>{
        for (final candidate in candidates)
          if (words[candidate] case final value?
              when value != oldKeywords[candidate])
            ...value.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty),
      };
      if (found.isNotEmpty) result[key] = found.join(' ');
    }
    // Same order as in the German file, so that they can be compared.
    final sorted = {
      '@@locale': locale,
      for (final key in {...german.keys, ...english.keys})
        if (result[key] case final text?) key: text,
    };
    File(
      '$_core/l10n/app_$locale.arb',
    ).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
    stdout.writeln('$locale $name: ${result.length} of ${english.length}');
  }
}

/// One translation out of several: the one of a key that names the same tool,
/// otherwise the most frequent one.
String? _pick(
  String key,
  String english,
  List<({String key, String text})> candidates,
) {
  final usable = [
    for (final candidate in candidates)
      if (_shape(candidate.text) == _shape(english)) candidate,
  ];
  if (usable.isEmpty) return null;
  final tool = _loose(key.split('.').where((p) => p != 'tool').first);
  final own = [
    for (final candidate in usable)
      if (_loose(candidate.key.replaceAll('_', '')).startsWith(
        tool.replaceAll('_', ''),
      ))
        candidate,
  ];
  final counts = <String, int>{};
  for (final (key: _, :text) in own.isEmpty ? usable : own) {
    counts[text] = (counts[text] ?? 0) + 1;
  }
  var text = counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  if (text.endsWith(':') && !english.endsWith(':')) {
    text = text.substring(0, text.length - 1).trimRight();
  }
  return text;
}

/// Languages the old app offered, with the name they call themselves.
Map<String, String> _offered(String i18n) => {
      for (final match in RegExp(
        r"Locale\('(\w+)'\): *\{'name_native': '\S+ ([^']+)'",
      ).allMatches(
          File('$i18n/logic/supported_locales.dart').readAsStringSync()))
        match[1]!: match[2]!.replaceAll('\u0301', ''),
    };

/// New keyword key and the old keyword keys of the same tool. Old keys shared by
/// many tools describe a category and are left out.
Map<String, List<String>> _keywordSources(String root, Iterable<String> keys) {
  final registry = File(
    '$root/lib/application/registry.dart',
  ).readAsStringSync();
  final byTool = <String, List<String>>{};
  final uses = <String, int>{};
  for (final part
      in registry.split(RegExp(r'GCW(?:SymbolTable)?Tool\(')).skip(1)) {
    final id = RegExp(r"id: *'(\w+)'").firstMatch(part)?[1] ??
        switch (RegExp(r"symbolKey: *'(\w+)'").firstMatch(part)?[1]) {
          final key? => 'symboltables_$key',
          null => null,
        };
    final list = RegExp(
      r'(?:searchKeys|symbolSearchStrings): *(?:const *)?\[([^\]]*)\]',
    ).firstMatch(part)?[1];
    if (id == null || list == null) continue;
    final names = [
      for (final match in RegExp(r"'(\w+)'").allMatches(list)) match[1]!,
    ];
    (byTool[id] ??= []).addAll(names);
    for (final name in names) {
      uses[name] = (uses[name] ?? 0) + 1;
    }
  }
  return {
    for (final key in keys)
      if (key.endsWith('.keywords'))
        if (byTool[_oldId(key)] case final names?)
          key: [
            for (final name in names)
              if (uses[name]! <= 3) name,
          ],
  };
}

String _oldId(String key) => key
    .substring(0, key.length - '.keywords'.length)
    .replaceFirst(RegExp('^(?:tool|member)[.]'), '')
    .replaceAll('.', '_');
