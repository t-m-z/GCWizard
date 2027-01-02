/// Internationalisierung im Prototyp (L10N-001/006/009/017/018, ADR-0008).
///
/// **Woher kommen die Texte?** Alle aus ARB-Dateien, keine im Dart-Code:
/// - Rahmen-Texte: `gcw_core/lib/l10n/common_en.arb`
/// - Tool-Texte: `tools/**/l10n/en.arb` (beim Tool, T1)
/// - Übersetzungen: `lib/l10n/app_<locale>.arb` (Crowdin-Ergebnis)
/// Der Generator macht daraus `englishTexts` (immer geladen) und je Sprache
/// eine Datei, die erst bei Bedarf geladen wird (`loadTexts`, Web: eigener
/// Chunk).
///
/// **Was hier nie passiert:** Schlüssel zusammensetzen wie `'tool.' + id`.
/// Geschlüsselt wird immer über die statische Zeichenkette aus Definition oder
/// Code – sonst findet man Verwendungsstellen nicht (L10N-002).
///
/// Warum kein `BuildContext` pro Text? `tr(locale, key)` braucht nur die
/// Sprache. Widgets lesen sie einmal aus `AppScope` (U5: kein Ballast je String).
library;

import 'package:gcw_core/gcw_core.dart';

/// Bereits geladene Sprachen. Englisch ist immer da (Rückfall je Schlüssel).
final Map<String, Map<String, String>> _catalogs = {'en': englishTexts};

/// Suchindex je geladener Sprache (L10N-013), kommt zusammen mit den Texten.
final Map<String, Map<String, String>> _searchIndexes = {
  'en': englishSearchIndex,
};

/// Lädt eine Sprache, bevor die App auf sie umschaltet (einmal je Sprache).
Future<void> ensureLocale(String locale) async {
  if (_catalogs.containsKey(locale)) return;
  _searchIndexes[locale] = await loadSearchIndex(locale);
  _catalogs[locale] = await loadTexts(locale);
}

/// Name eines Tools, bei Familien mit dem gewählten Mitglied:
/// „ROT · ROT-5“.
String toolTitle(String locale, ToolDefinition tool, [String? memberId]) {
  final title = tr(locale, tool.titleKey);
  if (tool.body case FamilyBody(:final members)) {
    for (final member in members) {
      if (member.id == memberId) {
        return '$title · ${tr(locale, member.labelKey)}';
      }
    }
  }
  return title;
}

/// Textschlüssel von Beschreibung und Beispiel eines Tools oder eines
/// Mitglieds. Hat das Mitglied keine Beschreibung, gilt die der Familie; ihr
/// Beispiel gilt nur der Familie.
({String? description, String? example}) textKeysOf(
  ToolDefinition tool, [
  String? memberId,
]) {
  if (tool.body case FamilyBody(:final members)) {
    for (final member in members) {
      if (member.id == memberId) {
        return (
          description: member.descriptionKey ?? tool.descriptionKey,
          example: member.exampleKey,
        );
      }
    }
  }
  return (description: tool.descriptionKey, example: tool.exampleKey);
}

/// Hauptkategorie eines Tools als Text.
String categoryTitle(String locale, ToolDefinition tool) =>
    switch (MainCategory.of(tool)) {
      final main? => tr(locale, main.titleKey),
      null => tool.category,
    };

/// [targets] alphabetisch nach Titel.
List<ToolTarget> targetsByTitle(String locale, Iterable<ToolTarget> targets) {
  final titled = [
    for (final target in targets)
      (toolTitle(locale, target.tool, target.memberId), target),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, target) in titled) target];
}

/// Suche über [tools] in der Sprache [locale] und auf Englisch (L10N-012).
ToolSearch toolSearch(List<ToolDefinition> tools, String locale) {
  SearchCatalog catalog(String locale) => (
    texts: _catalogs[locale] ?? const {},
    index: _searchIndexes[locale] ?? const {},
  );
  return ToolSearch(tools, current: catalog(locale), english: catalog('en'));
}

/// Übersetzt einen Schlüssel: gewählte Sprache → Englisch → Schlüssel selbst.
/// Der letzte Fall ist Absicht: Ein fehlender Text ist sichtbar, nicht leer.
String tr(String locale, String key) =>
    _catalogs[locale]?[key] ?? englishTexts[key] ?? key;

/// Text zu einem Fehler. Platzhalter wie `{max}` kommen aus `error.fields`
/// (L10N-003).
String errorMessage(String locale, AppException error) {
  var text = tr(locale, error.code);
  for (final MapEntry(:key, :value) in error.fields.entries) {
    text = text.replaceAll('{$key}', '$value');
  }
  return text;
}

/// „12 Tools“ oder „1 Tool“.
String toolCount(String locale, int n) => tr(
  locale,
  n == 1 ? 'tools_count_one' : 'tools_count',
).replaceAll('{n}', '$n');

/// „12 Einträge“ oder „1 Eintrag“.
String entryCount(String locale, int n) =>
    tr(locale, n == 1 ? 'entries_one' : 'entries').replaceAll('{n}', '$n');
