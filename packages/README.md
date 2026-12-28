# Prototyp

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: umgesetzt (Runde 6, korrigiert nach Review R4) · Datum: 2026-12-02 · Betrifft: P1, P2, P4, Q2, Q3, T1–T5, U1–U8

Der Prototyp ist **Live-Anschauung** und **nicht fürs Repository** bestimmt (vor jedem Commit über
`.git/info/exclude` ausschließen). Er zeigt die Architektur an elf Tools mit einem flutterfreien
Kern, einer Flutter-App (Web, Android) und einem REST-Server. Erklärt wird er im Handbuch:
Rundgang mit Screenshots (`handbuch/html/01-rundgang.html`) und Code (`handbuch/html/02-prototyp.html`).

## Stand (2026-12-02)

| Prüfung | Ergebnis | Befehl |
|---|---|---|
| Analyse (strikte Casts/Raw-Types, 4 Lints, eine begründete Unterdrückung: `cancel_subscriptions` in `gcw_server/lib/src/jobs.dart`) | 0 Hinweise | `flutter analyze` |
| Format | 0 Abweichungen | Pfade wie in `.woodpecker.yml` |
| Tests Kern / Server / App | alle grün (Anzahl siehe Ausgabe) | `dart test packages/gcw_core`, `dart test packages/gcw_server`, `flutter test packages/gcw_app` |
| Architekturtests (ARCH-017–032) | keine Verstöße, Selbsttests grün | `dart test packages/gcw_core/test/architecture_rules_test.dart packages/gcw_server/test/architecture_test.dart` (Scanner: `gcw_core/test/support/arch_scan.dart`; Ausnahmen nur in `archExceptions`) |
| Generator | 11 Tools, 165 Texte, 2 Sprachen, 4 Erweiterungspunkte (Formate, Einheiten, Konstanten, Alphabete) | `dart run tool/gen.dart --check` (in `packages/gcw_core`) |
| Frischer Checkout | Setup → Analyse, Tests, Web-Build grün | `tool/setup.ps1` |
| Web | JS-Build mit Teildatei je Tool-Modul | `flutter build web` |
| Android | `app-gold-debug.apk`, Paket `de.sman42.gc_wizard_gold` | `flutter build apk --debug --flavor gold` |
| Server | 400/422/502/404/409/429, OpenAPI | `dart run packages/gcw_server/bin/server.dart` |
| iOS, Gerät/Emulator | **nicht geprüft** (kein `ios/`, kein Gerät) | – |

## Tools

| Tool | Konzept |
|---|---|
| ROT-13 | Codec (symmetrisch), gemeinsamer Code in `tools/crypto/_common/` |
| Base64 | Codec mit zwei Richtungen und Fehlerpfad |
| Division | `CalcTool`, typisierter Fehler am Feld |
| Zahlenfolgen | Familie; `Choice`-Daten + Funktionen; „n-te Zahl“ und „Vorkommen suchen“ für jede Folge |
| Koordinatenformat | Erweiterungspunkt Format, Teilfelder aus Daten |
| Multitool | Decoder als `Choice` + Funktion, Auswahl über `MultiFieldKind` |
| Einheiten umrechnen | Erweiterungspunkt Einheiten (`factor`/`offset`), abhängiges Feld `UnitFieldKind(categoryField)` |
| Konstanten | Erweiterungspunkt Konstanten (`ConstantInfo`) |
| Buchstabenwerte | Erweiterungspunkt Alphabete, `AlphabetFieldKind` |
| Flaggen-Nachschlagen | Asset über `AssetSource`, IO-Fehler getrennt von „nicht gefunden“ |
| Langsamer Zähler | Job: Fortschritt, Abbruch, Server-Job |

## Starten

```powershell
cd refactoring/arc/prototype
./tool/setup.ps1                                  # einmal nach jedem Checkout (sh tool/setup.sh)
cd packages/gcw_app
flutter run -d chrome                             # Web
flutter run --flavor normal -d emulator-5554      # Android (Flavor ist Pflicht)
cd ../..
dart run packages/gcw_server/bin/server.dart      # REST auf :8080, PORT/GCW_ASSET_ROOT optional
```

**In Android Studio** den Ordner `packages/gcw_app` öffnen (nicht `packages`, nicht `prototype`)
und den Flutter-SDK-Pfad setzen. Details und Fehlerbilder: [`HOWTO.md`](HOWTO.md).

## Abhängigkeiten

| Paket | Paket des Prototyps | Begründung (Q4) |
|---|---|---|
| `material_ui` | `gcw_app` | flutter.dev; Nachfolger von `package:flutter/material.dart`; UI-Spec R1, DEP-018 |
| `shared_preferences` | `gcw_app` | flutter.dev; Speicher hinter `KeyValueStore` (`SharedPreferencesWithCache` + Paket-Migration der alten API, ADR-0050) |
| `shared_preferences_platform_interface` 2.4.2 (exakt) | `gcw_app`, nur `dev_dependencies` | flutter.dev; schon transitiv durch `shared_preferences`; nur für die Mock-Plattform in `persistence_test.dart` (keine zusätzliche transitive Last, nicht im Release) |
| `test` | Kern, Server (dev) | dart.dev |

## Korrekturen nach Review R3 (ADR-0041)

| Befund | Korrektur | Test |
|---|---|---|
| Tab schließen überschrieb den Nachbarn | Snapshot per Tab-ID (STATE-033) | `tabs_controller_test`, `tabs_close_regression_test` |
| Decoder/Folgen doppelt gepflegt | `members_data.dart` (EXT-037) | `members_consistency_test`, `architecture_test` |
| stille Koerzierung, unbekannte Felder | `acceptedKeys`, strenge `parse` (TOOL-041) | `api_test` |
| `StateError` als Steuerfluss | `UnknownToolException` (TOOL-042) | `app_test` |
| OpenAPI unvollständig | Eingabe, Ausgabe, Fehler, Jobs (BUILD-026) | `api_test` |
| Renderer-Map ohne Compilerprüfung | `switch` über sealed `FieldKind` (UIX-KIT-015) | `field_renderer_test` |
| `material.dart` + Unterdrückung | `material_ui`, keine Unterdrückung (DEP-018) | `flutter analyze` |
| fehlendes Asset als „nicht gefunden“ | `error_symbol_asset` (io) | `flag_asset_test` |
| Verlauf zeigte technische ID | Titel aus `titleKey` | `app_test` |
| „Medium“ brach in 360 dp um | `showSelectedIcon: false` | Screenshot |
| zweimal „Cancel“ | nur noch in `GcwJobArea` | `app_test` |
| Feldlabels „Format“/„Subtype“ fest | `tr(locale, 'coord.format')` | – |

## Bekannte Abweichungen vom Zielbild (bewusst)

| Punkt | Prototyp | Zielbild |
|---|---|---|
| Navigation | fünf Ziele (Start, Tools, Favoriten, Tabs, Menü; Menü abschaltbar), Tabs-Sheet, Seitenleiste; Kategorie-/Gruppenseiten als Abschnitte (DELTA-033) | eigene Routen je Liste (`go_router`) |
| Start | Toolliste mit Suche | Willkommen, Profile, Favoriten, Kategorien |
| Deeplinks | Parser + Vorbefüllen, Server-Rewrite | `go_router`, App Links / Universal Links |
| Symboltabellen | eine JSON-Datei in `gcw_app/assets` | Ordner mit `config.file`, ZIP, Logo, generierter Asset-Block |
| Varianten | Android-Flavors (ID, Name), Web-Präfix | zusätzlich Logo je Flavor, iOS-Schemes |
| Suche | `keywords` sind ARB-Schlüssel (L10N-012), gesucht wird im Text der aktuellen Sprache; kein Suchindex | zusätzlich Suchindex je Locale (TOOL-018) |
| Fehlerbericht | Dialog, kein Versand | Opt-in über `ReportSink` |
| Weitere offene Punkte | siehe `../review/r4-umsetzung-offen.md` | – |
| Verlauf | keine feste Obergrenze; Aufräumen nach `keepDays`/`keepEntries` (Standard A-25) | wie Prototyp (STATE-010 ENTFALLEN, STATE-041) |
| Eigene Views (`CustomBody`) | **[R6-S6b] wie Zielbild (ADR-0051):** `gcw_app/lib/tools/<kategorie>/<id>/view.dart` mit `createView()` (`divide`, `slow_counter`); `gcw_core/tool/gen.dart` erzeugt `gcw_app/lib/tools/generated/custom_views.g.dart` (deferred, `--check` prüft mit); die Seite lädt beim Öffnen mit Platzhalter, Ladefehler → Standardformular + Fehlermeldung. Web-Build: je View ein `main.dart.js_<n>.part.js`. Rest-Abweichung: gespiegelter App-Ordner statt V5 (A-43); Widget-Tests laden alle deferred Teile vorab (TEST-040) | V5 nach Spike S-14 möglich (ADR-0045), Vertrag `createView()` bleibt |
| `SymbolTableBody` | `flag_lookup` (JSON-Asset), Haken in `hooks.dart` (textbasiert), Chips mit Code und Name; **[R6-S6b]** `SymbolEntry.image` (relativer Pfad, validiert, nicht angezeigt) und ein Maler `gcw_app/lib/tools/symbols/flag_lookup/painter.dart` (Kachelstreifen per `CustomPainter`, keine Bilddateien), generiert/deferred wie Views. **[R6-S6b-B]** `flag_lookup` ist im Server `omitted` (404, BODY-011, ADR-0052 Nr. 8); der Asset-Port bleibt durch einen eigenen Test belegt (`FileAssetSource` liest `flags.json`) | 372 Tabellen mit Bild-ZIP, `config.file`, 8 Maler als `encodeHook` (Kern, Text) + `SymbolPainterBuilder` (UI, Bild), Server `omitted` |
| Dateien (Eingabe) | FileFieldKind (Filter wie accept, maxBytes), FileValue; Auswahl hinter FilePickerPort, Standard UnwiredFilePicker (Knopf gesperrt, Hinweis), Tests mit FakeFilePicker; Server: Base64 im JSON, 413/422 (ADR-0052 Nr. 1, 5, 6) | echtes Auswahlpaket hinter dem Port (Checkliste 5.6 offen, A-45) |
| Dateien zwischen Tools | AssetRef/AssetStore im RAM je Tab (TabSnapshot.assets), nie serialisiert; OpenToolAction.values trägt FileValue statt eines Feldes assets; Neustart: „Datei nicht mehr da“ ohne Lauf und Dialog; keine Dateien in Deeplinks (NAV-035–039, A-37, A-46) | wie Prototyp, Summengrenze je Tab offen |
| Bildausgabe | BinaryOutput (copy == null), image/* per Image.memory, Server type: binary mit Base64; kein „Speichern“/„Teilen“ (OUT-010–012, A-49); checker_image schreibt ein PNG in reinem Dart | Speichern/Teilen über einen Schreib-Port |
| Teilergebnisse | `ctx.partial(output)` → `RunPartial`; die UI zeigt das letzte ab sichtbarem Lauf (`runningVisible`), das Ende ersetzt es, Abbruch/Fehler verwerfen es; Server: `partial` im Job, auch nach Abbruch (RUN-031–033, A-47) | wie Prototyp |
| Server-Läufe im Isolate | **[R6-S6b-C, ADR-0053]** `gcw_server/lib/src/isolate_run.dart`: jeder Lauf in eigenem Isolate (`Isolate.spawn`, `kill(immediate)` bei Limit/`DELETE`), `GCW_ISOLATE=0` schaltet ab; Tool-Liste über Top-Level-Funktion `CatalogLoader` (Test-Haken `GcwApi(catalog:)`); gemessen ≈ 0,5 ms je Lauf (Windows, nur dort). Web/App unverändert kooperativ (RUN-009/037). `dart:isolate` nur im Server (ARCH-019). Offen: kein Limit für gleichzeitige unbeförderte Läufe (A-51), nur Windows gemessen (A-50) | wie Prototyp (RUN-034–037, BUILD-031) |
| Teilen / QR | Teilen heißt Link bzw. Ergebnis **kopieren** (kein `share_plus`); „QR-Code“ nur bei `fitsQr(link)`, zeichnet **nichts** (Platzhalter „Prototyp“), keine neue Abhängigkeit | System-Teilen-Fenster, gezeichneter QR-Code (Lib nach Checkliste 5.6 oder eigener Encoder) |
| Menü unten | fünftes Ziel der `NavigationBar` (`menuInNavigationBar = true`); Test bei 360 dp/Textskala 3.0 ohne Überlauf (en, de); Rückfall `menuInBar: false` | ADR-0049 Nr. 5, Gerätetest offen |

## Korrekturen nach Review R4 (ADR-0042)

| Befund | Korrektur | Test |
|---|---|---|
| zwei Tool-Modelle, Typprüfung je Tool | `FieldSpec`/`FieldKind`, zentrale Prüfung, Tool-Arten `CalcTool`/`CodecTool`/`JobTool` | `fields_test`, `rot13_test` |
| Einheiten, Konstanten, Alphabete fehlten | drei Daten-Erweiterungspunkte, drei Demo-Tools | `fields_test`, `api_test` |
| Standard-Koordinatenformat wirkte nicht (D2.1) | `ToolForm(defaultCoordinateFormat:)` | `app_test`, `tool_form_test` |
| Rahmen-Texte im Code | `lib/l10n/common_en.arb`, Sprachen deferred | `registry_coverage_test` |
| nur zwei Ziele im Rahmen | Start, Tools, Favoriten, Tabs (APP-1) | `app_test` |
| `ToolPage`/`server.dart` zu groß | `ToolForm`, Renderer; Server in `config`/`jobs`/`json`/`openapi` | – |
| mehrere Fehlerdialoge, Dialog kam verspätet | Sperre + `scheduleFrame` (ERR-020) | `app_test` |

