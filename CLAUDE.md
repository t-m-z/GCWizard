# GC Wizard

Das Repository enthält zwei Apps:

- `lib/`, `test/`: die veröffentlichte App. Hier nur Fehlerkorrekturen, keine Umbauten für den Neubau.
- `packages/`: der Neubau 4.0. Einrichten, Starten und Prüfen: `packages/README.md`.

Mit Maintainern Deutsch sprechen. Bezeichner und Commit-Titel sind englisch.

## Prüfen

- Neubau: `sh packages/tool/check.sh` (Generator, Format, Analyse, alle Tests; etwa eine Minute)
- Alte App: `flutter test --exclude-tags network,slow` (etwa sieben Minuten; meist genügt der betroffene Ordner)
- Inventar der Tools: `dart run tool/migration/inventory.dart --check`

## Regeln für den Neubau

Verbindlich ist die Spezifikation in https://github.com/S-Man42/GCW4.0. Vor einer Änderung dort `spec/README.md` lesen und
nur die betroffenen Kapitel laden. Pflicht-ADRs: 0002, 0042, 0044, 0045, 0047, 0048. Die wichtigsten Regeln:

- `gcw_core` importiert kein Flutter. Oberfläche entsteht aus Daten; eigene Widgets nur in `gcw_app/lib/tools/`.
- Ein Tool ist ein Ordner `gcw_core/lib/tools/<kategorie>/<id>/`. Registry, `pubspec.yaml` und Textlisten erzeugt der
  Generator (`dart run tool/gen.dart` in `gcw_core`). `*.g.dart` nie von Hand ändern (AI-004, AI-005).
- Nur kanonische Namen verwenden: `ToolDefinition`, `FieldSpec`, `FieldKind`, `RunController`, `ToolBody` … (AI-002).
- Keine Regel erfinden. Fehlt eine oder widersprechen sich zwei, im Pull Request nennen (AI-003).
- Keine neue Abhängigkeit ohne Freigabe durch einen Maintainer (AI-007).
- Nur ändern, was zum Auftrag gehört (AI-009).

## Ein Tool migrieren

1. Zeile in `tool/migration/inventory.csv` lesen: neue ID, alte Klasse, Familie, geteilte Logik, vorhandene Tests.
2. Logik anderer Tools, die gebraucht wird, zuerst in einem eigenen Pull Request in den Kern holen.
3. Logik und Tests übernehmen, dann `definition.dart`, `model.dart`, `run.dart` und `l10n/en.arb` anlegen. Vorlage für
   Codecs: `crypto/rotation_rot13`, für Berechnungen: `math/quadratic_equation`, für Familien: `numbers/numbersequence_nth`.
4. Alte und neue Logik mit denselben Eingaben vergleichen. Abweichungen nennen, nicht stillschweigend angleichen.
5. Alte IDs in `aliases` der Definition eintragen (TOOL-003): `legacy_link_id`, falls sie abweicht, `legacy_storage_key` und
   die Kurznamen aus der Spalte `aliases` des Inventars. War das Tool ein Mitglied einer Familie, gehören seine
   festen Werte dazu, Beispiel: `numbers/numbersequence_nth`.
6. `check.sh` laufen lassen, Inventar neu erzeugen, Pull Request gegen `neubau-4.0` öffnen.

## Git

- `4.0.0`: alte App. `neubau-4.0`: Neubau. Beide ändern sich nur über Pull Requests; gemergt wird von Maintainern.
- Der Bericht im Pull Request nennt geänderte Dateien, betroffene Regeln, ausgeführte und nicht ausgeführte Prüfungen.
